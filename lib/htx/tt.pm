package htx::tt;
use strict;
use warnings;
use Carp        qw(croak);
use POSIX       qw(strftime);
use URI::Escape qw(uri_escape);
use htx::id;
use htx::log;

# Create a Ticket Tailor client
# Args: http (htx::http, base https://api.tickettailor.com/v1, basic auth with the API key),
#       dbh (station database), station (letter)
sub new {
    my ($class, %a) = @_;
    croak "http, dbh and station required"
        if !$a{http} || !$a{dbh} || !$a{station};
    return bless {%a}, $class;
}

# Map one API issued-ticket record to our row (field names per TT API v1; verify)
sub _row {
    my ($t) = @_;
    #<<<
    return {
        tt_ticket_id => $t->{id},
        barcode      => $t->{barcode},
        tt_order_id  => $t->{order_id},
        tt_event_id  => $t->{event_id},
        ticket_type  => $t->{description} // $t->{ticket_type_id},
        holder       => $t->{full_name},
        starts_at    => $t->{event_start} // undef,
        status       => $t->{status} // 'valid',
        checked_in   => ($t->{checked_in} // q{}) =~ /^(1|true)$/i ? 1 : 0,
    };
    #>>>
}

# Pull issued tickets into tt_issued_ticket, following pagination; returns rows upserted
# Args: query params (e.g. event_id => ...)
sub sync_issued {
    my ($self, %q) = @_;
    my $dbh = $self->{dbh};
    my $sth = $dbh->prepare(
        'insert into tt_issued_ticket (tt_ticket_id, barcode, tt_order_id, tt_event_id,
           ticket_type, holder, starts_at, status, checked_in)
         values (?, ?, ?, ?, ?, ?, ?, ?, ?)
         on duplicate key update barcode = values(barcode), status = values(status),
           holder = values(holder), ticket_type = values(ticket_type),
           starts_at = values(starts_at), checked_in = greatest(checked_in, values(checked_in)),
           synced_at = current_timestamp(3)'
    );
    my $n     = 0;
    my $after = undef;
    while (1) {
        my %p  = (%q, $after ? (starting_after => $after) : ());
        my $qs = join '&', map {"$_=" . uri_escape($p{$_})} sort keys %p;
        my $r  = $self->{http}->get('/issued_tickets' . ($qs ? "?$qs" : q{}));
        croak "TT issued_tickets: $r->{status} $r->{reason}"
            if !$r->{ok};
        my $list = $r->{data}{data} || [];
        for my $t (@$list) {
            my $row = _row($t);
            #<<<
            $sth->execute(@$row{qw(tt_ticket_id barcode tt_order_id tt_event_id ticket_type
                                   holder starts_at status checked_in)});
            #>>>
            $n++;
        }
        last if !@$list || !($r->{data}{links}{next});
        $after = $list->[-1]{id};
    }
    htx::log->info('tt sync: %d issued tickets', $n);
    return $n;
}

# Judge a scanned barcode against the local mirror and record the scan
# Returns {result => ok|used|void|wrong_day|unknown, ticket => row or undef}
# Args: barcode, epoch time (default now)
sub scan {
    my ($self, $code, $now) = @_;
    my $dbh = $self->{dbh};
    $code =~ s/^\s+|\s+$//g;
    my $t
        = $dbh->selectrow_hashref('select * from tt_issued_ticket where barcode = ?', undef, $code);
    my $today = strftime('%Y-%m-%d', localtime($now // time));
    #<<<
    my $res = !$t                                                  ? 'unknown'
            : $t->{status} ne 'valid'                              ? 'void'
            : $t->{checked_in}                                     ? 'used'
            : $t->{starts_at} && substr($t->{starts_at}, 0, 10) ne $today ? 'wrong_day'
            :                                                        'ok'
            ;
    #>>>
    my $sid = htx::id->next_id($dbh, $self->{station}, 'scan') =~ s/^(\w)-/$1C/r;
    $dbh->begin_work;
    $dbh->do(
        'insert into scan (scan_id, station_id, barcode, result, tt_ticket_id)
         values (?, ?, ?, ?, ?)', undef, $sid, $self->{station}, $code, $res,
        $t ? $t->{tt_ticket_id} : undef
    );
    if ($res eq 'ok') {
        $dbh->do('update tt_issued_ticket set checked_in = 1 where tt_ticket_id = ?',
            undef, $t->{tt_ticket_id});
        my $oid = htx::id->next_id($dbh, $self->{station}, 'outbox') =~ s/^(\w)-/$1O/r;
        $dbh->do(
            'insert into outbox (outbox_id, station_id, service, method, path, body)
             values (?, ?, ?, ?, ?, ?)', undef, $oid, $self->{station}, 'tt', 'POST',
            '/check_ins', "issued_ticket_id=$t->{tt_ticket_id}&quantity=1"
        );
    }
    $dbh->commit;
    return {result => $res, ticket => $t};
}

1;

__END__

=head1 NAME

htx::tt - Ticket Tailor: mirror issued tickets, judge scans, queue check-ins

=head1 DESCRIPTION

C<sync_issued> copies issued tickets into the local C<tt_issued_ticket>
table, so scanning works with no internet. C<scan> gives a verdict from
that copy (ok, used, void, wrong day, unknown), records the scan, marks
the ticket used locally, and queues the TT check-in in the outbox, which
L<htx::outbox> sends when the network allows.

The API field names in C<_row> and the check-in request format follow
Ticket Tailor's v1 API as understood today. Confirm them against the live
API before the first real sync.

=cut
