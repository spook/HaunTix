use strict;
use warnings;
use Test::More;
use lib 'lib';
use htx::http;

# Fake HTTP::Tiny: replays canned responses, records requests
package FakeHTTP {

    # Args: list of response hashes to return in order
    sub new {my ($c, @r) = @_; bless {r => \@r, log => []}, $c}

    # Record the call and return the next canned response
    sub request {
        my ($s, $m, $u, $o) = @_;
        push @{$s->{log}}, [$m, $u, $o];
        return shift @{$s->{r}};
    }
}

#<<<
my $okj = {success => 1, status => 200, reason => 'OK',
           headers => {'content-type' => 'application/json'}, content => '{"a":1}'};
my $bad = {success => 0, status => 503, reason => 'Busy', headers => {}, content => q{}};
my $nf  = {success => 0, status => 404, reason => 'NF',   headers => {}, content => q{}};
#>>>

my $f = FakeHTTP->new($okj);
my $n = htx::http->new(base => 'https://api.x/v1', auth => ['basic', 'key'], http => $f);
my $r = $n->get('/events');
ok($r->{ok}, 'ok result');
is_deeply($r->{data}, {a => 1}, 'json decoded');
is($f->{log}[0][1],                         'https://api.x/v1/events', 'base prefixed');
is($f->{log}[0][2]{headers}{Authorization}, 'Basic a2V5Og==', 'basic auth, blank password');

$f = FakeHTTP->new($bad, $bad, $okj);
$n = htx::http->new(retries => 2, http => $f, auth => ['bearer', 'tok']);
$r = $n->post('https://sq/x', {amount => 5});
ok($r->{ok}, 'retried 5xx until success');
is(scalar @{$f->{log}},                     3,              'three attempts');
is($f->{log}[0][2]{content},                '{"amount":5}', 'json body');
is($f->{log}[0][2]{headers}{Authorization}, 'Bearer tok',   'bearer auth');

$f = FakeHTTP->new($nf, $okj);
$r = htx::http->new(retries => 2, http => $f)->get('http://x/');
ok(!$r->{ok} && $r->{status} == 404, '4xx not retried');
is(scalar @{$f->{log}}, 1, 'one attempt');

my $real = htx::http->new(proxy => 'http://px:3128');
is($real->{http}{https_proxy}, 'http://px:3128', 'configured proxy reaches HTTP::Tiny');
{
    local $ENV{https_proxy} = 'http://envpx:8080';
    is(htx::http->new(proxy => q{})->{http}{https_proxy}, undef, "proxy '' forces direct");
    is(htx::http->new->{http}{https_proxy}, 'http://envpx:8080', 'env proxy used by default');
}

done_testing;
