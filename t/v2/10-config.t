use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use lib 'lib';
use htx::config;

my $d = tempdir(CLEANUP => 1);

# Write a small config file
sub put {
    my ($name, $text) = @_;
    open my $fh, '>', "$d/$name" or die $!;
    print $fh $text;
    close $fh;
    return "$d/$name";
}

#<<<
my $base  = put('base.conf',  "[station]\nid: A\nname: Booth 1\n\n[http]\ntimeout: 10\n");
my $local = put('local.conf', "[station]\nname: Front booth\n\n[http]\nproxy: http://px:3128\n");
#>>>

my $c = htx::config->load($base, "$d/missing.conf", $local);
is($c->get('station.id'),   'A',              'base value kept');
is($c->get('station.name'), 'Front booth',    'local overrides base key by key');
is($c->get('http.proxy'),   'http://px:3128', 'new key from local');
is($c->get('http.nope', 7), 7,                'default when absent');
is_deeply([$c->files], [$base, $local], 'missing file skipped');
ok(!eval {$c->need('tt.api_key'); 1}, 'need() dies on missing value');
like($@, qr/missing config value tt\.api_key/, 'need() names the key');
is_deeply($c->section("http"), {timeout => 10, proxy => 'http://px:3128'}, 'section merged');

{
    local $ENV{HTX_CONFIG} = $local;
    is(htx::config->load->get('station.id'), undef, 'HTX_CONFIG replaces search list');
}

done_testing;
