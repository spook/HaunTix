use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use lib 'lib';
use htx::log;

my $d = tempdir(CLEANUP => 1);
htx::log->setup(file => "$d/x.log", tag => 'pos-A');
like(
    htx::log->info('sale %s', 'A-1'),
    qr/^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3} pos-A INFO sale A-1\n$/,
    'line format'
);
is(htx::log->debug('hidden'), undef, 'below level suppressed');
htx::log->setup(level => 'debug');
ok(htx::log->debug('shown'),                    'level lowered');
ok(!eval {htx::log->setup(level => 'loud'); 1}, 'bad level rejected');
open my $fh, '<', "$d/x.log" or die $!;
my @l = <$fh>;
is(scalar @l, 2, 'two lines written to file');
done_testing;
