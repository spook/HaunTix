use strict;
use warnings;
use Test::More;
use JSON::PP;
use Time::HiRes qw(time);
use lib 'lib';
use htx::cart;
use htx::schema;
use htx::store;

plan skip_all => 'set HTX_TEST_DSN (and HTX_TEST_USER/PASS) for database tests'
    if !$ENV{HTX_TEST_DSN};

#<<<
my $s = htx::store->connect(dsn  => $ENV{HTX_TEST_DSN}, user => $ENV{HTX_TEST_USER},
                            pass => $ENV{HTX_TEST_PASS}, station => 'A');
#>>>
my $dbh = $s->dbh;
$dbh->do("drop table if exists `$_`") for map {$_->[0]} @{$dbh->selectall_arrayref('show tables')};
htx::schema->migrate($dbh, 'share/sql/v2');

open my $fh, '<', 'share/demo/products.json' or die $!;
my $demo = JSON::PP->new->decode(do {local $/; <$fh>});
is($s->put_products($demo), scalar @$demo, 'products loaded');
my $p = $s->products;
is($p->[0]{product_id}, $demo->[0]{product_id}, 'button order kept');

my $c = htx::cart->new;
$c->add($p->[0], 2);
$c->add($p->[4]);
ok(!eval {$s->save_sale($c); 1}, 'unsettled cart refused');
$c->pay('card', 1000, 'sq-1');
$c->pay('cash', 5000);
my $t0 = time;
my $id = $s->save_sale($c, 'kim');
my $ms = (time - $t0) * 1000;
like($id, qr/^A-\d{8}-0001$/, "sale saved as $id");
diag(sprintf 'save_sale took %.1f ms', $ms);
#<<<
is_deeply($dbh->selectrow_arrayref('select total_cents, status, clerk from sale where sale_id = ?',
                                   undef, $id), [3300, 'paid', 'kim'], 'sale row');
#>>>
is($dbh->selectrow_array('select sum(ext_cents) from sale_line where sale_id = ?', undef, $id),
    3300, 'lines sum to total');
is($dbh->selectrow_array('select sum(amount_cents) from payment where sale_id = ?', undef, $id),
    3300, 'payments net to total (change is a negative cash row)');
is($dbh->selectrow_array('select count(*) from payment where sale_id = ?', undef, $id),
    3, 'card, cash tendered, change');

my $c2 = htx::cart->new;
$c2->add($p->[1]);
$c2->pay('cash', 1200);
like($s->save_sale($c2), qr/-0002$/, 'next sale numbered');
done_testing;
