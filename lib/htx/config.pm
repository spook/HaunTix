package htx::config;
use strict;
use warnings;
use Carp qw(croak);
use Config::Std;

our @SEARCH = ('/etc/htx/hauntix.conf', "$ENV{HOME}/.config/htx/hauntix.conf");

# Load layered configuration; later files override earlier ones, key by key
# Args: list of files (default: $HTX_CONFIG, else @SEARCH); missing files are skipped
sub load {
    my $class = shift;
    my @files = @_ ? @_ : $ENV{HTX_CONFIG} ? split(/:/, $ENV{HTX_CONFIG}) : @SEARCH;
    my %cfg;
    my @used;
    for my $f (@files) {
        next if !-r $f;
        read_config $f => my %one;
        for my $sec (keys %one) {
            $cfg{$sec}{$_} = $one{$sec}{$_} for keys %{$one{$sec}};
        }
        push @used, $f;
    }
    return bless {cfg => \%cfg, files => \@used}, $class;
}

# Fetch a value as section.key, with an optional default
sub get {
    my ($self, $path, $default) = @_;
    my ($sec, $key) = $path =~ /^([^.]*)\.(.+)$/
        or croak "config path '$path' is not section.key";
    my $v = $self->{cfg}{$sec}{$key};
    return defined $v ? $v : $default;
}

# Fetch a value that must be present
sub need {
    my ($self, $path) = @_;
    my $v = $self->get($path);
    croak "missing config value $path (files: @{$self->{files}})"
        if !defined $v || $v eq q{};
    return $v;
}

# Whole section as a hashref (empty if absent)
sub section {
    my ($self, $sec) = @_;
    return {%{$self->{cfg}{$sec} || {}}};
}

# Files that were actually read
sub files {@{$_[0]{files}}}

1;

__END__

=head1 NAME

htx::config - layered configuration for HaunTix stations

=head1 SYNOPSIS

    my $cfg = htx::config->load;
    my $id  = $cfg->need('station.id');
    my $px  = $cfg->get('http.proxy', q{});

=head1 DESCRIPTION

Reads one or more Config::Std (INI-like) files, the same format v1 used.
The package-wide file goes first and local overrides after, so a station
can override single keys without copying the whole file. C<$HTX_CONFIG>
(colon-separated) replaces the default search list.

=cut
