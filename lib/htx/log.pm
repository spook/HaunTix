package htx::log;
use strict;
use warnings;
use POSIX       qw(strftime);
use Time::HiRes qw(time);

my %LEVEL = (debug => 10, info => 20, warn => 30, error => 40);
my $min   = $LEVEL{info};
my $fh    = \*STDERR;
my $tag   = 'htx';

# Configure logging
# Args: level (debug/info/warn/error), file (append; default STDERR, which systemd
#       sends to the journal), tag (e.g. 'pos-A')
sub setup {
    my ($class, %a) = @_;
    $min = $LEVEL{$a{level}} // die "unknown log level $a{level}\n"
        if defined $a{level};
    $tag = $a{tag} if defined $a{tag};
    if (defined $a{file}) {
        open my $f, '>>', $a{file} or die "log file $a{file}: $!\n";
        $f->autoflush(1);
        $fh = $f;
    }
    return;
}

# Write one line if the level passes; returns the line written (or undef)
# Args: level, message (sprintf format), format arguments
sub say {
    my ($class, $lvl, $fmt, @args) = @_;
    return undef
        if ($LEVEL{$lvl} // 0) < $min;
    my $t    = time;
    my $ms   = sprintf '%03d', ($t - int $t) * 1000;
    my $msg  = @args ? sprintf($fmt, @args) : $fmt;
    my $line = strftime('%Y-%m-%dT%H:%M:%S', localtime $t) . ".$ms $tag \U$lvl\E $msg\n";
    print {$fh} $line;
    return $line;
}

# Level shortcuts
sub debug {shift->say('debug', @_)}
sub info  {shift->say('info',  @_)}
sub warn  {shift->say('warn',  @_)}
sub error {shift->say('error', @_)}

1;

__END__

=head1 NAME

htx::log - one-line, millisecond-stamped logging

=head1 SYNOPSIS

    htx::log->setup(level => 'debug', tag => 'pos-A');
    htx::log->info('sale %s paid %d', $id, $cents);

=head1 DESCRIPTION

ISO 8601 timestamps with milliseconds, so transaction timing can be read
straight from the log. Under systemd, the default STDERR lands in the
journal.

=cut
