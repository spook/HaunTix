package htx::secret;
use strict;
use warnings;
use Carp qw(croak);

our $GPG = '/usr/bin/gpg';
our $DIR = '/etc/htx/keys';

# The keys directory: [secrets] dir, default /etc/htx/keys
sub dir {
    my ($class, $cfg) = @_;
    return $cfg->get('secrets.dir', $DIR);
}

# A path from config: absolute as given, relative under the keys directory
sub _path {
    my ($class, $cfg, $p) = @_;
    return $p =~ m{^/} ? $p : $class->dir($cfg) . "/$p";
}

# Sealed file for section.KEY: section.KEY_gpg if set, else <dir>/SECTION-KEY.gpg
sub sealed_file {
    my ($class, $cfg, $sec, $key) = @_;
    return $class->_path($cfg, $cfg->get("$sec.${key}_gpg", "$sec-$key.gpg"));
}

# Passphrase file: section.KEY_passphrase, else [secrets] passphrase, else <dir>/passphrase
sub passphrase_file {
    my ($class, $cfg, $sec, $key) = @_;
    #<<<
    my $p = $cfg->get("$sec.${key}_passphrase")
         // $cfg->get('secrets.passphrase', 'passphrase')
          ;
    #>>>
    return $class->_path($cfg, $p);
}

# Read a gpg-symmetric file whose plaintext is a label line then the secret
# Args: sealed file, passphrase file, label the plaintext must carry
sub read_sealed {
    my ($class, $file, $pass, $want) = @_;
    croak "secret: no sealed file $file"
        if !-e $file;
    open my $fh, '-|', $GPG, qw(--batch --quiet --decrypt --passphrase-file), $pass, $file
        or croak "secret: cannot run gpg: $!";
    my $label = <$fh>;
    my $val   = <$fh>;
    close $fh;
    croak "secret: gpg could not open $file with $pass"
        if !defined $val;
    chomp $label;
    chomp $val;
    croak "secret: $file is sealed for '$label', not '$want'"
        if $label ne $want;
    return $val;
}

# Seal a secret to a file at mode 0600, over a pipe; the plaintext never touches disk
# Args: sealed file, passphrase file, label, secret
sub write_sealed {
    my ($class, $file, $pass, $label, $val) = @_;
    my $old = umask 077;
    #<<<
    open my $fh, '|-', $GPG, qw(--batch --quiet --yes --symmetric --cipher-algo AES256
                                --pinentry-mode loopback --passphrase-file), $pass, '-o', $file
        or croak "secret: cannot run gpg: $!";
    #>>>
    print {$fh} "$label\n$val\n";
    my $ok = close $fh;
    umask $old;
    croak "secret: gpg could not seal $file"
        if !$ok;
    chmod 0600, $file;
    croak "secret: $file does not read back"
        if $class->read_sealed($file, $pass, $label) ne $val;
    return $file;
}

# A plug-in secret: section.KEY if set in plain, else the sealed file
# Args: htx::config, section, key, label the sealed file must carry
sub get {
    my ($class, $cfg, $sec, $key, $want) = @_;
    my $val = $cfg->get("$sec.$key");
    return $val
        if defined $val && $val ne q{};
    #<<<
    return $class->read_sealed($class->sealed_file($cfg, $sec, $key),
                               $class->passphrase_file($cfg, $sec, $key), $want);
    #>>>
}

1;

__END__

=head1 NAME

htx::secret - plug-in secrets (API keys, access tokens), sealed at rest

=head1 SYNOPSIS

    my $key = htx::secret->get($cfg, 'tt', 'api_key', 'tt');

=head1 DESCRIPTION

Plug-ins get their secrets through C<get>, never straight from config.
A secret is found in this order:

=over

=item 1.

C<[SECTION] KEY> in plain text. For a developer's local, unshared
config file only.

=item 2.

A gpg-symmetric file, C<[SECTION] KEY_gpg>, by default
F<SECTION-KEY.gpg> in the keys directory. Its plaintext is two lines: a
label, then the secret. The label must be what the plug-in expects
(C<tt> for Ticket Tailor; C<sandbox> or C<production> for Square, matched
against C<[square] sandbox>), so a production token is refused on a
sandbox station.

=back

The passphrase that opens the sealed files is in a file:
C<[SECTION] KEY_passphrase>, else C<[secrets] passphrase>, else
F<passphrase> in the keys directory. Relative paths in any of these
settings are under the keys directory, C<[secrets] dir>, default
F</etc/htx/keys>.

Decryption and sealing run over pipes to gpg: a secret never touches
the disk in plain text, never appears in argv, and is never logged.

=head1 CONFIGURATION

    [secrets]
    dir:        /etc/htx/keys       # default
    passphrase: passphrase          # default; relative to dir

    [square]
    sandbox:    1
    # access_token_gpg: square-access_token.gpg   (the default)

    [tt]
    # api_key_gpg: tt-api_key.gpg                  (the default)

=head1 SETUP

See L<htx-seal> for the passphrase file and for sealing each key.

=cut
