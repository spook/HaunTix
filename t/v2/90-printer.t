use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use IO::Socket::INET;
use lib 'lib';
use htx::printer;

my $d = tempdir(CLEANUP => 1);
my $p = htx::printer->new(target => "$d/lp0");
ok($p->send("ab\x1b\@"), 'file target');
ok($p->send("cd"),       'appends');
open my $fh, '<:raw', "$d/lp0" or die $!;
is(do {local $/; <$fh>}, "ab\x1b\@cd", 'bytes intact');

my $srv  = IO::Socket::INET->new(Listen => 1, LocalAddr => '127.0.0.1', LocalPort => 0) or die $!;
my $port = $srv->sockport;
if (my $pid = fork) {
    ok(htx::printer->new(target => "127.0.0.1:$port")->send("\x1b\@hi"), 'tcp target');
    waitpid $pid, 0;
    is($? >> 8, 0, 'server got the bytes');
}
else {
    my $c = $srv->accept;
    local $/;
    exit(<$c> eq "\x1b\@hi" ? 0 : 1);
}
ok(!eval {htx::printer->new(target => '127.0.0.1:1')->send('x'); 1}, 'refused port dies');

# Raw queue: a stand-in lpr records its arguments and the bytes
open my $sh, '>', "$d/lpr" or die $!;
print $sh "#!/bin/sh\necho \"\$@\" > $d/args\ncat > $d/job\n";
close $sh;
chmod 0755, "$d/lpr";
ok(htx::printer->new(target => 'lpr:receipt-1', lpr => "$d/lpr")->send("\x1b\x40x"), 'lpr queue');
open $fh, '<', "$d/args" or die $!;
is(scalar <$fh>, "-P receipt-1 -o raw\n", 'raw queue arguments');
open $fh, '<:raw', "$d/job" or die $!;
is(do {local $/; <$fh>}, "\x1b\x40x", 'job bytes intact');
done_testing;
