package htx::online::tt;
use strict;
use warnings;
use parent 'htx::online';
use Carp        qw(croak);
use URI::Escape qw(uri_escape);
use htx::http;
use htx::log;

# HTTP client: TT API v1, basic auth with the API key as user and a blank password
sub make_http {
    my ($self) = @_;
    #<<<
    return htx::http->from_config($self->{cfg}, $self->{name},
                                  base => $self->setting('base', 'https://api.tickettailor.com/v1'),
                                  auth => ['basic', $self->{cfg}->need("$self->{name}.api_key")]);
    #>>>
}

# Map one TT issued-ticket record to an online_ticket row (field names per TT API v1; verify)
sub _row {
    my ($t) = @_;
    #<<<
    return {
        ext_id       => $t->{id},
        barcode      => $t->{barcode},
        ext_order_id => $t->{order_id},
        ext_event_id => $t->{event_id},
        ticket_type  => $t->{description} // $t->{ticket_type_id},
        holder       => $t->{full_name},
        starts_at    => $t->{event_start},
        status       => $t->{status} // 'valid',
        checked_in   => ($t->{checked_in} // q{}) =~ /^(1|true)$/i ? 1 : 0,
    };
    #>>>
}

# Pull issued tickets for each configured event (or the given ones); returns the count
# Args: optional list of TT event ids (default: [tt] event_ids)
sub sync {
    my ($self, @events) = @_;
    @events = grep {$_ ne q{}} split /[,\s]+/, $self->setting('event_ids', q{})
        if !@events;
    my $n = 0;
    for my $ev (@events) {
        $n += $self->_sync_event($ev);
    }
    htx::log->info('%s sync: %d issued tickets', $self->name, $n);
    return $n;
}

# Pull one event's issued tickets, following pagination
sub _sync_event {
    my ($self, $ev) = @_;
    my $n     = 0;
    my $after = undef;
    while (1) {
        my $qs
            = 'event_id='
            . uri_escape($ev)
            . ($after ? '&starting_after=' . uri_escape($after) : q{});
        my $r = $self->http->get("/issued_tickets?$qs");
        croak "TT issued_tickets: $r->{status} $r->{reason}"
            if !$r->{ok};
        my $list = $r->{data}{data} || [];
        $self->put_ticket(_row($_)) for @$list;
        $n += @$list;
        last if !@$list || !$r->{data}{links}{next};
        $after = $list->[-1]{id};
    }
    return $n;
}

# TT check-in for one ticket
sub checkin_call {
    my ($self, $t) = @_;
    return ['POST', '/check_ins', 'issued_ticket_id=' . uri_escape($t->{ext_id}) . '&quantity=1'];
}

1;

__END__

=head1 NAME

htx::online::tt - Ticket Tailor plug-in

=head1 DESCRIPTION

Syncs issued tickets for the events in C<[tt] event_ids> and checks
tickets in through C<POST /check_ins>. Settings in C<[tt]>: C<api_key>
(required; keep it in a local, unshared config file), C<event_ids>, and
optional C<base>, C<proxy>, C<timeout>, C<retries>.

Field names follow Ticket Tailor's v1 API as understood today; confirm
them against the live API before the first real sync.

=cut
