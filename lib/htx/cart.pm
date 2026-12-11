package htx::cart;
use strict;
use warnings;
use Carp qw(croak);

# Start an empty cart
sub new {
    my ($class) = @_;
    return bless {lines => [], pays => []}, $class;
}

# Add qty of a product (merges with a matching line); returns the line
# Args: product hash (product_id, name, price_cents, kind), qty (default 1), session_id
sub add {
    my ($self, $p, $qty, $session) = @_;
    $qty //= 1;
    croak "product needs product_id and price_cents"
        if !defined $p->{product_id} || !defined $p->{price_cents};
    for my $l (@{$self->{lines}}) {
        next if $l->{product_id} ne $p->{product_id};
        next if ($l->{session_id} // q{}) ne ($session // q{});
        $l->{qty} += $qty;
        $self->_prune;
        return $l;
    }
    my $l = {
        product_id => $p->{product_id},
        name       => $p->{name} // $p->{product_id},
        unit_cents => $p->{price_cents},
        session_id => $session,
        qty        => $qty,
    };
    push @{$self->{lines}}, $l;
    $self->_prune;
    return $l;
}

# Drop lines whose quantity fell to zero or below
sub _prune {
    my ($self) = @_;
    $self->{lines} = [grep {$_->{qty} > 0} @{$self->{lines}}];
    return;
}

# Remove one line by index
sub remove {
    my ($self, $i) = @_;
    splice @{$self->{lines}}, $i, 1;
    return;
}

# Lines with extended amounts
sub lines {
    my ($self) = @_;
    return map {+{%$_, ext_cents => $_->{qty} * $_->{unit_cents}}} @{$self->{lines}};
}

# Sale total in cents
sub total {
    my ($self) = @_;
    my $t = 0;
    $t += $_->{qty} * $_->{unit_cents} for @{$self->{lines}};
    return $t;
}

# Sum of payments taken so far
sub paid {
    my ($self) = @_;
    my $p = 0;
    $p += $_->{amount_cents} for @{$self->{pays}};
    return $p;
}

# Amount still owed (negative = change due)
sub due {$_[0]->total - $_[0]->paid}

# Record a tender; cash over the amount due is split into tender and change
# Args: method (cash, card, ...), amount in cents, external reference, card plug-in name
sub pay {
    my ($self, $method, $cents, $ref, $via) = @_;
    croak "payment must be positive"
        if $cents <= 0;
    my $change = $cents > $self->due ? $cents - $self->due : 0;
    croak "only cash can be overpaid"
        if $change && $method ne 'cash';
    #<<<
    push @{$self->{pays}}, {method => $method, amount_cents => $cents, ext_ref => $ref,
                            card_via => $via};
    #>>>
    push @{$self->{pays}}, {method => 'cash', amount_cents => -$change}
        if $change;
    return $change;
}

# True when fully paid
sub settled {$_[0]->total > 0 && $_[0]->due == 0}

# Item count (for the display)
sub count {
    my ($self) = @_;
    my $n = 0;
    $n += $_->{qty} for @{$self->{lines}};
    return $n;
}

# Payments recorded
sub payments {@{$_[0]{pays}}}

# Empty the cart for the next customer
sub clear {
    my ($self) = @_;
    $self->{lines} = [];
    $self->{pays}  = [];
    return;
}

# Quick-cash suggestions: exact, then the next round bills above the total
sub quick_cash {
    my ($self) = @_;
    my $due = $self->due;
    return ()
        if $due <= 0;
    my %s = ($due => 1);
    for my $bill (500, 1000, 2000, 5000, 10000) {
        my $up = $bill * (int(($due - 1) / $bill) + 1);
        $s{$up} = 1;
    }
    my @s = sort {$a <=> $b} keys %s;
    return @s[0 .. ($#s < 3 ? $#s : 3)];
}

1;

__END__

=head1 NAME

htx::cart - the in-progress sale, with no GUI or database

=head1 DESCRIPTION

Pure logic, so the screen stays thin and the rules are testable: line
merging, totals, split tenders, cash change, and quick-cash buttons.
Money is always integer cents.

=cut
