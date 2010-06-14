#=============================================================================
#
# Hauntix Point of Sale GUI - Payments Panel
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;
use Tk;
use Tk::Dialog;
use htx::frame;

package htx::pos_pays;
require Exporter;
our @ISA    = qw(Exporter htx::frame);
our @EXPORT = qw();
use htx;
use htx::cc;
use htx::pop_cc;
use htx::pop_check;
use htx::pos_style;
use htx::transaction;

my $FW = 365;
my $FH = 160;

#
# Make a new payments  panel
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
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

    $this->Label(
        -text => "Enter amount tended and press payment type.\n"
            . "For exact amount, just press payment type.",
##-wraplength => 190,
        -font => $FONT_SM
    )->grid(-row => 0, -column => 0, -columnspan => 3, -sticky => 'nsew');
    $this->{"btn_cash"} = $this->Button(
        -text    => 'Cash',
        -font    => $FONT_BG,
        -command => sub {$this->process_cash();}
    )->grid(-row => 1, -column => 0, -sticky => 'nsew');
    $this->{"btn_check"} = $this->Button(
        -text    => 'Check',
        -font    => $FONT_BG,
        -command => sub {$this->process_check();}
    )->grid(-row => 1, -column => 1, -sticky => 'nsew');
    $this->{"btn_cash"} = $this->Button(
        -text    => 'CC',
        -font    => $FONT_BG,
        -command => sub {$this->process_cc();}
    )->grid(-row => 1, -column => 2, -sticky => 'nsew');
    $this->Button(
        -text    => '$20',
        -font    => $FONT_BG,
        -command => sub {$this->process_cash(2000);}
    )->grid(-row => 2, -column => 0, -sticky => 'nsew');
    $this->Button(
        -text    => '$50',
        -font    => $FONT_BG,
        -command => sub {$this->process_cash(5000);}
    )->grid(-row => 2, -column => 1, -sticky => 'nsew');
    $this->Button(
        -text    => '$100',
        -font    => $FONT_BG,
        -command => sub {$this->process_cash(10000);}
    )->grid(-row => 2, -column => 2, -sticky => 'nsew');

    return $this;
}

#
# Accept cash - sale is completed when balance goes to zero (or change must be given)
#
sub process_cash {
    my ($this, $amt) = @_;    # Amount is an int, unit:cents
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};
    my $bill = $htx->{bill};
    my $nums = $htx->{nums};

    # Get & verify amount - order: amt given, amt in numbar, total, -change
    $amt ||= int($nums->get_amt() * 100)
        || int($nums->get_tot() * 100
            || ($nums->get_chg() < 0 ? $nums->get_chg() * -100 : 0));
    return $nums->set_msg("Bad Amount: $amt", 3000)
        if $amt !~ m/^\d+$/;

    # Update with cash given
    $trn->cash($amt);
    $bill->update();
    $nums->set_chg($trn->change() / 100.0);
}

#
# Process Credit Cards
#
sub process_cc {
    my ($this, $amt) = @_;    # Amount is an int, unit:cents
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};
    my $bill = $htx->{bill};
    my $nums = $htx->{nums};
    my $mw   = $htx->{mw};

    # Amount to show - order: amt given, amt in numbar, total, -change
    $amt 
        ||= int($nums->get_amt() * 100)
        || ($nums->get_chg() < 0 ? $nums->get_chg() * -100 : 0)
        || int($nums->get_tot() * 100);
    return $nums->set_msg("Bad Amount: $amt", 5000)
        if $amt !~ m/^\d+$/;

    # Max amount allowed
    my $maxamt = $trn->owed > 0 ? $trn->owed : 0;

    # Create and show popup
    my $popup = htx::pop_cc->new($mw, $htx)->fill();
    $popup->set_max($maxamt);
    my $pressed = $popup->show($amt, q{});
    if ($pressed eq "Full Amount") {
        $trn->cc($maxamt);
        $trn->ccinfo($popup->get_info());
    }
    elsif ($pressed eq "OK") {

        # Process the CC info
        my $track
            = $popup->{AcctNum}  =~ m/(;\d{13,19}=\d{16}\?)/ ? $1
            : $popup->{CardCode} =~ m/(;\d{13,19}=\d{16}\?)/ ? $1
            : $popup->{ExpDate}  =~ m/(;\d{13,19}=\d{16}\?)/ ? $1
            :                                                  q{};
        my $ccproc = $mw->Toplevel;
        $ccproc->title("Processing Credit Card");
        $ccproc->geometry("300x200+300+200");
        $ccproc->deiconify;
        $ccproc->raise;
        my $ccstat = $ccproc->Label(
            -text => "Processing " . $popup->get_amt() . " charge...")->pack;
        $ccproc->Button(
            -text    => 'Cancel',
            -command => sub {$ccproc->withdraw}
        )->pack;

        # Process the card, see if it's good
        my $rsp
            = $track
            ? htx::cc::charge_swiped(
            $htx,
            Track  => $track,
            Amount => $popup->get_amt() / 100
            )
            : htx::cc::charge_keyed(
            $htx,
            AcctNum  => $popup->{AcctNum},
            ExpDate  => $popup->{ExpDate},
            CardCode => $popup->{CardCode},
            Amount   => $popup->get_amt() / 100
            );

        # If good, add to the transaction
        $ccstat->configure(
            -text => "Response: " . $rsp->{ResponseDescription});
        if ($rsp && $rsp->{ResponseCode} eq "000") {
            $trn->cc($popup->get_amt());
            $trn->ccinfo($popup->get_info());
            $ccproc->withdraw;
        }
        print "Response Code = $rsp->{ResponseCode}\n";           ### TEST
        print "Response Text = $rsp->{ResponseDescription}\n";    ### TEST
        print "TransactionID = $rsp->{TransactionID}\n";          ### TEST
        print "ApprovalCode  = $rsp->{ApprovalCode}\n";           ### TEST
        sleep 7;                                                  ### TEST
    }
    else {
        $nums->set_msg("CC Cancelled", 3000);
        return 0;
    }

    # Show the new bill and change amounts
    $bill->update();
    $nums->set_chg($trn->change() / 100.0);
}

#
# Accept a check - sale is completed when balance goes to zero (or change must be given)
#
sub process_check {
    my ($this, $amt) = @_;    # Amount is an int, unit:cents
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};
    my $bill = $htx->{bill};
    my $nums = $htx->{nums};
    my $mw   = $htx->{mw};

    # Amount to show - order: amt given, amt in numbar, total, -change
    $amt 
        ||= int($nums->get_amt() * 100)
        || ($nums->get_chg() < 0 ? $nums->get_chg() * -100 : 0)
        || int($nums->get_tot() * 100);
    return $nums->set_msg("Bad Amount: $amt", 5000)
        if $amt !~ m/^\d+$/;

    # Max amount allowed
    my $maxamt = $trn->owed > 0 ? $trn->owed : 0;
    $amt = $maxamt if $amt > $maxamt;

    # Create and show popup
    my $popup = htx::pop_check->new($mw, $htx)->fill();
    $popup->set_max($maxamt);
    my $pressed = $popup->show($amt, q{});
    if ($pressed eq "Full Amount") {
        $trn->check($maxamt);
        $trn->checkinfo($popup->get_info());
    }
    elsif ($pressed eq "OK") {
        $trn->check($popup->get_amt());
        $trn->checkinfo($popup->get_info());
    }
    else {
        $nums->set_msg("Check Cancelled", 3000);
        return 0;
    }

    # Show the new bill and change amounts
    $bill->update();
    $nums->set_chg($trn->change() / 100.0);
}

1;
