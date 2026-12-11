use strict;
use warnings;
use Test::More;
use File::Temp ();
use lib 'lib';
use htx::config;
use htx::secret;

plan skip_all => 'no gpg'
    if !-x $htx::secret::GPG;

my $dir = File::Temp::tempdir(CLEANUP => 1);
chmod 0700, $dir;
local $ENV{GNUPGHOME} = $dir;
open my $pf, '>', "$dir/passphrase" or die $!;
print {$pf} "fixture-passphrase\n";
close $pf;

# A config with only [secrets] dir, plus any extra lines
sub cfg {
    my ($extra) = @_;
    my $f = "$dir/htx.conf";
    open my $fh, '>', $f or die $!;
    print {$fh} "[secrets]\ndir: $dir\n" . ($extra // q{});
    close $fh;
    return htx::config->load($f);
}

my $c = cfg();
is(htx::secret->sealed_file($c, 'tt', 'api_key'),     "$dir/tt-api_key.gpg", 'default sealed name');
is(htx::secret->passphrase_file($c, 'tt', 'api_key'), "$dir/passphrase",     'default passphrase');
is(htx::secret->dir(htx::config->load('/nonexistent')), '/etc/htx/keys',     'default keys dir');

htx::secret->write_sealed("$dir/tt-api_key.gpg", "$dir/passphrase", 'tt', 'fixture-key');
is((stat "$dir/tt-api_key.gpg")[2] & 07777,     0600,          'sealed file is 0600');
is(htx::secret->get($c, 'tt', 'api_key', 'tt'), 'fixture-key', 'found by default name');
ok(!eval {htx::secret->get($c, 'tt', 'api_key', 'square'); 1}, 'wrong label refused');
like($@, qr/sealed for 'tt'/, 'with a clear message');

$c = cfg("[tt]\napi_key: plain-key\n");
is(htx::secret->get($c, 'tt', 'api_key', 'tt'), 'plain-key', 'plain value wins');

rename "$dir/tt-api_key.gpg", "$dir/other.gpg";
$c = cfg("[tt]\napi_key_gpg: other.gpg\n");
is(htx::secret->get($c, 'tt', 'api_key', 'tt'), 'fixture-key', 'relative KEY_gpg under dir');
ok(!eval {htx::secret->get(cfg(), 'tt', 'api_key', 'tt'); 1}, 'missing sealed file');
like($@, qr/no sealed file/, 'says so');

done_testing;
