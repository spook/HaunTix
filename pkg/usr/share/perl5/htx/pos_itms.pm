#=============================================================================
#
# Hauntix Point of Sale GUI - Items button array
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use htx::frame;

package htx::pos_itms;
require Exporter;
our @ISA    = qw(Exporter htx::frame);
our @EXPORT = qw();
use htx::pop_show;
use htx::pos_style;

my $FW   = 410;
my $FH   = 530;
my $COLS = 3;
my $ROWS = 9;

my @SHOWS;  # List of show objects
my @KEYS = ('a'..'z', 'Z'); # for key bindings, Alt-i-letter

my $TESTMODE = ($ENV{HTX_TEST}||q{}) =~ m/i/;
my $TESTFILE = 'htx-pos-itms.t.out';

#
# Make a new items button panel
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
        -background  => $COLOR_NOP,
        -width       => $FW,
        -height      => $FH,
    );
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    bless($this, $class);
    return $this;
}

#
# Populate this frame
#
sub fill {
    my $this = shift;
    my $htx  = $this->{htx};

    # Figure out the item positions (hash of position# => name)
    my %itmpos = ();
    foreach my $itmnam (keys %{$htx->{items}}) {
        my $itm = $htx->{items}->{$itmnam};
        next if !defined $itm->{itmScreenPosition};
        $itmpos{$itm->{itmScreenPosition}} = $itm->{itmName};
    }

    # Test output
    open (F, '>', $TESTFILE) if $TESTMODE;
    print F "[Items]\n" if $TESTMODE;

    # Display the buttons
    my $colwid = int(100 / $COLS);
    my $rowwid = int(100 / $ROWS);
    for my $i (0 .. ($ROWS * $COLS - 1)) {
        my $btntext     = q{};
        my $state       = 'disabled';
        my $background  = $COLOR_BTN_NOP;
        my $borderwidth = 1;
        my @btncmd      = ();
        my @binding     = ();
        my $btntype     = q{};
        if (exists $itmpos{$i}) {
            my $itmnam = $itmpos{$i};
            $btntext     = $itmnam;
            $btntype     = $htx->{items}->{$itmnam}->{itmType};
            $btntype     = 'tix' if $btntype eq 'prd' && $htx->{items}->{$itmnam}->{itmIsTicket};
            $state       = 'normal';
            $borderwidth = 3;
            @btncmd      = (-command => sub {$this->process_item($itmnam);});
            $background
                = $btntype eq 'tix'                 ? $COLOR_BTN_TIX
                : $btntype eq 'prd' ? $COLOR_BTN_MCH
                : $btntype eq 'upg' ? $COLOR_BTN_UPG
                : $btntype eq 'dsc'            ? $COLOR_BTN_DSC
                : $COLOR_BTN_NOP;
            @binding = ("<Alt-Key-i><Key-$KEYS[$i]>", $btncmd[1]);
        }
        my $wantrow = int($i / $COLS);
        my $wantcol = $i % $COLS;
        my ($l, $r) = ($wantcol * $colwid, ($wantcol + 1) * $colwid - 1);
        my ($t, $b) = ($wantrow * $rowwid, ($wantrow + 1) * $rowwid - 1);
        $this->{"btn$i.wst"}
            = $state;         # Normal state (to restore when we undim)
        $this->{"btn$i.wbg"}
            = $background;    # Normal bg color (to restore when we undim)
        $this->{"btn$i"} = $this->Button(
            -text        => $btntext,
            -font        => $FONT_MD,
            -state       => $state,
            -background  => $background,
            -borderwidth => $borderwidth,
            -wraplength  => 110,
            @btncmd
            )->form(
            -left   => ["%" . $l, 2],
            -right  => ["%" . $r, 2],
            -top    => ["%" . $t, 9],
            -bottom => ["%" . $b, 9]
            );
        $htx->{mw}->bind(@binding) if @binding;

        if ($TESTMODE) {
            print F "ButtonText: $btntext\n";
            print F "ButtonType: $btntype\n";
            print F "ButtonState: $state\n";
            print F "ButtonHotKey: " . ($binding[0] || q{}) . "\n";
            print F "Button-$KEYS[$i]: $btntext\n";
            print F "Name $btntext: $state\n";
            print F "Code $btntext: $KEYS[$i]\n";
        }
    }
    close F if $TESTMODE;

    return $this;
}

#
# Dim and disable all buttons
#
sub dim {
    my $this = shift;
    for my $i (0 .. ($ROWS * $COLS - 1)) {
        $this->{"btn$i"}->configure(
            -state      => 'disabled',
            -background => $COLOR_NOP
        ) if $this->{"btn$i"};
    }
    return $this;
}

#
# Put all buttons back to normal (undo a dim())
#
sub lit {
    my $this = shift;
    for my $i (0 .. ($ROWS * $COLS - 1)) {
        $this->{"btn$i"}->configure(
            -state      => $this->{"btn$i.wst"},
            -background => $this->{"btn$i.wbg"}
        ) if $this->{"btn$i"};
    }
    return $this;
}

sub reload {
    my $this = shift;

    # Nuke existing buttons
    for my $i (0 .. ($ROWS * $COLS - 1)) {
        $this->{"btn$i"}->destroy()
            if $this->{"btn$i"} && Tk::Exists($this->{"btn$i"});
        delete $this->{"btn$i"};
        delete $this->{"btn$i.wst"};
        delete $this->{"btn$i.wbg"};
    }

    # Re-fill the panel
    return $this->fill();
}

#
# Builds up the transaction and sales records,
#  as items (products, discounts, upgrades) are rung-up.
#
sub process_item {
    my ($this, $itmName) = @_;
    my $htx  = $this->{htx};
    my $mw   = $htx->{mw};
    my $trn  = $htx->{trn};
    my $nums = $htx->{nums};
    my $pays = $htx->{pays};
    my $bill = $htx->{bill};
    my $func = $htx->{func};

    # Get quantity multiplier
    my $qty = $nums->get_amt() || 1;
    if ($qty !~ m/^\d+$/) {
        $nums->set_msg("Bad quantity: $qty");   # Probably has a decimal in it
        $mw->bell();
        return 0;
    }
    $qty = int($qty);   # Sometimes we get a leading zero; this cleans it

    # Get the item object reference
    if (!exists $htx->{items}->{$itmName}) {
        $nums->set_msg("No item <$itmName>");
        $mw->bell;
        return 0;
    }
    my $item = $htx->{items}->{$itmName};

    # Timed ticketing?
    if ($item->{itmIsTimed}) {
        my $popup = htx::pop_show->new($mw, $htx)
                                 ->fill(-shoClass => $item->{itmClass},
                                        -qty      => $qty);
        my $btn = $popup->show;
        $item->{show} = $popup->selected_show;
        return 0 if !$item->{show} && $btn eq "Cancel";

        # If the show has a specific cost, use that cost
        $item->{itmCost} = $item->{show}->{shoCost} || $item->{itmCost}
            if $item->{show};
    }
    elsif ($item->{itmIsTicket}) {
        # Non-timed ticket
        # Find the show matching the item's show name and class
        if (!@SHOWS) {
            @SHOWS = htx::show::all_shows($htx);
            if ($htx::shows::ERR) {
### TODO: Need better way to show this kind of error
                $nums->set_msg("Error loading shows: $htx::shows::ERR");
                $item->{show} = undef;
                $mw->bell;
                return 0;
            }
            if (!@SHOWS) {
### TODO: Need better way to show this kind of error
                $nums->set_msg("No shows defined!");
                $item->{show} = undef;
                $mw->bell;
                return 0;
            }
        }
        foreach my $show (@SHOWS) {
            if ((lc($show->{shoName}) eq lc($item->{itmName}))
             && (lc($show->{shoClass}) eq lc($item->{itmClass}))) {
                # This is the show
                $item->{show} = $show;
                last;
            }
        }
        if (!$item->{show}) {
### TODO: Need better way to show this kind of error
            $nums->set_msg("Could not find non-timed show for item class=$item->{itmClass} and name=$item->{itmName}");
            $item->{show} = undef;
            $mw->bell;
            return 0;
        }
    }

    # Add this item to the transaction
    if (my $err = $trn->add_item($item, $qty)) {
### TODO: pop a dialog box for this error
        $func->dim_by_phase;
        $nums->set_msg($err);
        $mw->bell;
        return 0;
    }
    # Update related display elements
    $func->dim_by_phase;
    $nums->set_tot($trn->total() / 100.0);
    $bill->selected(0); # clear selection if any
    $bill->update();
    $pays->lit();

    return 1;
}

1;
