use strict;
use warnings;
use Test::More;
use lib 'lib';
use htx::receipt;

#<<<
my %r = (
    venue    => {name => 'Demo Venue', addr1 => '1 Main St', receipt_foot => 'Thanks!\nSee you soon'},
    sale_id  => 'A-20261010-0042',
    clerk    => 'kim',
    time     => 1_791_651_600,
    total    => 3300,
    lines    => [{qty => 2, name => "Admission\nAdult", ext_cents => 3000},
                 {qty => 1, name => 'Add-on One',       ext_cents =>  300}],
    payments => [{method => 'cash', amount_cents => 4000},
                 {method => 'cash', amount_cents => -700}],
);
#>>>
my $b = htx::receipt->build(%r);
like($b, qr/^\x1b\@/,        'starts with printer init');
like($b, qr/\x1dV\x42\x03$/, 'ends with partial cut');
unlike($b, qr/\x1bp/, 'no drawer kick unless asked');
like(htx::receipt->build(%r, kick => 1), qr/\x1bp\x00\x19\xfa$/, 'drawer kick after cut');

my $t    = htx::receipt->text($b);
my @l    = split /\n/, $t;
my ($ad) = grep {/Admission Adult/} @l;
is(length $ad, 42, 'line padded to width');
like($ad, qr/^  2 Admission Adult +\$30\.00$/, 'qty, name, amount');
like($t,  qr/^TOTAL +\$33\.00$/m,              'total');
like($t,  qr/^  Cash +\$40\.00$/m,             'tendered');
like($t,  qr/^  Change +\$7\.00$/m,            'change');
like($t,  qr/A-20261010-0042$/m,               'sale id on the date line');
like($t,  qr/^Thanks!\nSee you soon$/m,        'footer newlines');
my $long = htx::receipt->text(
    htx::receipt->build(%r, lines => [{qty => 1, name => 'x' x 80, ext_cents => 100}]));
ok(!grep({length > 42} split /\n/, $long), 'long names truncated to width');
done_testing;
