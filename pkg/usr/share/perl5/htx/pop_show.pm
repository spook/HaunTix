#=============================================================================
#
# Hauntix Point of Sale GUI - Show Selector Popup Panel
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use Tk::DialogBox;

package htx::pop_show;
  our @ISA    = qw(Tk::DialogBox);
  use Date::Manip;
  use htx;
  use htx::pos_style;
  use htx::show;
  use htx::ticket;

  my $FW    = 660;
  my $FH    = 550;

#
# Make a new showtime selection popup for timed-ticket shows (not GA shows)
#
sub new {
    my ($class, $parent, $htx) = @_;
    my $this = $parent->DialogBox(
        -title          => "Choose Showtime",
        -default_button => "Cancel",
        -buttons        => ["FlexTix", "Cancel"]
    );
    $this->geometry($FW . "x" . $FH);
    $this->Subwidget("B_Cancel")->configure(-font => $FONT_LG);
    $this->Subwidget("B_FlexTix")->configure(-font => $FONT_LG);
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{the_show} = undef;
    $this->{firt_day} = q{};
    $this->{view_day} = q{};
    $this->{last_day} = q{};
    $this->{htx}      = $htx;
    bless($this, $class);
    return $this;
}

sub fill {
    my $this = shift;
	my $htx = $this->{htx};

    my %cargs = _c(@_);
	$this->{qty}      = $cargs{qty}      || 1; 
	$this->{shoClass} = $cargs{shoclass} || "REG"; 
	$this->{tixPool}  = $cargs{tixpool}  || $TIX_POOL_BOOTH;

    # Figure out show schedule, first day available, make buttons (don't display yet)
    $this->{shows} ||= htx::show::availables(-htx        => $this->{htx},
                                             -shoClass   => $this->{shoClass},
                                             -shoIsTimed => 1,
                                             -tixPool    => $this->{tixPool});
    my $f = $this->add('Frame')->pack;
    my $g = $this->add('Frame')->pack;
    if ($htx::show::ERR) {
        $g->Label(-text => "Error encountered",
                  -font => $FONT_BG)->pack;
        $g->Label(-text => $htx::show::ERR)->pack;
        return $this;
    }

    # Show's buttons
    $this->{noshow_lbl} = $g->Label(-text => "No Shows On This Day",
                                    -font => $FONT_LG,
                                    -fg   => $COLOR_DKGRN);
    foreach my $show (@{$this->{shows}}) {
        my $tix_avail = $show->{count};
        $show->{qty_ok} = $tix_avail >= $this->{qty};
        $show->{day_ok} = Date_Cmp(DateCalc($show->{shoTime},
                                     ParseDateDelta($show->{shoSellUntil})),
                                   "now") > 0;
        my $cost = dollars($show->{shoCost});
        my $sout = $tix_avail? "$tix_avail Avail $cost" : "SOLD OUT";
        my $stat = $show->{day_ok}? q{} : " - CLOSED";
        $this->{firt_day} = UnixDate($show->{shoTime}, '%Y%m%d')
            if !$this->{firt_day};
        $this->{view_day} = UnixDate($show->{shoTime}, '%Y%m%d')
            if !$this->{view_day} && $show->{qty_ok} & $show->{day_ok};
        $this->{last_day} = UnixDate($show->{shoTime}, '%Y%m%d');
        my $time = UnixDate($show->{shoTime}, '%I:%M %p');
        $time =~ s/^0//;
        $show->{btn} = $g
            ->Button(-text    => "$time\n$sout$stat",  ### TODO: lg font for time, sm for status
                     -font    => $FONT_BG,
                     -state   => $show->{qty_ok} & $show->{day_ok}? 'normal' : 'disabled',
                     -command => sub {$this->{the_show} = $show;
                                      $this->Exit;
                                     });
    }

    # Header
    $f->Label(-text => "Choose Show Time",
              -font => $FONT_BG)
      ->grid(-row=>0, -column=>0, -columnspan=>3, -sticky => 'ew');
    my $what = "$this->{qty} $this->{shoClass} Ticket";
    $what .= "s" if $this->{qty} != 1;
    $f->Label(-text => $what,
              -font => $FONT_XL,
              -fg   => $COLOR_DKGRN)
      ->grid(-row=>1, -column=>0, -columnspan=>3, -sticky => 'ew');
    $this->{prev_btn} = $f->Button(-text => " < ",
               -font => $FONT_LG,
               -command => sub {$this->scroll_day(-1)})
      ->grid(-row=>2, -column=>0);
    $this->{day_lbl} = $f->Label(-text => 'Loading...',
                                 -font => $FONT_LG)
      ->grid(-row=>2, -column=>1, -sticky => 'ew', -ipadx => '21px');
    $this->{next_btn} = $f->Button(-text => " > ",
               -font => $FONT_LG,
               -command => sub {$this->scroll_day(1)})
      ->grid(-row=>2, -column=>2);

    $this->display_day;
    return $this;
}

sub display_day {
    my $this = shift;

    # Day
    my $pok = Date_Cmp($this->{firt_day}, $this->{view_day}) < 0;
    my $nok = Date_Cmp($this->{view_day}, $this->{last_day}) < 0;
    $this->{prev_btn}->configure(-state => $pok? 'normal' : 'disabled');
    $this->{next_btn}->configure(-state => $nok? 'normal' : 'disabled');
    $this->{day_lbl}->configure(-text => UnixDate($this->{view_day}, "\%A\n\%d \%B \%Y"));

    # Show's Buttons (*** move to own sub days_buttons())
    my $bpos = 0;
    my $cols = 3;
    $this->{noshow_lbl}->gridForget;
    foreach my $show (@{$this->{shows}}) {
        $show->{btn}->gridForget;
        if (UnixDate($show->{shoTime},'%Y%m%d') eq $this->{view_day}) {
            my ($r, $c) = (int($bpos/$cols), $bpos % $cols);
            $bpos++;
            $show->{btn}->grid(-row    => $r,
                               -column => $c,
                               -ipadx  => '7px',
                               -ipady  => '3px',
                               -sticky => 'nesw');
        }
    }
    if (!$bpos) {
        $this->{noshow_lbl}->grid(-row    => 0,
                                  -column => 0,
                                  -ipadx  => '40px',
                                  -ipady  => '30px',
                                  -sticky => 'nesw');
    }
}

sub scroll_day {
    my ($this, $days) = @_;
    $this->{view_day} = UnixDate(DateCalc($this->{view_day}, "$days days"), '%Y%m%d');
### TEST    print "--- [$days] New view day = $this->{view_day}\n";
    $this->display_day;
}

# returns the selected show ID; undef means none (cancelled)
sub selected_show {
    my $this = shift;
    return $this->{the_show};
}

# Modify the item name to include the show time
sub modified_name {
    my $this = shift;
    my $itmName = shift;
    return $itmName if !$this->{the_show};
    my $class = $this->{shoClass};
    my $showtime = UnixDate($this->{the_show}->{shoTime}, q{%I:%M %a %d %b});
    $showtime =~ s/^0//;
    return "$class Tix $showtime";
}

# Display the popup (confusing name - not related to an event's show)
sub show {
    my ($this) = @_;
    return $this->Show();
}

1;
