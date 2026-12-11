package htx::admit;
use strict;
use warnings;
use Carp  qw(croak);
use POSIX qw(strftime);
use htx::id;
use htx::log;

# Create the gate checker
# Args: dbh, station, plugins ({name => htx::online plug-in}; used for check-in calls)
sub new {
    my ($class, %a) = @_;
    croak "dbh and station required"
        if !$a{dbh} || !$a{station};
    return bless {plugins => {}, %a}, $class;
}

# Judge a scanned code against the local copy of online tickets and record the scan
# Returns {result => ok|used|void|wrong_day|unknown, ticket => row or undef}
# Args: code, epoch time (default now)
sub scan {
    my ($self, $code, $now) = @_;
    my $dbh = $self->{dbh};
    $code =~ s/^\s+|\s+$//g;
    my $t = $dbh->selectrow_hashref(
        "select * from online_ticket where barcode = ?
          order by (status = 'valid' and checked_in = 0) desc, synced_at desc limit 1",
        undef, $code
    );
    my $today = strftime('%Y-%m-%d', localtime($now // time));
    my $day   = $t && $t->{starts_at} ? substr($t->{starts_at}, 0, 10) : $today;
    #<<<
    my $res = !$t                     ? 'unknown'
            : $t->{status} ne 'valid' ? 'void'
            : $t->{checked_in}        ? 'used'
            : $day ne $today          ? 'wrong_day'
            :                           'ok'
            ;
    #>>>
    my $sid = htx::id->next_id($dbh, $self->{station}, 'scan') =~ s/^(\w)-/$1C/r;
    $dbh->begin_work;
    $dbh->do(
        'insert into scan (scan_id, station_id, barcode, result, source, ext_id)
         values (?, ?, ?, ?, ?, ?)', undef, $sid, $self->{station}, $code, $res,
        $t ? @$t{qw(source ext_id)} : (undef, undef)
    );
    $self->_checkin($t)
        if $res eq 'ok';
    $dbh->commit;
    htx::log->info('scan %s: %s%s', $code, $res, $t ? " ($t->{source})" : q{});
    return {result => $res, ticket => $t};
}

# Mark a ticket used locally and queue the service's check-in call
sub _checkin {
    my ($self, $t) = @_;
    my $dbh = $self->{dbh};
    $dbh->do('update online_ticket set checked_in = 1 where source = ? and ext_id = ?',
        undef, @$t{qw(source ext_id)});
    my $p = $self->{plugins}{$t->{source}};
    if (!$p) {
        htx::log->warn('no %s plug-in loaded: check-in for %s not queued',
            $t->{source}, $t->{ext_id});
        return;
    }
    my ($method, $path, $body) = @{$p->checkin_call($t)};
    my $oid = htx::id->next_id($dbh, $self->{station}, 'outbox') =~ s/^(\w)-/$1O/r;
    $dbh->do(
        'insert into outbox (outbox_id, station_id, service, method, path, body)
         values (?, ?, ?, ?, ?, ?)', undef, $oid, $self->{station}, $t->{source}, $method, $path,
        $body
    );
    return;
}

1;

__END__

=head1 NAME

htx::admit - the gate check: is this online ticket good, right now, here?

=head1 DESCRIPTION

Works only from the local C<online_ticket> copy, so it answers instantly
with no network. Verdicts: ok, used, void, wrong_day, unknown. Every scan
is recorded. An ok ticket is marked used at once, and its check-in is
queued for the owning plug-in, which C<htx-online-sync> delivers.

=cut
