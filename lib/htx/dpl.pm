package htx::dpl;
use strict;
use warnings;

my $STX = "\x02";

# Center text in a field of the given width (v1 used 25 for the "when" line)
sub _ctr {
    my ($w, $s) = @_;
    return (q{ } x int(($w - length $s) / 2)) . $s;
}

# One DPL label record: format code (rotation, font, multipliers, size), row, column, data
sub rec {
    my ($class, $fmt, $row, $col, $data) = @_;
    return sprintf "%s%04d%04d%s\r", $fmt, $row, $col, $data // q{};
}

# Start a label: cutter on, inch units, begin label, 1x1 dot scaling
sub begin {"${STX}V5${STX}n${STX}L\rD11\r"}

# End a label: one copy, then print (and cut)
sub end {"Q0001\rE\r"}

# Build one admission ticket in the v1 layout (Datamax S-Class, 2" x 5.5" stock)
# Args: admit (short class label), when_short, when_long, name, intro, desc, policy,
#       price (preformatted), barcode, website, addr, small (fine print), footer
#       (e.g. sale id), refund (e.g. Non-Refundable)
sub ticket {
    my ($class, %t) = @_;
    my $w1 = _ctr(25, $t{when_short} // q{});
    my $bc = $t{barcode};
    my $r  = sub {$class->rec(@_)};
    my $o  = $class->begin;
    #<<<
    # Body
    $o .= $r->('1X11000', 510,   1, 'L195021');                     # black bar
    $o .= $r->('1311000', 514,  40, "Admit One $t{admit}");
    $o .= $r->('1911A12', 485,   5, $w1);
    $o .= $r->('1X11000', 460,   1, 'L195021');                     # black bar
    $o .= $r->('1311000', 463,  47, $t{refund} // q{});
    $o .= $r->('1111000', 452,  37, $t{footer} // q{});
    $o .= $r->('2911A08', 440, 177, $t{intro} // q{});
    $o .= $r->('2911A24', 440, 140, $t{name} // q{});
    $o .= $r->('2911A10', 440, 127, $t{desc} // q{});
    $o .= $r->('2911A18', 440,  98, $t{when_long} // q{});
    $o .= $r->('2911A08', 440,  83, $t{policy} // q{});
    $o .= $r->('2e02030', 440,  51, $bc);                           # thin barcode
    $o .= $r->('2911A08', 275,  69, 'Face Value');
    $o .= $r->('2911A12', 270,  51, $t{price} // q{});
    $o .= $r->('2911A12', 440,  30, $t{website} // q{});
    $o .= $r->('2911A10', 440,  13, $t{addr} // q{});
    $o .= $r->('2911A08', 440,   1, $t{small} // q{});
    $o .= $r->('1e00047', 122,  30, $bc);                           # main barcode
    $o .= $r->('1311000', 105,  55, $bc);                           # main HRI
    # Stub
    $o .= $r->('1X11000',  74,   1, 'L190024');                     # black bar
    $o .= $r->('1911A12',  75,   5, $w1);
    $o .= $r->('1e00030',  40,  25, $bc);                           # stub barcode
    $o .= $r->('1211000',  28,  70, $bc);                           # stub HRI
    $o .= $r->('1X11000',   3,   1, 'L195021');                     # black bar
    $o .= $r->('1311000',   7,  40, "Admit One $t{admit}");
    #>>>
    return $o . $class->end;
}

1;

__END__

=head1 NAME

htx::dpl - Datamax DPL ticket bytes (S-Class and similar)

=head1 DESCRIPTION

Ported from v1's C<drv_dpl.pm> and the field layout in v1's
C<htx::ticket::print_ticket_format_dpl>, which ran on Datamax S-Class
printers on 2" ticket stock for years. The haunt-specific hacks (season
classes, "Parade of Haunts") are gone: every field is a parameter.
Send the result through a raw queue with L<htx::printer>.

Record format: C<R F W H sss rrrr cccc data>: rotation, font, width and
height multipliers, size (point size for scalable font 9, barcode height
for barcodes), row and column in hundredths of an inch.

=cut
