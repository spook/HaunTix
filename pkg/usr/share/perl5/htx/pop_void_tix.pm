#=============================================================================
#
# Hauntix Point of Sale GUI - Void Ticket Popup
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;
use Tk;
use Tk::Dialog;
use Tk::NumKeypad;
use Tk::FullKeypad;
use Tk::FmtEntry;
use htx::frame;

package htx::pop_void_tix;
  require Exporter;
  our @ISA    = qw(Tk::DialogBox);
  use htx;
  use htx::pos_style;
  use htx::ticket;

  my $FW    = 400;
  my $FH    = 300;

#
# Make a new popup
#
sub new {
    my ($class, $parent, $htx) = @_;
    my $this = $parent->DialogBox(
        -title          => "Void Ticket",
        -default_button => "OK",
        -buttons        => ["Cancel", "OK"]
    );
    $this->Subwidget("B_Cancel")->configure(-font => $FONT_LG);
    $this->Subwidget("B_OK")->configure(-font => $FONT_LG);
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    $this->{tixno} = 0;
    $this->{reason} = q{};
    bless($this, $class);
    return $this;
}

sub fill {
    my $this = shift;
    my $l = $this->add('Frame')
        ->grid(-row => 0, -column => 0, -sticky => 'nsew');

    # Title
    $l->Label(-font => $FONT_LG, -text => "Void Ticket")
        ->grid(-row => 0, -column => 0, -sticky => 'n', -columnspan => 2);

    # Ticket number
    $l->Label(-font => $FONT_LG, -text => "Ticket Number:")
        ->grid(-row => 1, -column => 0, -sticky => 'nsew');
    my $e_tixno = $l->FmtEntry(
        -fcmd            => \&fmt_int,
        -font            => $FONT_LG,
        -highlightcolor  => 'yellow',
        -textvariable    => \$this->{tixno},
        );
    $e_tixno->grid(-row => 1, -column => 1, -sticky => 'nsew');
    $e_tixno->bind('<FocusIn>' => sub {$this->{nkp}->configure(-entry => $e_tixno)});
    $e_tixno->{_pop} = $this;
    $this->{e_tixno} = $e_tixno;

    # Reason
    $l->Label(-font => $FONT_LG, -text => "Reason:")
        ->grid(-row => 2, -column => 0, -sticky => 'nsew');
    my $e_comment = $l->FmtEntry(
        -fcmd           => \&fmt_comment,
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
        -textvariable   => \$this->{reason},
    );
    $e_comment->bind('<FocusIn>'  => sub {$this->{nkp}->configure(-entry => $e_comment);
                                          $this->{akp}->configure(-state => 'normal');});
    $e_comment->bind('<FocusOut>' => sub {$this->{akp}->configure(-state => 'disabled');});
    $e_comment->grid(-row => 2, -column => 1, -sticky => 'nsew');
    $e_comment->{_pop} = $this;

    # Result Text
    $this->{lbl_msg} = $l->Label(
        -font       => $FONT_LG,
        -foreground => $COLOR_FG,
        -text       => qq{Enter Ticket Number}
    )->grid(-row => 3, -column => 0, -columnspan => 2, -sticky => 'nsew');

    # Numeric keypad
    $this->{nkp} = $this->NumKeypad(-font => $FONT_XL, -entry => $e_tixno)
        ->grid(-row => 0, -column => 1, -sticky => 'nsew');

    # Alpha keypad
    $this->{akp} = $this->FullKeypad(-font => $FONT_MD,
                                     -entry => $e_comment,
                                     -state => 'disabled')
        ->grid(-row => 1, -column => 0, -columnspan => 2, -sticky => 'nsew');

    return $this;
}

sub fmt_int {
    my ($old, $i, $w) = @_;

    # Make the new string
    my $new = $old;
    $new =~ s/[^\d]//g;             # remove all but digits
    $new = int($new||0);
    $new = q{} if $new == 0;
    my $j = $i;
    $j = length($new) if $j > length($new);

    # Test fields - are we complete?
    $w->afterIdle(sub{$w->{_pop}->test_fields;});

    return ($new, $j);
}

sub fmt_comment {
    my ($old, $i, $w) = @_;

    # Test fields - are we complete?
    $w->afterIdle(sub{$w->{_pop}->test_fields;});

    # No other formatting
    return ($old, $i);
}

sub show {
    my $this = shift;
    $this->{e_tixno}->focus;
    return $this->Show();
}

sub test_fields {
    my $this = shift;

    # Is there a ticket number?
    my $tixno = cents($this->{tixno});
    if (!$tixno) {
        $this->{lbl_msg}->configure(-text => "Enter Ticket Number",
                                    -foreground => $COLOR_FG,);
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        return 0;
    }

    # Good to go
    $this->{lbl_msg}->configure(-text => qq{ });
    $this->Subwidget("B_OK")->configure(-state => 'normal');
    return 1;
}

1;
