#=============================================================================
#
# Hauntix Point of Sale GUI - Check Popup Panel
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;
use Tk;
use Tk::Dialog;
use htx::frame;

package htx::pop_check;
require Exporter;
our @ISA    = qw(Exporter Tk::DialogBox);
our @EXPORT = qw();
use htx;
use htx::pos_style;
use htx::transaction;

my $FW    = 400;
my $FH    = 300;
my $F_AMT = 0;
my $F_NUM = 1;

#
# Make a new check-entry popup
#
sub new {
    my ($class, $parent, $htx) = @_;
    my $this = $parent->DialogBox(
        -title          => "Payment by Check",
        -default_button => "OK",
        -buttons        => ["Cancel", "OK", "Full Amount"]
    );
    $this->Subwidget("B_Cancel")->configure(-font => $FONT_LG);
    $this->Subwidget("B_Full Amount")->configure(-font => $FONT_LG);
    $this->Subwidget("B_OK")->configure(-font => $FONT_LG);
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    $this->{fmamt} = '$0.00';    # formatted amount for display
    $this->{ckamt} = 0;          # actual amount, in cents
    $this->{dpamt} = undef;      # decimal position, undef=no decimal pt
    $this->{mxamt} = 0;          # max amount (cents), 0=no limit
    $this->{cknum} = q{};        # check number or other info
    $this->{focus} = $F_AMT;     # what field gets focus?
    $this->{autoc} = 1;          # autoclear the field before keying
    bless($this, $class);
    return $this;
}

sub fill {
    my $this = shift;

    my $l = $this->add('Frame')
        ->grid(-row => 0, -column => 0, -sticky => 'nsew');
    my $r = $this->add('Frame')
        ->grid(-row => 0, -column => 1, -sticky => 'nsew');

    $l->Label(-font => $FONT_LG, -text => "Check Amount:")
        ->grid(-row => 0, -column => 0, -sticky => 'nsew');
    my $eamt = $l->Entry(
        -font            => $FONT_LG,
        -highlightcolor  => 'yellow',
        -textvariable    => \$this->{fmamt},
        -validate        => 'key',
        -validatecommand => sub {
            $_[0] =~ m{^                # Start
                   ##  (-|\x{2212})?    # optional minus, either style
                       \$?              # optional dollar sign
                       \d*              # digits
                       (\.\d{0,2})?     # one decimal and max two digits
                      $}x
        }
    );
    $eamt->bind('<FocusIn>' => sub {$this->focus_is($F_AMT);});
    $eamt->bind('<Key>'     => sub {$this->typing();});
    $eamt->grid(-row => 0, -column => 1, -sticky => 'nsew');

    my $maxtxt
        = $this->{mxamt}
        ? "Maximum check amount is " . dollars($this->{mxamt})
        : q{};
    $this->{lbl_max} = $l->Label(-font => $FONT_MD, -text => $maxtxt)
        ->grid(-row => 1, -column => 0, -columnspan => 2, -sticky => 'nsew');

    $l->Label(-font => $FONT_LG, -text => "Check Number:")
        ->grid(-row => 2, -column => 0, -sticky => 'nsew');
    my $einf = $l->Entry(
        -font           => $FONT_LG,
        -highlightcolor => 'yellow',
        -textvariable   => \$this->{cknum}
    );
    $einf->bind('<FocusIn>' => sub {$this->focus_is($F_NUM);});
    $einf->grid(-row => 2, -column => 1, -sticky => 'nsew');

    $this->{lbl_msg} = $l->Label(
        -font       => $FONT_MD,
        -foreground => $COLOR_RED,
        -text       => q{}
    )->grid(-row => 3, -column => 0, -columnspan => 2, -sticky => 'nsew');

    my $i = 0;
    foreach my $n (qw{7 8 9 4 5 6 1 2 3 . 0 C}) {
        my $this->{"key_$n"} = $r->Button(
            -text    => $n,
            -font    => $FONT_XL,
            -command => sub {$this->padpress($n);}
            )->grid(
            -row    => int($i / 3),
            -column => $i % 3,
            -sticky => 'nsew'
            );
        ++$i;
    }

    return $this;
}

sub focus_is {
    my ($this, $focus) = @_;
    $this->{autoc} = 1;
    $this->{focus} = $focus;
}

sub get_amt {
    my $this = shift;
    return $this->{ckamt};    #cents
}

sub get_info {
    my $this = shift;
    return $this->{cknum};
}

sub padpress {
    my ($this, $key) = @_;
    my $mw = $this->{htx}->{mw};
    if ($this->{focus} == $F_AMT) {

        # Amount Field
        if ($this->{autoc}) {
            $this->{ckamt} = 0;
            $this->{dpamt} = undef;
            $this->{autoc} = 0;
        }
        if ($key =~ m/^\d+$/) {
            if (defined $this->{dpamt}) {
                return $mw->bell()
                    if $this->{dpamt} >= 2;    # max two decimal digits
                $this->{ckamt} += $this->{dpamt} ? $key : $key * 10;
                $this->{dpamt}++;
            }
            else {

                # dollars portion
                $this->{ckamt} *= 10;
                $this->{ckamt} += $key * 100;
            }
        }
        elsif ($key eq q{.}) {
            return $mw->bell()
                if defined $this->{dpamt};    # already got decimal pt
            $this->{dpamt} = 0;
        }
        elsif ($key eq 'C') {
            $this->{ckamt} = 0;
            $this->{dpamt} = undef;
        }
        else {
            return $mw->bell();               # Bad key
        }
        $this->{fmamt} = dollars($this->{ckamt});
        $this->test_max_amount();
    }
    else {

        # Check number/info field
        $this->{cknum} = q{} if $this->{autoc};
        $this->{autoc} = 0;
        if ($key eq 'C') {
            $this->{cknum} = q{};
        }
        else {
            $this->{cknum} .= $key;
        }
    }
}

sub set_amt {
    my ($this, $cents) = @_;
    $this->{ckamt} = $cents;
    $this->{fmamt} = dollars($cents);
    return $this->{ckamt};
}

sub set_info {
    my ($this, $info) = @_;
    return $this->{cknum} = $info;
}

sub set_max {
    my ($this, $cents) = @_;
    $this->{mxamt} = $cents;
    my $maxtxt
        = $this->{mxamt}
        ? "Maximum check amount is " . dollars($this->{mxamt})
        : q{};
    $this->{lbl_max}->configure(-text => $maxtxt);
    return $this->{mxamt};
}

sub show {
    my ($this, $amt, $info) = @_;
    $this->{autoc} = 1;
    $this->{focus} = $F_AMT;
    if (defined $amt) {
        $this->set_amt($amt);
        $this->Subwidget("B_OK")->configure(-state => 'normal');
        $this->{lbl_msg}->configure(-text => q{});
    }
    $this->set_info($info) if defined $info;
    return $this->Show();
}

sub test_max_amount {
    my $this = shift;

    # Have we exceeded the max amount?
    if ($this->{mxamt} && ($this->{ckamt} > $this->{mxamt})) {
        my $msg
            = "The check amount must be less than "
            . dollars($this->{mxamt}) . "\n"
            . "Please enter a lower amount.";
        $this->{lbl_msg}->configure(-text => $msg);
        $this->Subwidget("B_OK")->configure(-state => 'disabled');
        return 0;
    }
    $this->{lbl_msg}->configure(-text => q{});
    $this->Subwidget("B_OK")->configure(-state => 'normal');
    return 1;
}

# Called when the user types (on the physical keyboard) in the amt field
sub typing {
    my ($this, $key) = @_;
    $this->{ckamt} = cents($this->{fmamt});
    $this->{dpamt}
        = $this->{fmamt} =~ m{\.\d\d+$} ? 2
        : $this->{fmamt} =~ m{\.\d$}    ? 1
        : $this->{fmamt} =~ m{\.$}      ? 0
        :                                 undef;
    $this->{autoc} = 0;
    $this->test_max_amount;
    return 1;
}
