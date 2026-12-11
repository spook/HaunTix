package htx::card::square;
use strict;
use warnings;
use parent 'htx::card';
use Carp qw(croak);
use htx::http;

my %STATE = (
    PENDING          => 'pending',
    IN_PROGRESS      => 'pending',
    CANCEL_REQUESTED => 'pending',
    CANCELED         => 'canceled',
    COMPLETED        => 'approved',
);

# HTTP client: Square API (sandbox when [square] sandbox is set), bearer token
sub make_http {
    my ($self) = @_;
    #<<<
    my $base = $self->setting('sandbox')
             ? 'https://connect.squareupsandbox.com/v2'
            : 'https://connect.squareup.com/v2'
             ;
    return htx::http->from_config($self->{cfg}, $self->{name},
                                  base => $self->setting('base', $base),
                                  auth => ['bearer', $self->_token]);
    #>>>
}

# Access token: [square] access_token, else a gpg-sealed file (token_gpg + token_passphrase)
# The sealed plaintext is two lines, environment label then token; the label must match sandbox
sub _token {
    my ($self) = @_;
    my $tok = $self->setting('access_token');
    return $tok
        if defined $tok && $tok ne q{};
    my $file = $self->{cfg}->need("$self->{name}.token_gpg");
    my $pass = $self->{cfg}->need("$self->{name}.token_passphrase");
    my $want = $self->setting('sandbox') ? 'sandbox' : 'production';
    #<<<
    open my $fh, '-|', $self->setting('gpg', '/usr/bin/gpg'),
        qw(--batch --quiet --decrypt --passphrase-file), $pass, $file
        or croak "Square token: cannot run gpg: $!";
    #>>>
    my $label = <$fh>;
    $tok = <$fh>;
    close $fh;
    croak "Square token: gpg could not open $file"
        if !defined $tok;
    chomp $label;
    chomp $tok;
    croak "Square token: $file is sealed for '$label', but this station wants '$want'"
        if $label ne $want;
    return $tok;
}

# Square API headers (pinned API version)
sub _hdr {
    my ($self) = @_;
    return {'Square-Version' => $self->setting('api_version', '2024-10-17')};
}

# Send a Terminal checkout to this station's paired Square Terminal
# Args: amount in cents, reference (also makes the idempotency key unique per attempt)
sub start {
    my ($self, $cents, $ref) = @_;
    my $dev = $self->{cfg} ? $self->{cfg}->need("$self->{name}.device_id") : $self->{device_id};
    #<<<
    my $body = {
        idempotency_key => join('-', $ref // 'htx', $cents, time, $$, int rand 1e6),
        checkout        => {
            amount_money   => {amount => $cents + 0, currency => $self->setting('currency', 'USD')},
            reference_id   => $ref,
            device_options => {device_id => $dev, skip_receipt_screen => \1},
        },
    };
    #>>>
    my $r = $self->http->request('POST', '/terminals/checkouts', $body, $self->_hdr);
    croak 'Square checkout: ' . _err($r)
        if !$r->{ok};
    return {id => $r->{data}{checkout}{id}};
}

# First error detail from a Square response
sub _err {
    my ($r) = @_;
    my $e = ($r->{data}{errors} || [])->[0] || {};
    return "$r->{status} " . ($e->{detail} // $e->{code} // $r->{reason});
}

# Check the checkout's status
sub poll {
    my ($self, $h) = @_;
    my $r = $self->http->request('GET', "/terminals/checkouts/$h->{id}", undef, $self->_hdr);
    return {state => 'pending', message => 'No answer from Square yet (' . _err($r) . ')'}
        if !$r->{ok};
    my $c  = $r->{data}{checkout} || {};
    my $st = $STATE{$c->{status} // q{}} // 'error';
    #<<<
    my %msg = (pending  => 'Tap, insert or swipe on the terminal',
               approved => 'Approved',
               canceled => 'Canceled' . ($c->{cancel_reason} ? " ($c->{cancel_reason})" : q{}),
               error    => 'Unexpected status ' . ($c->{status} // '?'));
    #>>>
    return {state => $st, ref => ($c->{payment_ids} || [])->[0], message => $msg{$st}};
}

# Ask the terminal to cancel the checkout
sub cancel {
    my ($self, $h) = @_;
    my $r = $self->http->request('POST', "/terminals/checkouts/$h->{id}/cancel", {}, $self->_hdr);
    return $r->{ok};
}

1;

__END__

=head1 NAME

htx::card::square - Square Terminal plug-in (Terminal API)

=head1 DESCRIPTION

Sends the amount to this station's paired Square Terminal as a Terminal
checkout, then polls the checkout until it completes or is canceled; no
inbound webhook is needed. The Terminal handles tap, chip and swipe, and
a decline shows on the Terminal and leaves the checkout open for another
try or a cancel.

Settings in C<[square]>: C<access_token> (keep it in a local,
unshared config file) or, instead, C<token_gpg> plus C<token_passphrase>:
a gpg-symmetric file whose plaintext is the environment label
(C<sandbox> or C<production>) then the token, decrypted over a pipe on
first use and checked against C<sandbox>; C<device_id> (required; from pairing with the
Devices API), and optional C<sandbox>, C<currency>, C<api_version>,
C<base>, C<proxy>, C<timeout>.

Request and response shapes follow Square's Terminal API as documented;
confirm them in the Square sandbox before the first real charge.

=cut
