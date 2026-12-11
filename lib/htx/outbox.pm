package htx::outbox;
use strict;
use warnings;
use htx::log;

# Send this station's pending outbox calls; returns (sent, failed)
# Args: dbh, station, clients ({service => htx::http}), max tries before giving up
sub flush {
    my ($class, %a) = @_;
    my $dbh  = $a{dbh};
    my $max  = $a{max_tries} || 20;
    my $todo = $dbh->selectall_arrayref(
        'select * from outbox where station_id = ? and done_at is null and tries < ?
          order by created_at, outbox_id', {Slice => {}}, $a{station}, $max
    );
    my $sent = 0;
    my $fail = 0;
    for my $o (@$todo) {
        my $http = $a{clients}{$o->{service}};
        next if !$http;
        #<<<
        my $r = $http->request($o->{method}, $o->{path}, $o->{body},
                               {'Content-Type' => 'application/x-www-form-urlencoded'});
        #>>>
        if ($r->{ok}) {
            $dbh->do(
                'update outbox set done_at = current_timestamp(3), tries = tries + 1
                       where outbox_id = ?', undef, $o->{outbox_id}
            );
            $sent++;
            next;
        }
        $dbh->do(
            'update outbox set tries = tries + 1, last_error = ? where outbox_id = ?',
            undef, substr("$r->{status} $r->{reason}", 0, 255),
            $o->{outbox_id}
        );
        $fail++;
        htx::log->warn('outbox %s %s %s: %s %s',
            $o->{outbox_id}, $o->{method}, $o->{path}, $r->{status}, $r->{reason});
        last if $r->{status} == 599;    # network down: stop, retry later in order
    }
    return ($sent, $fail);
}

1;

__END__

=head1 NAME

htx::outbox - deliver queued calls to outside services when the network allows

=head1 DESCRIPTION

Calls are sent in the order they were queued, and only this station's own
rows. A transport failure (status 599) stops the round, so nothing jumps
the queue. Other failures count a try and move on; after C<max_tries> a
row is left for a person to look at.

=cut
