package htx::card::demo;
use strict;
use warnings;
use parent 'htx::card';
use Time::HiRes qw(time);

# Begin a pretend charge; amounts ending in 13 cents are declined
sub start {
    my ($self, $cents, $ref) = @_;
    return {cents => $cents, ref => $ref, t0 => time};
}

# Approve after the configured delay (default 1 second)
sub poll {
    my ($self, $h) = @_;
    return {state => 'canceled', message => 'canceled'}
        if $h->{canceled};
    return {state => 'pending', message => 'Tap, insert or swipe'}
        if time - $h->{t0} < $self->setting('delay', 1);
    return {state => 'declined', message => 'Declined (demo)'}
        if $h->{cents} % 100 == 13;
    return {state => 'approved', ref => sprintf('demo-%d', $h->{t0} * 1000), message => 'Approved'};
}

# Cancel the pretend charge
sub cancel {
    my ($self, $h) = @_;
    $h->{canceled} = 1;
    return 1;
}

1;

__END__

=head1 NAME

htx::card::demo - pretend card reader for training and testing

=head1 DESCRIPTION

Approves after C<[demo] delay> seconds (default 1). Any amount ending in
13 cents is declined, so the decline path can be practised.

=cut
