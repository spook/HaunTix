package htx::store;
use strict;
use warnings;
use Carp qw(croak);
use DBI;
use htx::id;

# Connect to the station's local database
# Args: dsn, user, pass, station (letter)
sub connect {
    my ($class, %a) = @_;
    croak "station id required"
        if !$a{station};
    #<<<
    my $dbh = DBI->connect($a{dsn}, $a{user}, $a{pass},
                           {RaiseError => 1, PrintError => 0, AutoCommit => 1,
                            mysql_enable_utf8mb4 => 1});
    #>>>
    return bless {dbh => $dbh, station => $a{station}}, $class;
}

# Wrap an existing handle (tests, tools)
sub new {
    my ($class, %a) = @_;
    return bless {dbh => $a{dbh}, station => $a{station}}, $class;
}

# Database handle
sub dbh {$_[0]{dbh}}

# Active products in button order
sub products {
    my ($self) = @_;
    return $self->{dbh}->selectall_arrayref(
        'select product_id, code, name, kind, price_cents, color, needs_session, prints
           from product where active = 1 order by sort_order, name', {Slice => {}}
    );
}

# Load products (array of hashes) into the product table, replacing by id
sub put_products {
    my ($self, $list) = @_;
    my $sth = $self->{dbh}->prepare(
        'replace into product (product_id, code, name, kind, price_cents, color, sort_order)
         values (?, ?, ?, ?, ?, ?, ?)'
    );
    my $n = 0;
    for my $p (@$list) {
        $sth->execute(@$p{qw(product_id code name kind price_cents color)}, $n++);
    }
    return $n;
}

# Save a settled cart as one sale; returns the sale id
# Args: cart, clerk, shift id
sub save_sale {
    my ($self, $cart, $clerk, $shift) = @_;
    croak "cart is not settled"
        if !$cart->settled;
    my $dbh = $self->{dbh};
    my $st  = $self->{station};
    $dbh->begin_work;
    my $id = eval {
        my $sid = htx::id->next_id($dbh, $st, 'sale');
        $shift //= $self->current_shift;
        $dbh->do(
            'insert into sale (sale_id, station_id, shift_id, clerk, total_cents, status)
             values (?, ?, ?, ?, ?, ?)', undef, $sid, $st, $shift, $clerk, $cart->total, 'paid'
        );
        my $ln  = 0;
        my $sth = $dbh->prepare(
            'insert into sale_line (sale_id, line_no, product_id, session_id, qty, unit_cents,
             ext_cents) values (?, ?, ?, ?, ?, ?, ?)'
        );
        for my $l ($cart->lines) {
            $sth->execute($sid, ++$ln, @$l{qw(product_id session_id qty unit_cents ext_cents)});
        }
        my $pth = $dbh->prepare(
            'insert into payment (payment_id, sale_id, method, amount_cents, card_via, ext_ref)
             values (?, ?, ?, ?, ?, ?)'
        );
        for my $p ($cart->payments) {
            my $pid = htx::id->next_id($dbh, $st, 'pay') =~ s/^(\w)-/$1P/r;
            $pth->execute($pid, $sid, @$p{qw(method amount_cents card_via ext_ref)});
        }
        $dbh->commit;
        $sid;
    };
    if (!defined $id) {
        my $err = $@;
        eval {$dbh->rollback};
        croak "save_sale failed: $err";
    }
    return $id;
}

# Open a cash drawer shift; returns the shift id
# Args: clerk, starting bank in cents
sub open_shift {
    my ($self, $clerk, $cents) = @_;
    croak "a shift is already open on station $self->{station}"
        if $self->current_shift;
    my $id = htx::id->next_id($self->{dbh}, $self->{station}, 'shift') =~ s/^(\w)-/$1S/r;
    $self->{dbh}->do(
        'insert into drawer_shift (shift_id, station_id, clerk, open_cents) values (?, ?, ?, ?)',
        undef, $id, $self->{station}, $clerk, $cents);
    return $id;
}

# The open shift on this station, or undef
sub current_shift {
    my ($self) = @_;
    return scalar $self->{dbh}->selectrow_array(
        'select shift_id from drawer_shift where station_id = ? and closed_at is null
          order by opened_at desc limit 1', undef, $self->{station}
    );
}

# Cash the drawer should hold: opening bank plus net cash payments in the shift
sub expected_cash {
    my ($self, $shift) = @_;
    my ($open)
        = $self->{dbh}
        ->selectrow_array('select open_cents from drawer_shift where shift_id = ?', undef, $shift);
    croak "no shift $shift"
        if !defined $open;
    my ($cash) = $self->{dbh}->selectrow_array(
        "select coalesce(sum(p.amount_cents), 0) from payment p join sale s using (sale_id)
          where s.shift_id = ? and p.method = 'cash'", undef, $shift
    );
    return $open + $cash;
}

# Close a shift with the counted cash; returns over (+) or short (-) in cents
sub close_shift {
    my ($self, $shift, $counted) = @_;
    my $over = $counted - $self->expected_cash($shift);
    $self->{dbh}->do(
        'update drawer_shift set closed_at = current_timestamp(3), count_cents = ?
          where shift_id = ? and closed_at is null', undef, $counted, $shift
    );
    return $over;
}

# Void a sale by writing a reversing sale; returns the new sale id
# Args: sale id, clerk, reason
sub void_sale {
    my ($self, $sid, $clerk, $why) = @_;
    my $dbh = $self->{dbh};
    my $s   = $dbh->selectrow_hashref('select * from sale where sale_id = ?', undef, $sid);
    croak "no sale $sid"
        if !$s;
    croak "sale $sid is itself a void"
        if $s->{voids_sale_id};
    croak "sale $sid is already voided"
        if $dbh->selectrow_array('select 1 from sale where voids_sale_id = ?', undef, $sid);
    $dbh->begin_work;
    my $vid = eval {
        my $v = htx::id->next_id($dbh, $self->{station}, 'sale');
        $dbh->do(
            'insert into sale (sale_id, station_id, shift_id, clerk, total_cents, status,
             voids_sale_id, note) values (?, ?, ?, ?, ?, ?, ?, ?)', undef, $v,
            $self->{station}, $self->current_shift, $clerk, -$s->{total_cents}, 'voided', $sid,
            $why
        );
        $dbh->do(
            'insert into sale_line (sale_id, line_no, product_id, session_id, qty, unit_cents,
             ext_cents) select ?, line_no, product_id, session_id, -qty, unit_cents, -ext_cents
               from sale_line where sale_id = ?', undef, $v, $sid
        );
        my $pays
            = $dbh->selectall_arrayref(
            'select method, amount_cents, card_via, ext_ref from payment where sale_id = ?',
            {Slice => {}}, $sid);
        for my $p (@$pays) {
            my $pid = htx::id->next_id($dbh, $self->{station}, 'pay') =~ s/^(\w)-/$1P/r;
            $dbh->do(
                'insert into payment (payment_id, sale_id, method, amount_cents, card_via,
                 ext_ref) values (?, ?, ?, ?, ?, ?)', undef, $pid, $v, $p->{method},
                -$p->{amount_cents}, $p->{card_via}, $p->{ext_ref}
            );
        }
        $dbh->commit;
        $v;
    };
    if (!defined $vid) {
        my $err = $@;
        eval {$dbh->rollback};
        croak "void_sale failed: $err";
    }
    return $vid;
}

1;

__END__

=head1 NAME

htx::store - the station's local database: products in, sales out

=head1 DESCRIPTION

A sale, its lines and its payments are written in one transaction, under
IDs minted by this station (L<htx::id>). Payment IDs use a C<P> after the
station letter (C<AP20261010-0007>) so they never look like sale IDs.

=cut
