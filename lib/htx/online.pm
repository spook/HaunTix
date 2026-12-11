package htx::online;
use strict;
use warnings;
use Carp qw(croak);
use htx::http;

# Load every online plug-in named in [online] sources; returns {name => plug-in}
# Args: config, dbh, station
sub load_all {
    my ($class, $cfg, $dbh, $station) = @_;
    my %p;
    for my $name (split /[,\s]+/, $cfg->get('online.sources', q{})) {
        next if $name eq q{};
        $p{$name} = $class->load($name, $cfg, $dbh, $station);
    }
    return \%p;
}

# Load one plug-in by name (htx::online::NAME), configured from its own [NAME] section
sub load {
    my ($class, $name, $cfg, $dbh, $station) = @_;
    croak "bad plug-in name '$name'"
        if $name !~ /^[a-z][a-z0-9_]*$/;
    my $mod = "htx::online::$name";
    eval "require $mod; 1" or croak "online plug-in $name: $@";    ## no critic
    return $mod->new(name => $name, cfg => $cfg, dbh => $dbh, station => $station);
}

# Common constructor; plug-ins add their own setup in init()
# Args: name, cfg, dbh, station, http (optional; built from the [NAME] section otherwise)
sub new {
    my ($class, %a) = @_;
    croak "dbh and station required"
        if !$a{dbh} || !$a{station};
    my $self = bless {%a}, $class;
    $self->{name} //= ($class =~ /::(\w+)$/)[0];
    $self->init;
    return $self;
}

# Plug-in setup hook (build the http client, read settings)
sub init { }

# Plug-in name, used as the source in online_ticket and the service in outbox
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

# Store one ticket in the local copy (never clears a local check-in)
# Args: hash with ext_id, barcode, ext_order_id, ext_event_id, ticket_type, holder,
#       starts_at, status, checked_in
sub put_ticket {
    my ($self, $t) = @_;
    $self->{put_sth} //= $self->{dbh}->prepare(
        'insert into online_ticket (source, ext_id, barcode, ext_order_id, ext_event_id,
           ticket_type, holder, starts_at, status, checked_in)
         values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         on duplicate key update barcode = values(barcode), status = values(status),
           holder = values(holder), ticket_type = values(ticket_type),
           starts_at = values(starts_at), checked_in = greatest(checked_in, values(checked_in)),
           synced_at = current_timestamp(3)'
    );
    #<<<
    $self->{put_sth}->execute($self->{name},
                              @$t{qw(ext_id barcode ext_order_id ext_event_id ticket_type
                                     holder starts_at)},
                              $t->{status} // 'valid', $t->{checked_in} ? 1 : 0);
    #>>>
    return;
}

# Pull tickets from the service into the local copy; returns the count (plug-in must override)
sub sync {croak ref($_[0]) . ' does not implement sync'}

# The call that tells the service a ticket was used: [method, path, body]
# Args: online_ticket row (plug-in must override)
sub checkin_call {croak ref($_[0]) . ' does not implement checkin_call'}

1;

__END__

=head1 NAME

htx::online - base class for online ticketing plug-ins

=head1 DESCRIPTION

Each online ticketing service is a plug-in class C<htx::online::NAME>,
listed in the configuration:

    [online]
    sources: tt

    [tt]
    api_key: ...
    event_ids: ev_123, ev_456

A plug-in implements two methods:

=over

=item C<sync>

Fetch the service's tickets and store each through C<put_ticket>, which
writes the shared C<online_ticket> table, so scanning works offline the
same way for every service.

=item C<checkin_call($ticket)>

Return C<[method, path, body]> for the call that marks a ticket used at
the service. L<htx::admit> queues it in the outbox under the plug-in's
name, and C<htx-online-sync> sends it.

=back

Optional: C<init> for setup, C<make_http> to set the API base URL and
authorization. C<setting> reads keys from the plug-in's own section.

=cut
