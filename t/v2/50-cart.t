use strict;
use warnings;
use Test::More;
use lib 'lib';
use htx::cart;

#<<<
my $adv  = {product_id => 'ADV',  name => 'Adventure', price_cents => 1800};
my $feed = {product_id => 'FEED', name => 'Ani-Feed',  price_cents =>  300};
#>>>

my $c = htx::cart->new;
$c->add($adv, 2, 'S1');
$c->add($adv, 1, 'S1');
$c->add($adv, 1, 'S2');
$c->add($feed);
is(scalar($c->lines), 3,    'same product+session merges; other session separate');
is($c->count,         5,    'item count');
is($c->total,         7500, 'total');
is_deeply([$c->quick_cash], [7500, 8000, 10000], 'quick cash: exact, next 10s and 20s, $100');

$c->add($feed, -1);
is(scalar($c->lines), 2,    'qty to zero drops line');
is($c->total,         7200, 'total after removal');

is($c->pay('card', 2000, 'sq-1'), 0,    'partial card, no change');
is($c->due,                       5200, 'due after card');
ok(!eval {$c->pay('card', 9000); 1}, 'card cannot overpay');
is($c->pay('cash', 6000), 800, 'cash overpay returns change');
ok($c->settled, 'settled');
is($c->paid,                                                      7200, 'payments net to total');
is((grep {$_->{amount_cents} < 0} $c->payments)[0]{amount_cents}, -800, 'change recorded');

$c->clear;
is($c->total, 0, 'cleared');
ok(!$c->settled, 'empty cart is not settled');
done_testing;
