#=============================================================================
#
# Hauntix Point of Sale GUI - Credit Card Popup Panel
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;
use Tk;
use Tk::Dialog;
use htx::frame;

package htx::pop_cc;
require Exporter;
our @ISA    = qw(Exporter Tk::DialogBox);
our @EXPORT = qw();
use htx;
use htx::kpentry;
use htx::numkp;
use htx::pos_style;
use htx::transaction;

my $FW    = 400;
my $FH    = 300;

#
# Make a new Credit Card Entry popup window
#
sub new {
    my ($class, $parent, $htx) = @_;
    my $this = $parent->DialogBox(
        -title          => "Payment by Credit Card",
        -default_button => "OK",
        -buttons        => ["Cancel", "OK", "Full Amount"]
    );
    $this->Subwidget("B_Cancel")->configure(-font => $FONT_LG);
    $this->Subwidget("B_Full Amount")->configure(-font => $FONT_LG);
    $this->Subwidget("B_OK")->configure(-font => $FONT_LG);
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    $this->{fmamt} = '$0.00';    # formatted amount for display
    $this->{ccamt} = 0;          # actual amount, in cents
    $this->{dpamt} = undef;      # decimal position, undef=no decimal pt
    $this->{mxamt} = 0;          # max amount (cents), 0=no limit
    $this->{ccinf} = q{};        # credit card misc info
    $this->{focus} = undef;      # widget to keep focus (for keypad entry)
    $this->{autoc} = 1;          # autoclear the field before keying
    $this->{AcctNum}  = q{};
    $this->{CardCode} = q{};
    $this->{ExpDate}  = q{};
    $this->{allow_dup} = 0;

    bless($this, $class);
    return $this;
}

sub fill {
    my $this = shift;

    my $l = $this->add('Frame')
        ->grid(-row => 0, -column => 0, -sticky => 'nsew');
    my $kp = new htx::numkp($this, -font => $FONT_XL)
        ->grid(-row => 0, -column => 1, -sticky => 'nsew');

    # Amount
    my $row = 0;
    $l->Label(-font => $FONT_LG, -text => "Amount to Charge:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    my $eamt = htx::kpentry->new($l,
        -font            => $FONT_LG,
        -highlightcolor  => 'yellow',
        -keypad    => $kp,
        -autoclear => 1,
        -currency  => 1,
#        -textvariable    => \$this->{fmamt},
#        -validate        => 'key',
#        -validatecommand => sub {
#            $_[0] =~ m{^                # Start
#                   ##  (-|\x{2212})?    # optional minus, either style
#                       \$?              # optional dollar sign
#                       \d*              # digits
#                       (\.\d{0,2})?     # one decimal and max two digits
#                      $}x
#        }
    );
#    $eamt->bind('<FocusIn>' => sub {$this->focus_is($F_AMT);});  ### TODO fix this
#    $eamt->bind('<Key>'     => sub {$this->typing();});
    $eamt->grid(-row => $row, -column => 1, -sticky => 'nsew');

    # Note on max amount to charge
    ++$row;
    my $maxtxt
        = $this->{mxamt}
        ? "Maximum charge amount is " . dollars($this->{mxamt})
        : q{};
    $this->{lbl_max} = $l->Label(-font => $FONT_MD, -text => $maxtxt)
        ->grid(-row => $row, -column => 0, -columnspan => 2, -sticky => 'nsew');

    # Account Number
    ++$row;
    $l->Label(-font => $FONT_LG, -text => "Credit Card Number:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    my $e_acctnum = new htx::kpentry($l,
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
        -keypad    => $kp,
        -autoclear => 1,
        -number    => 1,
        -integer   => 1,
#        -textvariable   => \$this->{AcctNum}
    )->grid(-row => $row, -column => 1, -sticky => 'nsew');
    $e_acctnum->bind('<Key>'     => sub {$this->test_fields;});

    # CCV Field
    ++$row;
    $l->Label(-font => $FONT_LG, -text => "CCV Number:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    my $e_ccv = new htx::kpentry($l,
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
#        -textvariable   => \$this->{CardCode}
        -keypad    => $kp,
        -autoclear => 1,
        -number    => 1,
        -integer   => 1,
    )->grid(-row => $row, -column => 1, -sticky => 'nsew');
    $e_ccv->bind('<Key>'     => sub {$this->test_fields;});

    # Expiration Date
    ++$row;
    $l->Label(-font => $FONT_LG, -text => "Expiration Date:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    my $e_exp = new htx::kpentry($l,
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
#        -textvariable   => \$this->{ExpDate}
        -keypad    => $kp,
        -autoclear => 1,
        -number    => 1,
        -integer   => 1,
    )->grid(-row => $row, -column => 1, -sticky => 'nsew');
    $e_exp->bind('<Key>'     => sub {$this->test_fields;});

    # Comment field
    ++$row;
    $l->Label(-font => $FONT_LG, -text => "Comment:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    my $einf = $l->Entry(
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
        -textvariable   => \$this->{ccinf}
    );
#    $einf->bind('<FocusIn>' => sub {$this->focus_is($F_NUM);});
    $einf->grid(-row => $row, -column => 1, -sticky => 'nsew');

    # Processing Options
    ++$row;
    $l->Label(-font => $FONT_LG, -text => "Options:")
        ->grid(-row => $row, -column => 0, -sticky => 'nse');
    $l->Checkbutton(-text => "Allow duplicate charge",
                    -font => $FONT_BG,
                    -variable => \$this->{allow_dup}
    )->grid(-row => $row, -column => 1, -sticky => 'nsew');

    # Warning messages
    ++$row;
    $this->{lbl_msg} = $l->Label(
        -font       => $FONT_MD,
        -foreground => $COLOR_RED,
        -text       => q{}
    )->grid(-row => $row, -column => 0, -columnspan => 2, -sticky => 'nsew');

    # Initial field check
    $this->test_fields();

    # Set focus to the card number field
    $e_acctnum->focus;
    return $this;
}

sub focus_is {
    my ($this, $focus) = @_;
    $this->{autoc} = 1;
    $this->{focus} = $focus;
}

sub get_amt {
    my $this = shift;
    return $this->{ccamt};    #cents
}

sub get_info {
    my $this = shift;
    return $this->{ccinf};
}

sub set_amt {
    my ($this, $cents) = @_;
    $this->{ccamt} = $cents;
    $this->{fmamt} = dollars($cents);
    return $this->{ccamt};
}

sub set_info {
    my ($this, $info) = @_;
    return $this->{ccinf} = $info;
}

sub set_max {
    my ($this, $cents) = @_;
    $this->{mxamt} = $cents;
    my $maxtxt
        = $this->{mxamt}
        ? "Maximum charge amount is " . dollars($this->{mxamt})
        : q{};
    $this->{lbl_max}->configure(-text => $maxtxt);
    return $this->{mxamt};
}

sub show {
    my ($this, $amt, $info) = @_;
    $this->{autoc} = 1;
#    $this->{focus} = $F_AMT;
    if (defined $amt) {
        $this->set_amt($amt);
        $this->Subwidget("B_OK")->configure(-state => 'normal');
        $this->{lbl_msg}->configure(-text => q{});
    }
    $this->set_info($info) if defined $info;
    return $this->Show();
}

sub test_fields {
    my $this = shift;
### TODO parse out swipe data
# Change this to parse and test the fields.
# If swipe data is found in any field, parse it into the {Track} field
#   and clear the others.
# Then call this fn at all ui mod pts.

    # Test for a swipe track in a field
    $this->{Track}
            = $this->{fmamt}    =~ s/(;\d{13,19}=\d{16}\?)// ? $1
            : $this->{AcctNum}  =~ s/(;\d{13,19}=\d{16}\?)// ? $1
            : $this->{CardCode} =~ s/(;\d{13,19}=\d{16}\?)// ? $1
            : $this->{ExpDate}  =~ s/(;\d{13,19}=\d{16}\?)// ? $1
            :                                                 q{};
    $this->{AcctNum}  = q{} if $this->{Track};
    $this->{CardCode} = q{} if $this->{Track};
    $this->{ExpDate}  = q{} if $this->{Track};

    # Cleanup fields
    $this->{AcctNum}  =~ s/[^\d]//g;
    $this->{CardCode} =~ s/[^\d]//g;
    $this->{ExpDate}  =~ s/[^\d]//g;

    # Is there an amount?
    if ($this->{ccamt} =~ m/^\s*$/ || !$this->{ccamt}) {
        $this->{lbl_msg}->configure(-text => "Enter an amount to be charged");
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        return 0;
    }
    #(note: the Entry field validation should prevent this from occurring)
    if ($this->{ccamt} !~ m/^\d+$/) {
        $this->{lbl_msg}->configure(-text => "Invalid charge amount.");
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        return 0;
    }

    # Do we have valid CC info?
    if (!$this->{Track} && ($this->{AcctNum}  =~ m/^\s*$/
                         || $this->{CardCode} =~ m/^\s*$/
                         || $this->{ExpDate}  =~ m/^\s*$/)) {
        $this->{lbl_msg}->configure(-text => "Enter card info or swipe card.");
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        $this->Subwidget("B_Full Amount")->configure(-state => 'disabled');
        return 0;
    }
    my $msg = q{};
    $msg .= "Invalid Credit Card Number. "
        if !$this->{Track} && $this->{AcctNum}  !~ m/^\d+$/;
    $msg .= "Invalid CCV Number. "
        if !$this->{Track} && $this->{CardCode} !~ m/^\d{3,4}$/;
    $msg .= "Invalid Expiration Date."
        if !$this->{Track} && $this->{ExpDate}  !~ m/^(0[1-9]|1[0-2])\d\d$/;
    if ($msg) {
        $this->{lbl_msg}->configure(-text => $msg);
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        $this->Subwidget("B_Full Amount")->configure(-state => 'disabled');
        return 0;
    }

    # Have we exceeded the max amount?
    if ($this->{mxamt} && ($this->{ccamt} > $this->{mxamt})) {
        my $msg
            = "The charge amount must be no more than "
            . dollars($this->{mxamt}) . "\n"
            . "Please enter a lower amount.";
        $this->{lbl_msg}->configure(-text => $msg);
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        return 0;
    }

    # Good to go
    $this->{lbl_msg}->configure(-text => q{});
    $this->Subwidget("B_OK")->configure(-state => 'normal');
    $this->Subwidget("B_Full Amount")->configure(-state => 'normal');
    return 1;
}

# Called when the user types (on the physical keyboard) in the amt field
sub typing {
    my ($this, $key) = @_;
    $this->{ccamt} = cents($this->{fmamt});
    $this->{dpamt}
        = $this->{fmamt} =~ m{\.\d\d+$} ? 2
        : $this->{fmamt} =~ m{\.\d$}    ? 1
        : $this->{fmamt} =~ m{\.$}      ? 0
        :                                 undef;
    $this->{autoc} = 0;
    $this->test_fields;
    return 1;
}
