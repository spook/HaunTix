package htx::http;
use strict;
use warnings;
use Carp qw(croak);
use HTTP::Tiny;
use JSON::PP;
use MIME::Base64 qw(encode_base64);

my $JSON = JSON::PP->new->utf8->canonical;

# Create a client for one external service
# Args: proxy (URL, '' = none, undef = from environment), timeout, retries, agent,
#       base (URL prefix), auth (['basic', user, pass] or ['bearer', token]), http (test hook)
sub new {
    my ($class, %a) = @_;
    my $self = bless {
        base    => $a{base} || q{},
        auth    => $a{auth},
        retries => $a{retries} // 2,
    }, $class;
    my %ht = (
        timeout    => $a{timeout} || 10,
        agent      => $a{agent}   || 'htx/2',
        verify_SSL => 1,
    );
    if (defined $a{proxy}) {
        $ht{proxy}       = $a{proxy} || undef;    # '' disables any env proxy
        $ht{http_proxy}  = $a{proxy} || undef;
        $ht{https_proxy} = $a{proxy} || undef;
    }
    $self->{http} = $a{http} || HTTP::Tiny->new(%ht);
    return $self;
}

# Build a client from a config object and a section name (e.g. 'tt', 'square')
# Args: config, section; [http] holds shared proxy/timeout defaults
sub from_config {
    my ($class, $cfg, $sec, %more) = @_;
    my $proxy = $cfg->get("$sec.proxy", $cfg->get('http.proxy'));
    return $class->new(
        proxy   => $proxy,
        timeout => $cfg->get("$sec.timeout", $cfg->get('http.timeout', 10)),
        retries => $cfg->get("$sec.retries", $cfg->get('http.retries', 2)),
        base    => $cfg->get("$sec.base",    q{}),
        %more,
    );
}

# Headers for a request, including authorization
sub _headers {
    my ($self, $extra) = @_;
    my %h    = (Accept => 'application/json', %{$extra || {}});
    my $auth = $self->{auth} or return \%h;
    if ($auth->[0] eq 'basic') {
        $h{Authorization} = 'Basic ' . encode_base64("$auth->[1]:" . ($auth->[2] // q{}), q{});
    }
    elsif ($auth->[0] eq 'bearer') {
        $h{Authorization} = "Bearer $auth->[1]";
    }
    else {
        croak "unknown auth type $auth->[0]";
    }
    return \%h;
}

# Perform a request, retrying transport failures and 429/5xx; returns a result hash
# Args: method, path (appended to base), body (ref = JSON-encoded), headers
sub request {
    my ($self, $method, $path, $body, $hdrs) = @_;
    my $url = $path =~ m{^https?://} ? $path : $self->{base} . $path;
    my %opt = (headers => $self->_headers($hdrs));
    if (ref $body) {
        $opt{content} = $JSON->encode($body);
        $opt{headers}{'Content-Type'} = 'application/json';
    }
    elsif (defined $body) {
        $opt{content} = $body;
    }
    my $r;
    for my $try (0 .. $self->{retries}) {
        $r = $self->{http}->request($method, $url, \%opt);
        last if $r->{success};
        last if $r->{status} != 599 && $r->{status} != 429 && $r->{status} < 500;
        select(undef, undef, undef, 0.25 * 2**$try) if $try < $self->{retries};
    }
    my $data;
    $data = eval {$JSON->decode($r->{content})}
        if ($r->{headers}{'content-type'} // q{}) =~ /json/ && length($r->{content} // q{});
    return {
        ok     => $r->{success} ? 1 : 0,
        status => $r->{status},
        reason => $r->{reason},
        data   => $data,
        raw    => $r->{content},
    };
}

# GET convenience wrapper
sub get {my ($s, $p, $h) = @_; $s->request('GET', $p, undef, $h)}

# POST convenience wrapper
sub post {my ($s, $p, $b, $h) = @_; $s->request('POST', $p, $b, $h)}

1;

__END__

=head1 NAME

htx::http - the one HTTP door to the outside world (Ticket Tailor, Square)

=head1 DESCRIPTION

Every outbound HTTP call goes through here, so proxy, timeout, retry and
authorization policy live in one place. With no proxy configured, the usual
C<https_proxy>/C<http_proxy>/C<no_proxy> environment variables apply
(HTTP::Tiny honours them). A configured C<proxy> overrides the environment,
and C<proxy => ''> forces a direct connection.

Station-to-station database traffic never goes through this module.

=cut
