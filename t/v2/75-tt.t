use strict;
use warnings;
use Test::More;
use POSIX qw(strftime);
use lib 'lib';
use htx::http;
use htx::outbox;
use htx::schema;
use htx::store;
use htx::tt;

plan skip_all => 'set HTX_TEST_DSN (and HTX_TEST_USER/PASS) for database tests'
    if !$ENV{HTX_TEST_DSN};

# Fake HTTP::Tiny: replays canned responses, records requests
package FakeHTTP {

    # Args: list of response hashes to return in order
    sub new {my ($c, @r) = @_; bless {r => \@r, log => []}, $c}

    # Record the call and return the next canned response
    sub request {
        my ($s, $m, $u, $o) = @_;
        push @{$s->{log}}, [$m, $u, $o];
        return shift(@{$s->{r}}) // {success => 0, status => 599, reason => 'no more'};
    }
}

# A JSON response
sub json {
    my ($body) = @_;
    return {
        success => 1,
        status  => 200,
        reason  => 'OK',
        headers => {'content-type' => 'application/json'},
        content => $body
    };
}

#<<<
my $s = htx::store->connect(dsn  => $ENV{HTX_TEST_DSN}, user => $ENV{HTX_TEST_USER},
                            pass => $ENV{HTX_TEST_PASS}, station => 'A');
#>>>
my $dbh = $s->dbh;
$dbh->do("drop table if exists `$_`") for map {$_->[0]} @{$dbh->selectall_arrayref('show tables')};
htx::schema->migrate($dbh, 'share/sql/v2');

my $today = strftime('%Y-%m-%d', localtime);
#<<<
my $f = FakeHTTP->new(
    json(qq({"data":[{"id":"it_1","barcode":"111","status":"valid","event_start":"$today 10:00:00","full_name":"Pat"},
                     {"id":"it_2","barcode":"222","status":"valid","event_start":"$today 10:00:00"}],
             "links":{"next":"/issued_tickets?starting_after=it_2"}})),
    json(qq({"data":[{"id":"it_3","barcode":"333","status":"void"},
                     {"id":"it_4","barcode":"444","status":"valid","event_start":"2020-01-01 10:00:00"},
                     {"id":"it_5","barcode":"555","status":"valid","checked_in":"true"}],
             "links":{"next":null}})),
);
#>>>
my $http
    = htx::http->new(base => 'https://api.tickettailor.com/v1', auth => ['basic', 'k'], http => $f);
my $tt = htx::tt->new(http => $http, dbh => $dbh, station => 'A');
is($tt->sync_issued(event_id => 'ev_9'), 5, 'two pages synced');
like($f->{log}[1][1], qr/starting_after=it_2/, 'pagination follows the last id');
like($f->{log}[0][1], qr/event_id=ev_9/,       'query passed through');

is($tt->scan(' 111 ')->{result},                       'ok',        'valid ticket today');
is($tt->scan('111')->{result},                         'used',      'second scan says used');
is($tt->scan('333')->{result},                         'void',      'void ticket');
is($tt->scan('444')->{result},                         'wrong_day', 'other day');
is($tt->scan('555')->{result},                         'used',      'already checked in at TT');
is($tt->scan('999')->{result},                         'unknown',   'not in the mirror');
is($dbh->selectrow_array('select count(*) from scan'), 6,           'every scan recorded');
is($dbh->selectrow_array('select count(*) from outbox where done_at is null'),
    1, 'one check-in queued');

# Network down: nothing sent, try counted, queue kept
my $down = htx::http->new(retries => 0, http => FakeHTTP->new());
is_deeply([htx::outbox->flush(dbh => $dbh, station => 'A', clients => {tt => $down})],
    [0, 1], 'offline');
my $ok = FakeHTTP->new(json('{"id":"ci_1"}'));
my $up = htx::http->new(base => 'https://api.tickettailor.com/v1', http => $ok, retries => 0);
is_deeply([htx::outbox->flush(dbh => $dbh, station => 'A', clients => {tt => $up})], [1, 0],
    'sent');
is($ok->{log}[0][0], 'POST', 'check-in is a POST');
like($ok->{log}[0][1], qr{/v1/check_ins$}, 'to check_ins');
is($ok->{log}[0][2]{content}, 'issued_ticket_id=it_1&quantity=1',                 'form body');
is($dbh->selectrow_array('select count(*) from outbox where done_at is null'), 0, 'queue empty');

# A re-sync must not undo a local check-in that TT has not heard about yet
$f = FakeHTTP->new(
    json(
        '{"data":[{"id":"it_2","barcode":"222","status":"valid","checked_in":"false"}],"links":{}}')
);
$tt->scan('222');
htx::tt->new(http => htx::http->new(http => $f), dbh => $dbh, station => 'A')->sync_issued;
is($tt->scan('222')->{result}, 'used', 'local check-in survives re-sync');
done_testing;
