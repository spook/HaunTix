#=============================================================================
#
# Hauntix Point of Sale GUI - Bill Tally (receipt-like display)
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use htx::frame;

package htx::pos_bill;
require Exporter;
our @ISA    = qw(Exporter htx::frame);
our @EXPORT = qw();
use htx;
use htx::transaction;
use htx::pos_style;

my $FW = 365;
my $FH = 530;

my $COLOR_TXT_NOP = "black";      # Ordinary text
my $COLOR_TXT_PRD = "#008000";    # Product text (green-ish)
my $COLOR_TXT_TAX = "#806000";    # Taxable Product text (gold-ish)
my $COLOR_TXT_UPG = "#000080";    # Upgrade text (blue-ish)
my $COLOR_TXT_DSC = "#800000";    # Discount text (red-ish)

#
# Make a new bill (receipt) tally panel
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
       # -background  => $COLOR_NOP,
        -width       => $FW,
        -height      => $FH,
    );
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    bless($this, $class);
    return $this;
}

#
# Populate the bill (receipt) panel.  Here are the parts:
#       Header:
#           (printed receipt only) Logo image
#           Transaction number
#           Station (terminal) ID
#           Cashier info
#       Sale Items:
#           Products
#           Upgrades
#           Discounts
#           Apply-to-all comps
#       Totals:
#           Divider
#           Subtotal
#           Taxes
#           Divider
#           Total
#       Payments/Change:
#           Divider
#           Paid Cash
#           Paid Check(s)...
#           Paid CC(s)...
#           Change Given/Still Owed...
#       Footer:
#           (printed receipt only) Barcode of transaction #
#           Transaction number again
#           Date & time
#           Product Counts
#
sub fill {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    if (@{$trn->{sales}} == 0) {
        $this->Label(-text => "")->pack(-side => 'top');
        $this->Label(-text => "----------------------------------------")
            ->pack(-side => 'top');
        $this->Label(-text => "Ready for Sale", -font => $FONT_MD)
            ->pack(-side => 'top');
        $this->Label(-text => "----------------------------------------")
            ->pack(-side => 'top');
        return $this;
    }
    $this->fill_header();
    $this->fill_sales();
    $this->fill_totals();
    $this->fill_payments();
    $this->fill_footer();
    return $this;
}

sub fill_header {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    $this->Label(
        -text => "Transaction #$trn->{trnId}",
        -font => $FONT_SM
    )->pack(-anchor => 'center');
}

sub fill_sales {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    # Show products first
    foreach my $sale ($trn->sales()) {
        next unless $sale->{salType} eq 'prd';
        $this->fill_sale_line($sale);
    }

    # Then show upgrades
    foreach my $sale ($trn->sales()) {
        next unless $sale->{salType} eq 'upg';
        $this->fill_sale_line($sale);
    }

    # Lastly, show discounts
    foreach my $sale ($trn->sales()) {
        next unless $sale->{salType} eq 'dsc';
        $this->fill_sale_line($sale);
    }

    ### TODO: apply-to-all comps
}

sub fill_sale_line {
    my ($this, $sale) = @_;
    my $htx = $this->{htx};
    my $trn = $htx->{trn};

    my $fg
        = ($sale->{salType} eq 'prd')
        && !$sale->{salIsTaxable} ? $COLOR_TXT_PRD
        : ($sale->{salType} eq 'prd')
        && $sale->{salIsTaxable} ? $COLOR_TXT_TAX
        : $sale->{salType} eq 'upg' ? $COLOR_TXT_UPG
        : $sale->{salType} eq 'dsc' ? $COLOR_TXT_DSC
        :                             $COLOR_TXT_NOP;

    my $qty    = $sale->{salQuantity};
    my $nam    = $sale->{salName};
    my $per    = $sale->{salCost};
    my $tot    = $per * $qty;
    my $taxstr = $sale->{salIsTaxable} ? q{TX} : q{};

    # TODO if $qty > 99 || length($totstr) > 9 ... use TWO-LINE format
    # One-line format
    my $iline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $iline->Label(
        -text       => $qty + 0,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%0',
        -right  => '%7',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $nam,
        -font       => $FONT_SM,
        -anchor     => 'w',
        -foreground => $fg
        )->form(
        -left   => '%7',
        -right  => '%51',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => dollars($per),
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%51',
        -right  => '%71',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => dollars($tot),
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%72',
        -right  => '%94',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $taxstr,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%94',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );
}

sub fill_totals {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    # Divider line
    my $dline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $dline->Label(-text => q{-} x 40, -font => $FONT_SM, -anchor => 'e')
        ->form(
        -left   => '%50',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );

    # Subtotal
    my $sline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $sline->Label(-text => "Subtotal", -font => $FONT_SM, -anchor => 'e')
        ->form(
        -left   => '%36',
        -right  => '%66',
        -top    => '%0',
        -bottom => '%100'
        );
    $sline->Label(
        -text   => dollars($trn->subtotal()),
        -font   => $FONT_SM,
        -anchor => 'e'
        )->form(
        -left   => '%67',
        -right  => '%94',
        -top    => '%0',
        -bottom => '%100'
        );

    # Tax
    my $ratestr = sprintf('%4.2f', $trn->taxrate()) . q{%};
    my $xline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $xline->Label(
        -text   => "$ratestr Tax",
        -font   => $FONT_SM,
        -anchor => 'e'
        )->form(
        -left   => '%36',
        -right  => '%66',
        -top    => '%0',
        -bottom => '%100'
        );
    $xline->Label(
        -text   => dollars($trn->tax()),
        -font   => $FONT_SM,
        -anchor => 'e'
        )->form(
        -left   => '%67',
        -right  => '%94',
        -top    => '%0',
        -bottom => '%100'
        );

    # Total
    my $tline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $tline->Label(
        -text   => "Total",
        -font   => "$FONT_SM bold",
        -anchor => 'e'
        )->form(
        -left   => '%36',
        -right  => '%66',
        -top    => '%0',
        -bottom => '%100'
        );
    $tline->Label(
        -text   => dollars($trn->total()),
        -font   => "$FONT_SM bold",
        -anchor => 'e'
        )->form(
        -left   => '%67',
        -right  => '%94',
        -top    => '%0',
        -bottom => '%100'
        );
}

sub fill_payments {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    # Any money given yet?
    return
        if !$trn->cash() && !$trn->check() && !$trn->cc();

    # Divider line
    my $dline = $this->Frame(-height => 28)->pack(-fill => 'x');
    $dline->Label(-text => q{-} x 40, -font => $FONT_SM, -anchor => 'e')
        ->form(
        -left   => '%50',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );

    # Cash
    if ($trn->cash()) {
        my $line = $this->Frame(-height => 28)->pack(-fill => 'x');
        $line->Label(
            -text   => "Paid Cash",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%36',
            -right  => '%66',
            -top    => '%0',
            -bottom => '%100'
            );
        $line->Label(
            -text   => dollars($trn->cash()),
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%67',
            -right  => '%94',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # Check
    if ($trn->check()) {
        my $line = $this->Frame(-height => 28)->pack(-fill => 'x');
        my $cinfo = $trn->checkinfo() || q{};
        $line->Label(
            -text   => "Paid Check $cinfo",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%36',
            -right  => '%66',
            -top    => '%0',
            -bottom => '%100'
            );
        $line->Label(
            -text   => dollars($trn->check()),
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%67',
            -right  => '%94',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # CC
    if ($trn->cc()) {
        my $line = $this->Frame(-height => 28)->pack(-fill => 'x');
        my $cinfo = $trn->ccinfo() || q{};
        $line->Label(
            -text   => "Paid CC $cinfo",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%36',
            -right  => '%66',
            -top    => '%0',
            -bottom => '%100'
            );
        $line->Label(
            -text   => dollars($trn->cc()),
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%67',
            -right  => '%94',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # Show the balance due or change
    my $line = $this->Frame(-height => 28)->pack(-fill => 'x');
    if ($trn->change() >= 0) {

        # Change due
        $line->Label(-text => "Change", -font => $FONT_SM, -anchor => 'e')
            ->form(
            -left   => '%36',
            -right  => '%66',
            -top    => '%0',
            -bottom => '%100'
            );
        $line->Label(
            -text   => dollars($trn->change()),
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%67',
            -right  => '%94',
            -top    => '%0',
            -bottom => '%100'
            );
    }
    else {

        # Balance still owed
        $line->Label(
            -text       => "Balance Owed",
            -font       => $FONT_SM,
            -anchor     => 'e',
            -foreground => $COLOR_RED
            )->form(
            -left   => '%36',
            -right  => '%66',
            -top    => '%0',
            -bottom => '%100'
            );
        $line->Label(
            -text       => dollars(-$trn->change()),
            -font       => $FONT_SM,
            -anchor     => 'e',
            -foreground => $COLOR_RED
            )->form(
            -left   => '%67',
            -right  => '%94',
            -top    => '%0',
            -bottom => '%100'
            );
    }
}

sub fill_footer {
    my $this = shift;
    my $htx  = $this->{htx};
    my $trn  = $htx->{trn};

    # Summary line - at bottom
    my $prdcount = $trn->{prdcount};    ### TODO: accessors
    my $upgcount = $trn->{upgcount};
    my $dsccount = $trn->{dsccount};
    my $cline
        = $this->Frame(-height => 35)->pack(-side => 'bottom', -fill => 'x');
    $cline->Label(
        -text =>
            "$prdcount Items Sold * $upgcount Upgrades * $dsccount Discounts Given",
        -font   => $FONT_SM,
        -anchor => 's'
        )->form(
        -left   => '%1',
        -right  => '%99',
        -top    => '%0',
        -bottom => '%100'
        );

    # Sale complete?
    if ($trn->phase() eq $TRN_PHASE_FIN) {
        $this->Label(-text => "*************", -font => $FONT_MD)
            ->pack(-side => 'bottom');
        $this->Label(-text => "Sale Complete", -font => $FONT_MD)
            ->pack(-side => 'bottom');
        $this->Label(-text => "*************", -font => $FONT_MD)
            ->pack(-side => 'bottom');
    }

}

#
# Update the bill (receipt) panel
#
sub update {
    my $this = shift;

    # Delete existing items in the bill
    foreach my $kid ($this->children()) {
        $kid->destroy() if Tk::Exists $kid;
    }

    # Then refill it
    return $this->fill();
}

1;
