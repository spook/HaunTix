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
            'insert into payment (payment_id, sale_id, method, amount_cents, ext_ref)
             values (?, ?, ?, ?, ?)'
        );
        for my $p ($cart->payments) {
            my $pid = htx::id->next_id($dbh, $st, 'pay') =~ s/^(\w)-/$1P/r;
            $pth->execute($pid, $sid, @$p{qw(method amount_cents ext_ref)});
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

1;

__END__

=head1 NAME

htx::store - the station's local database: products in, sales out

=head1 DESCRIPTION

A sale, its lines and its payments are written in one transaction, under
IDs minted by this station (L<htx::id>). Payment IDs use a C<P> after the
station letter (C<AP20261010-0007>) so they never look like sale IDs.

=cut
