use strict;
use warnings;
use Test::More;
use JSON::PP;
use lib 'lib';
use htx::card;
use htx::config;
use htx::http;
use htx::card::square;
use File::Temp ();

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

# Sealed token: gpg-symmetric file, label line then token, checked against sandbox
SKIP: {
    skip 'no gpg', 3
        if !-x '/usr/bin/gpg';
    my $dir = File::Temp::tempdir(CLEANUP => 1);
    chmod 0700, $dir;
    $ENV{GNUPGHOME} = $dir;
    open my $pf, '>', "$dir/pass" or die $!;
    print $pf "fixture-passphrase\n";
    close $pf;
    for my $env (qw(sandbox production)) {
        #<<<
        open my $g, '|-', '/usr/bin/gpg', qw(--batch --quiet --yes --symmetric --pinentry-mode loopback
            --passphrase-file), "$dir/pass", '-o', "$dir/$env.gpg"
            or die $!;
        #>>>
        print $g "$env\nfixture-token-$env\n";
        close $g;
    }
    my $sealed = sub {
        my ($sandbox, $file) = @_;
        my $c = htx::card::square->new(name => 'square');
        $c->{cfg} = bless {
            cfg => {
                square => {
                    sandbox                 => $sandbox,
                    access_token_gpg        => $file,
                    access_token_passphrase => "$dir/pass"
                }
            },
            files => []
            },
            'htx::config';
        return $c->_token;
    };
    is $sealed->(1, "$dir/sandbox.gpg"), 'fixture-token-sandbox', 'sealed sandbox token read';
    is $sealed->(0, "$dir/production.gpg"), 'fixture-token-production',
        'sealed production token read';
    ok !eval {$sealed->(1, "$dir/production.gpg"); 1} && $@ =~ /sealed for 'production'/,
        'production token refused on a sandbox station';
}

done_testing;
