#=============================================================================
#
# Hauntix Point of Sale GUI - Function buttons
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use htx::frame;

package htx::pos_func;
  our @ISA    = qw(Exporter htx::frame);
  use htx;
  use htx::pop_xcel;
  use htx::pos_style;
  use htx::transaction;

  my $FW   = 660;
  my $FH   = 160;

#
# Make a new functions button panel
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
        -background  => $COLOR_DIM,
        -width       => $FW,
        -height      => $FH,
    );
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    $this->{auto_new_sale_timer} = undef;
    bless($this, $class);
    return $this;
}

#
# Populate this frame
#
sub fill {
    my $this = shift;
    my $htx  = $this->{htx};

# Refund mode ?
# Open cash drawer
# Reload Station
# Lock Station
# Cash Drop
# Cash Payout
# Cashier History (put under reports?)
# Cashier Closeout

    $this->{"btn_price_ovr"} = 
    $this->Button(-text    => "Price\nOverride",
                  -font => $FONT_MD,
                  -command => sub {$this->do_price_ovr},
                 )->grid(-row => 0, -column => 0, -sticky => 'nsew');
    $this->{"btn_lookup_trn"} = 
    $this->Button(-text    => "Lookup\nSale",
                  -font => $FONT_MD,
                  -command => sub {$this->do_lookup_trn},
                 )->grid(-row => 1, -column => 0, -sticky => 'nsew');
    $this->{"btn_lookup_tix"} = 
    $this->Button(-text    => "Lookup\nTicket",
                  -font => $FONT_MD,
                  -command => sub {$this->do_lookup_tix},
                 )->grid(-row => 2, -column => 0, -sticky => 'nsew');
    $this->{"btn_void_trn"} = 
    $this->Button(-text    => "Void\nSale",
                  -font => $FONT_MD,
                  -command => sub {$this->do_void_trn},
                 )->grid(-row => 1, -column => 1, -sticky => 'nsew');
    $this->{"btn_revoke_tix"} = 
    $this->Button(-text    => "Revoke\nTicket",
                  -font => $FONT_MD,
                  -command => sub {$this->do_revoke_tix},
                 )->grid(-row => 2, -column => 1, -sticky => 'nsew');
    $this->{"btn_show_last_trn"} = 
    $this->Button(-text    => "Show\nLast Sale",
                  -font => $FONT_MD,
                  -command => sub {$this->do_show_last_trn},
                 )->grid(-row => 0, -column => 2, -sticky => 'nsew');
    $this->{"btn_reprint_last_rct"} =
    $this->Button(-text    => "Reprint\nLast Receipt",
                  -font => $FONT_MD,
                  -command => sub {$this->do_reprint_last_rct},
                 )->grid(-row => 1, -column => 2, -sticky => 'nsew');
    $this->{"btn_reprint_last_tix"} =
    $this->Button(-text    => "Reprint\nLast Tickets",
                  -font => $FONT_MD,
                  -command => sub {$this->do_reprint_last_tix},
                 )->grid(-row => 2, -column => 2, -sticky => 'nsew');
    $this->{"btn_show_avail_tix"} =
    $this->Button(-text    => "Show Avail\nTickets",
                  -font => $FONT_MD,
                  -command => sub {$this->do_show_avail_tix},
                 )->grid(-row => 0, -column => 3, -sticky => 'nsew');
    $this->{"btn_cancel_sale"} = 
    $this->Button(-text => "Cancel Sale",
                  -font => $FONT_MD,
                  -command => sub {$this->do_cancel_sale},
                 )->grid(-row => 0, -column => 4, -sticky => 'nsew');
    $this->{"btn_new_sale"} = 
    $this->Button(-text => "New Sale",
                  -font => $FONT_MD,
                  -command => sub {$this->do_new_sale},
                 )->grid(-row => 1, -column => 4, -sticky => 'nsew');
    $this->{"btn_reports"} = 
    $this->Button(-text    => "Reports",
                  -font => $FONT_MD,
                  -command => sub {$this->do_reports},
                 )->grid(-row => 0, -column => 5, -sticky => 'nsew');
    $this->{"btn_quit"} = 
    $this->Button(-text    => "Quit",
                  -font => $FONT_MD,
                  -command => sub {$this->do_quit},
                 )->grid(-row => 2, -column => 5, -sticky => 'nsew');

    return $this;
}

sub dim_by_phase {
    my $this  = shift;
    my $htx   = $this->{htx};
    my $trn   = $htx->{trn};
    my $bill  = $htx->{bill};
    my $phase = $trn->phase;

    if ($phase eq $TRN_PHASE_NEW) {
        $this->{"btn_cancel_sale"}->configure(-state => 'disabled');
        $this->{"btn_new_sale"}->configure(-state => 'disabled');
        $this->{"btn_price_ovr"}->configure(-state => 'disabled');
    }
    elsif ($phase eq $TRN_PHASE_OPN) {
        $this->{"btn_cancel_sale"}->configure(-state => 'normal');
        $this->{"btn_new_sale"}->configure(-state => 'disabled');
        $this->{"btn_price_ovr"}->configure(-state => $bill->{isel}? 'normal' : 'disabled');
    }
    elsif ($phase eq $TRN_PHASE_PAY) {
        $this->{"btn_cancel_sale"}->configure(-state => 'normal');
        $this->{"btn_new_sale"}->configure(-state => 'disabled');
        $this->{"btn_price_ovr"}->configure(-state => 'disabled');
    }
    elsif ($phase eq $TRN_PHASE_XCL) {
        $this->{"btn_cancel_sale"}->configure(-state => 'disabled');
        $this->{"btn_new_sale"}->configure(-state => 'normal');
        $this->{"btn_price_ovr"}->configure(-state => 'disabled');
    }
    elsif ($phase eq $TRN_PHASE_FIN) {
        $this->{"btn_cancel_sale"}->configure(-state => 'disabled');
        $this->{"btn_new_sale"}->configure(-state => 'normal');
        $this->{"btn_price_ovr"}->configure(-state => 'disabled');
    }

    $this->{"btn_show_last_trn"}->configure(-state => $htx->{last_trn}? 'normal' : 'disabled');
    $this->{"btn_reprint_last_rct"}->configure(-state => $htx->{last_trn}? 'normal' : 'disabled');
    $this->{"btn_reprint_last_tix"}->configure(-state => $htx->{last_trn}? 'normal' : 'disabled');
}

sub do_cancel_sale {
    my $this = shift;
    my $htx = $this->{htx};
    my $mw = $htx->{mw};

    my $popup = htx::pop_xcel->new($mw, $htx)->fill();
    my $btn = $popup->show;
    $this->do_new_sale;
}

sub do_new_sale {
    my $this = shift;
    my $htx = $this->{htx};
    my $trn = $htx->{trn};
    my $nums = $htx->{nums};
    my $bill = $htx->{bill};
    my $phase = $trn->phase;

    # Timer still active?  Cancel it...
    $this->afterCancel($this->{auto_new_sale_timer})
        if $this->{auto_new_sale_timer};
    $this->{auto_new_sale_timer} = undef;

    # If the transaction is not complete, we must cancel it first
    if ($phase ne $TRN_PHASE_FIN
     && $phase ne $TRN_PHASE_XCL
     && $phase ne $TRN_PHASE_NEW) {
        $this->do_cancel_sale;
    }

    # Save the old transaction, start a new one
    $htx->{last_trn} = $trn;
    $htx->{trn} = htx::transaction->new(-htx => $htx);
    if ($htx->{trn}->error) {
        die "*** Transaction new() error: " . $htx->{trn}->error . "\n";
    }
    if (!$htx->{trn}->{trnId}) {
        die "*** Zero transaction ID\n";
    }

    # Refresh a few things
    $nums->set_amt(0);
    $bill->update();
    $trn->retally;  # put this and the next three into a transaction::refresh() function
    $trn->phase_check;
    $trn->set_display_state;
}

sub do_quit {
    my $this = shift;
    my $htx = $this->{htx};
    my $trn = $htx->{trn};
    my $phase = $trn->phase;

    # If in the middle of a transaction, verify the quit
    if ($phase ne $TRN_PHASE_FIN
     && $phase ne $TRN_PHASE_XCL
     && $phase ne $TRN_PHASE_NEW) {
        # TODO: popup - "you have an active transaction...
        #   Can't exit now...
        #   [Cancel Transaction]     [Nevermind]
        # return 0 if $pressed eq "Nevermind";

        ### TODO: run cancellation processing
    }

    exit;
}


1;
