#=============================================================================
#
# Hauntix Point of Sale GUI - Info panel
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use htx::frame;

package htx::pos_info;
require Exporter;
our @ISA    = qw(Exporter htx::frame);
our @EXPORT = qw();
use htx::pos_style;

my $FW            = 250;
my $FH            = 130;

#
# Make a new info panel
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
     #   -background  => $COLOR_NOP,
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

    $this->Label(-text=>"Info Panel... TBS")->pack;

    return $this;
}


1;
