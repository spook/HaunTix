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
  our @ISA    = qw(htx::frame);
  use htx::pos_style;
  use Term::Emit qw/:all/;

  my $FW    = 250;
  my $FH    = 130;
  my $DEBUG = $ENV{'HTX_DEBUG'} || 0;

  my $SHOWLIST;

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
    my $db = $htx->{db};
    my @tix_states = qw/Idle Held Sold Used Void Swap/;
    my %state_codes = (Idle => 'I', Held => 'H', Sold => 'S', Used => 'U', Void => 'V', Swap => 'W');
    my @tix_pools = qw/b w/;
    emit "Getting ticket counts" if $DEBUG;

    $this->Label(-text=>"Ticket Counts", -font => $FONT_SM)->grid(-row=>0, -column=>0, -columnspan => 3);
#    $this->Label(-text=>"Show", -font => $FONT_XS)->grid(-row=>1, -column=>0);
#    $this->Label(-text=>"Pool", -font => $FONT_XS)->grid(-row=>1, -column=>1);
#    $this->Label(-text=>join('/',@tix_states), -font => $FONT_XS)->grid(-row=>1, -column=>2);

    # Get show IDs and names
    if (!$SHOWLIST) {
        my $sql = "SELECT shoName,shoId FROM shows;";
        emit_text "SQL = $sql" if $DEBUG;
        $SHOWLIST = $db->select($sql);
        if ($db->error) {
            $this->{err} = "Error selecting show records : " . $db->error;
            emit_error {-reason => $this->{err}} if $DEBUG;
            return $this;
        }
    }

    # For each show, lookup ticket counts
    my $r = 2;
    foreach my $show (@$SHOWLIST) {
        foreach my $pool (@tix_pools) {
            $this->Label(-text=>$show->{shoName}, -font => $FONT_XS)->grid(-row=>$r, -column=>0);
            $this->Label(-text=>$pool, -font => $FONT_XS)->grid(-row=>$r, -column=>1);
#            my $c = 2;
            my @counts = ();
            foreach my $tstate (@tix_states) {
                my $sql = "SELECT COUNT(*) AS count FROM tickets"
                        . " WHERE shoId = " . $db->quote($show->{shoId})
                        . "  AND  tixPool = " . $db->quote($pool)
                        . "  AND  tixState = " . $db->quote($tstate)
                        . q{;};
                emit_text "SQL = $sql" if $DEBUG;
                my $countrecs = $db->select($sql);
                if ($db->error) {
                    $this->{err} = "Error getting ticket count : " . $db->error;
                    emit_error {-reason => $this->{err}} if $DEBUG;
                    return $this;
                }
                if (@$countrecs != 1) {
                    $this->{err} = "Did not get one count record for ticket counts";
                    emit_error {-reason => $this->{err}} if $DEBUG;
                    return $this;
                }
                my $cnt = $state_codes{$tstate} . $countrecs->[0]->{count};
                push @counts, $cnt;
            }
            $this->Label(-text=>join(q{ },@counts), -font => $FONT_XS)->grid(-row=>$r++, -column=>2);
        }
    }

    return $this;
}

#
# Update the panel
#
sub update {
    my $this = shift;

    # Delete existing items in the panel
    foreach my $kid ($this->children()) {
        $kid->destroy() if Tk::Exists $kid;
    }

    # Then refill it
    return $this->fill();
}


1;
