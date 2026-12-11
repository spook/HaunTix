use strict;
use warnings;
use Test::More;
use JSON::PP;
use lib 'lib';
use htx::card;
use htx::config;
use htx::http;

# Fake HTTP::Tiny: replays canned responses, records requests
package FakeHTTP {

    # Args: list of response hashes to return in order
    sub new {my ($c, @r) = @_; bless {r => \@r, log => []}, $c}

    # Record the call and return the next canned response
    sub request {
        my ($s, $m, $u, $o) = @_;
        push @{$s->{log}}, [$m, $u, $o];
        return shift(@{$s->{r}})
            // {success => 0, status => 599, reason => 'no more', headers => {}};
    }
}

# A JSON response
sub json {
    my ($code, $body) = @_;
    return {
        success => $code < 300 ? 1 : 0,
        status  => $code,
        reason  => 'x',
        headers => {'content-type' => 'application/json'},
        content => $body
    };
}

# Demo reader
my $d = htx::card->load('demo', undef);
is($d->name, 'demo', 'demo loads');
my $h = $d->start(1500, 'r1');
is($d->poll($h)->{state}, 'pending', 'pending at first');
$h->{t0} -= 2;
is($d->poll($h)->{state}, 'approved', 'approved after the delay');
my $h2 = $d->start(1513, 'r2');
$h2->{t0} -= 2;
is($d->poll($h2)->{state}, 'declined', 'amounts ending in 13 cents decline');
ok(!eval {htx::card->load('Bad-Name', undef); 1}, 'bad plug-in name refused');
ok(!eval {htx::card->new->start(1);           1}, 'base start must be overridden');

# Square Terminal, against canned API responses
my $cfgf = "/tmp/htx-card-test-$$.conf";
open my $fh, '>', $cfgf or die $!;
print $fh "[card]\nvia: square\n\n[square]\naccess_token: tok\ndevice_id: dev-1\nsandbox: 1\n";
close $fh;
my $cfg = htx::config->load($cfgf);
unlink $cfgf;
#<<<
my $f = FakeHTTP->new(
    json(200, '{"checkout":{"id":"co_1","status":"PENDING"}}'),
    json(200, '{"checkout":{"id":"co_1","status":"IN_PROGRESS"}}'),
    json(200, '{"checkout":{"id":"co_1","status":"COMPLETED","payment_ids":["pay_9"]}}'),
    json(200, '{"checkout":{"id":"co_2","status":"PENDING"}}'),
    json(200, '{"checkout":{"id":"co_2","status":"CANCEL_REQUESTED"}}'),
    json(200, '{"checkout":{"id":"co_2","status":"CANCELED","cancel_reason":"BUYER_CANCELED"}}'),
    json(400, '{"errors":[{"code":"BAD_REQUEST","detail":"device offline"}]}'),
);
#>>>
my $sq = htx::card->load_configured($cfg);
isa_ok($sq, 'htx::card::square');
$sq->{http} = $sq->make_http;
$sq->{http}{http} = $f;
my $co = $sq->start(3300, 'htx-1');
is($co->{id}, 'co_1', 'checkout created');
my ($m, $u, $o) = @{$f->{log}[0]};
is($m, 'POST',                                                       'POST');
is($u, 'https://connect.squareupsandbox.com/v2/terminals/checkouts', 'sandbox endpoint');
is($o->{headers}{Authorization}, 'Bearer tok',                       'bearer token');
ok($o->{headers}{'Square-Version'}, 'API version pinned');
my $b = JSON::PP->new->decode($o->{content});
is($b->{checkout}{amount_money}{amount},      3300,    'amount in cents');
is($b->{checkout}{device_options}{device_id}, 'dev-1', 'paired device');
ok(length $b->{idempotency_key}, 'idempotency key');
is($sq->poll($co)->{state}, 'pending', 'in progress is pending');
my $done = $sq->poll($co);
is_deeply([@$done{qw(state ref)}], ['approved', 'pay_9'], 'completed: approved with payment id');
my $co2 = $sq->start(500, 'htx-2');
is($sq->poll($co2)->{state}, 'pending', 'cancel requested still pending');
like($sq->poll($co2)->{message}, qr/Canceled \(BUYER_CANCELED\)/, 'canceled with reason');
ok(!eval {$sq->start(100, 'x'); 1}, 'API error dies');
like($@, qr/400 device offline/, 'error detail reported');
done_testing;
