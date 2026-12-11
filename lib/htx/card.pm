package htx::card;
use strict;
use warnings;
use Carp qw(croak);
use htx::http;

# Load the card plug-in named in [card] via; returns undef when none is configured
# Args: config
sub load_configured {
    my ($class, $cfg) = @_;
    my $name = $cfg->get('card.via') or return undef;
    return $class->load($name, $cfg);
}

# Load one plug-in by name (htx::card::NAME), configured from its own [NAME] section
sub load {
    my ($class, $name, $cfg, %more) = @_;
    croak "bad plug-in name '$name'"
        if $name !~ /^[a-z][a-z0-9_]*$/;
    my $mod = "htx::card::$name";
    eval "require $mod; 1" or croak "card plug-in $name: $@";    ## no critic
    return $mod->new(name => $name, cfg => $cfg, %more);
}

# Common constructor; plug-ins add their own setup in init()
sub new {
    my ($class, %a) = @_;
    my $self = bless {%a}, $class;
    $self->{name} //= ($class =~ /::(\w+)$/)[0];
    $self->init;
    return $self;
}

# Plug-in setup hook
sub init { }

# Plug-in name, recorded in payment.card_via
sub name {$_[0]{name}}

# Setting from this plug-in's own config section
sub setting {
    my ($self, $key, $default) = @_;
    return $default
        if !$self->{cfg};
    return $self->{cfg}->get("$self->{name}.$key", $default);
}

# HTTP client for this plug-in's API, created on first use
sub http {
    my ($self) = @_;
    return $self->{http} //= $self->make_http;
}

# Build the HTTP client (plug-ins override to set base URL and auth)
sub make_http {
    my ($self) = @_;
    return htx::http->from_config($self->{cfg}, $self->{name});
}

# Begin a charge on the reader; returns a handle for poll/cancel (plug-in must override)
# Args: amount in cents, reference (our sale-in-progress tag)
sub start {croak ref($_[0]) . ' does not implement start'}

# Check a charge; returns {state => pending|approved|declined|canceled|error, ref, message}
# Args: handle from start (plug-in must override)
sub poll {croak ref($_[0]) . ' does not implement poll'}

# Ask the reader to abandon a charge (plug-in must override)
sub cancel {croak ref($_[0]) . ' does not implement cancel'}

1;

__END__

=head1 NAME

htx::card - base class for card-payment plug-ins

=head1 DESCRIPTION

Each card processor is a plug-in class C<htx::card::NAME>, chosen by

    [card]
    via: square

and configured from its own section (C<[square]>). A plug-in implements:

=over

=item C<start($cents, $reference)>

Send the amount to the reader and return a handle at once; never wait
for the customer.

=item C<poll($handle)>

Return C<{state, ref, message}>: C<pending> while the customer taps or
inserts; then C<approved> (C<ref> is the processor's payment ID),
C<declined>, C<canceled> or C<error>.

=item C<cancel($handle)>

Ask the reader to abandon the charge.

=back

The POS screen polls every half second, so it stays responsive while the
customer pays, and the clerk can cancel at any time.

=cut
