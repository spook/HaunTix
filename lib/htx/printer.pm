package htx::printer;
use strict;
use warnings;
use Carp qw(croak);
use IO::Socket::INET;

# Create a printer handle
# Args: target: lpr:QUEUE (a raw CUPS/LPR queue, as v1 used), a device path
#       (/dev/usb/lp0), host:port (raw TCP, usually 9100), or a plain file (testing);
#       timeout seconds for TCP; lpr (command, default lpr)
sub new {
    my ($class, %a) = @_;
    croak "printer target required"
        if !$a{target};
    return bless {target => $a{target}, timeout => $a{timeout} || 3, lpr => $a{lpr} || 'lpr'},
        $class;
}

# Send bytes to the printer; returns 1 or dies with the reason
sub send {
    my ($self, $bytes) = @_;
    my $t = $self->{target};
    my $fh;
    if ($t =~ /^lpr:([\w.@-]+)$/) {
        open $fh, '|-', $self->{lpr}, '-P', $1, '-o', 'raw'
            or croak "printer $t: $!";
    }
    elsif ($t =~ /^([\w.-]+):(\d+)$/ && !-e $t) {
        #<<<
        $fh = IO::Socket::INET->new(PeerHost => $1, PeerPort => $2, Proto => 'tcp',
                                    Timeout  => $self->{timeout})
            or croak "printer $t: $@";
        #>>>
    }
    else {
        open $fh, '>>:raw', $t or croak "printer $t: $!";
    }
    binmode $fh;
    print {$fh} $bytes or croak "printer $t: write: $!";
    close $fh          or croak "printer $t: close: $!";
    return 1;
}

1;

__END__

=head1 NAME

htx::printer - deliver bytes to a receipt or ticket printer

=head1 DESCRIPTION

A raw CUPS queue (C<lpr:receipt-1>) is the usual choice, as in v1: CUPS
passes the bytes straight through with no driver, so it is fast, and the
queue absorbs a printer that is briefly busy or offline. Create one with
C<lpadmin -p receipt-1 -E -v parallel:/dev/lp0 -m raw> (or a C<usb://>
URI). The device can also be written directly. USB printers appear as C</dev/usb/lpN> (the station user needs the C<lp>
group); network printers take raw bytes on TCP port 9100. A plain file path
works too, for tests and previews.

=cut
