package htx::receipt;
use strict;
use warnings;
use POSIX qw(strftime);

#<<<
my $ESC   = "\x1b";
my $GS    = "\x1d";
my $INIT  = "$ESC\@";
my $LEFT  = "${ESC}a\x00";
my $CTR   = "${ESC}a\x01";
my $BOLD  = "${ESC}E\x01";
my $PLAIN = "${ESC}E\x00";
my $BIG   = "${GS}!\x11";
my $NORM  = "${GS}!\x00";
my $CUT   = "${GS}V\x42\x03";
my $KICK  = "${ESC}p\x00\x19\xfa";
#>>>

# Format integer cents as dollars
sub money {
    my ($c) = @_;
    return sprintf '%s$%d.%02d', ($c < 0 ? '-' : q{}), int(abs($c) / 100), abs($c) % 100;
}

# One line with text on the left and an amount flush right
sub _lr {
    my ($w, $l, $r) = @_;
    my $room = $w - length($r) - 1;
    $l = substr($l, 0, $room) if length($l) > $room;
    return $l . (q{ } x ($w - length($l) - length($r))) . $r . "\n";
}

# Build the ESC/POS byte string for a receipt
# Args: venue (name, addr1, addr2, phone, website, receipt_foot), sale_id, lines, payments,
#       total, width (columns, default 42), time (epoch), kick (open the drawer), clerk
sub build {
    my ($class, %a) = @_;
    my $w = $a{width} || 42;
    my $v = $a{venue} || {};
    my $o = $INIT . $CTR . $BOLD . $BIG . ($v->{name} // q{}) . "\n" . $NORM . $PLAIN;
    for my $k (qw(addr1 addr2 phone website)) {
        $o .= "$v->{$k}\n" if $v->{$k};
    }
    $o .= $LEFT . "\n";
    #<<<
    $o .= _lr($w, strftime('%b %e, %Y %l:%M %p', localtime($a{time} // time)) =~ s/  +/ /gr,
              $a{sale_id} // q{});
    #>>>
    $o .= "Clerk: $a{clerk}\n" if $a{clerk};
    $o .= ('-' x $w) . "\n";
    for my $l (@{$a{lines} || []}) {
        my $name = ($l->{name} // $l->{product_id}) =~ s/\n/ /gr;
        $o .= _lr($w, sprintf('%3d %s', $l->{qty}, $name), money($l->{ext_cents}));
    }
    $o .= ('-' x $w) . "\n";
    $o .= $BOLD . _lr($w, 'TOTAL', money($a{total})) . $PLAIN;
    for my $p (@{$a{payments} || []}) {
        #<<<
        my $label = $p->{amount_cents} < 0 && $p->{method} eq 'cash'
                  ? 'Change'
                 : ucfirst $p->{method}
                  ;
        #>>>
        $o .= _lr($w, "  $label", money(abs $p->{amount_cents}));
    }
    if ($v->{receipt_foot}) {
        $o .= "\n" . $CTR . $v->{receipt_foot} =~ s/\\n/\n/gr . "\n" . $LEFT;
    }
    $o .= "\n\n\n" . $CUT;
    $o .= $KICK if $a{kick};
    return $o;
}

# Strip ESC/POS control sequences, leaving the printable text (tests, previews)
sub text {
    my ($class, $bytes) = @_;
    #<<<
    $bytes =~ s/ \x1b (?: [\@] | [aE] . | p ... )   # ESC commands
               | \x1d (?: ! . | V .. )              # GS commands
               //gxs;
    #>>>
    return $bytes;
}

1;

__END__

=head1 NAME

htx::receipt - ESC/POS receipt bytes for Epson-class thermal printers

=head1 DESCRIPTION

Builds the whole receipt as one byte string, ready to write to the
printer's device file or socket: header, dated sale ID, lines, total,
tenders and change, footer, a partial cut, and (optionally) the cash-drawer
pulse on the printer's drawer port. Width defaults to 42 columns (Font A
on 80 mm paper is 48; set it per printer).

=cut
