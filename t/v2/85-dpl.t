use strict;
use warnings;
use Test::More;
use lib 'lib';
use htx::dpl;

is(htx::dpl->rec('1911A12', 485, 5, 'Hi'), "1911A1204850005Hi\r", 'record layout');
#<<<
my $t = htx::dpl->ticket(admit => 'ADA', when_short => 'Sat 10-Oct-2026', barcode => 'A12345678',
                         name  => 'Demo Venue', price => '$15.00', footer => 'A-20261010-0042');
#>>>
like($t, qr/^\x02V5\x02n\x02L\rD11\r/, 'starts: cutter, inches, label, scaling');
like($t, qr/Q0001\rE\r$/,              'ends: one copy, print');
is(scalar(() = $t =~ /A12345678/g), 5, 'barcode: thin, main, main text, stub, stub text');
like($t, qr/\r131100005140040Admit One ADA\r/,     'admit line');
like($t, qr/\r1911A1204850005 +Sat 10-Oct-2026\r/, 'when line centered');
like($t, qr/\r2911A1202700051\$15\.00\r/,          'face value');
unlike($t, qr/\n/, 'no stray newlines: every record ends in CR');
done_testing;
