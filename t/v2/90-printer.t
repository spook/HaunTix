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
done_testing;
