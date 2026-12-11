use strict;
use warnings;
use Test::More;
use lib 'lib';
use htx::schema;
use htx::id;

my @m = htx::schema->migrations('share/sql/v2');
ok(@m >= 1, 'migrations found');
is($m[0][0], 1, 'first is 001');

my @s = htx::schema->statements("-- c\ncreate table a (x int);\n\ninsert into a values (1);\n");
is(scalar @s, 2,                        'two statements');
is($s[0],     'create table a (x int)', 'comment and semicolon stripped');

open my $fh, '<', $m[0][1] or die $!;
my @core = htx::schema->statements(do {local $/; <$fh>});
is(scalar(grep {/^create table/} @core), scalar(@core), 'core is all create table');

is(htx::id->format('A', '2026-10-10', 42), 'A-20261010-0042', 'id format');
ok(!eval {htx::id->next_id(undef, 'a', 'sale'); 1}, 'lowercase station rejected');

SKIP: {
    skip 'set HTX_TEST_DSN (and HTX_TEST_USER/PASS) for database tests', 6
        if !$ENV{HTX_TEST_DSN};
    require DBI;
    #<<<
    my $dbh = DBI->connect($ENV{HTX_TEST_DSN}, $ENV{HTX_TEST_USER}, $ENV{HTX_TEST_PASS},
                           {RaiseError => 1, PrintError => 0});
    #>>>
    my @t = map {$_->[0]} @{$dbh->selectall_arrayref('show tables')};
    $dbh->do("drop table if exists `$_`") for @t;
    my @v = htx::schema->migrate($dbh, 'share/sql/v2');
    is($v[0], 1, 'applied 001');
    is_deeply([htx::schema->migrate($dbh, 'share/sql/v2')], [], 'second run is a no-op');
    my $t  = 1_791_590_400;    # Oct 10th, 2026 (local noon-ish)
    my $a1 = htx::id->next_id($dbh, 'A', 'sale', $t);
    my $a2 = htx::id->next_id($dbh, 'A', 'sale', $t);
    my $b1 = htx::id->next_id($dbh, 'B', 'sale', $t);
    like($a1, qr/^A-\d{8}-0001$/, 'first id');
    like($a2, qr/^A-\d{8}-0002$/, 'sequence advances');
    like($b1, qr/^B-\d{8}-0001$/, 'stations independent');
    ok($dbh->selectrow_array('select count(*) from schema_version'), 'version recorded');
}

done_testing;
