#=============================================================================
#
# Hauntix Point of Sale GUI - Header
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;
use htx::frame;

package htx::pos_head;
  require Exporter;
  our @ISA    = qw(Exporter htx::frame);
  our @EXPORT = qw();
  use POSIX qw(strftime);
  use htx::pos_style;

  my $FW = 1024;
  my $FH = 76;

#
# Make a new header
#
sub new {
    my ($class, $parent_frame, $htx) = @_;
    my $this = $parent_frame->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
        -background  => $COLOR_VIO,
        -width       => $FW,
        -height      => $FH,
    );
    $this->{wantsize} = [-width => $FW, -height => $FH];
    $this->{htx} = $htx;
    bless($this, $class);
    return $this;
}

#
# Fill in the header
#
sub fill {
    my $this = shift;
    $this->userinfo_frame()->form(
        -left   => '%0',
        -right  => '%25',
        -top    => '%0',
        -bottom => '%100'
    );
    $this->title_frame()->form(
        -left   => '%25',
        -right  => '%75',
        -top    => '%0',
        -bottom => '%100'
    );
    $this->status_frame()->form(
        -left   => '%75',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
    );
    return $this;
}

#
# Start things that run in the header (like clocks, status checkers, etc)
#
sub start {
    my $this = shift;
    my $htx  = $this->{htx};

    $htx->{clock_tmr}
        = $this->repeat(1000, sub {_update_current_time($htx->{clock_lbl})});

    return $this;
}

#
# Stop things that're running in the header
#
sub stop {
    my $this = shift;
    my $htx  = $this->{htx};

    $this->afterCancel($htx->{clock_tmr});

    return $this;
}

sub title_frame {
    my $this = shift;
    my $htx  = $this->{htx};
    my $f    = $this->Frame(-borderwidth => 1, -relief => 'groove');
    $f->Label(
        -text       => 'Hauntix Ticketing System',
        -font       => "$FONT_LG bold",
        -foreground => $COLOR_RED,
    )->pack();

    # Setup time clock
    $htx->{clock_lbl} = $f->Label(
        -text => '00:00:00',
        -font => $FONT_MD
    )->pack();
    return $f;
}

sub userinfo_frame {
    my $this = shift;
    my $f = $this->Frame(-borderwidth => 1, -relief => 'groove');
    $f->Label(
        -text => 'User info goes here',
        -font => "$FONT_XS bold"
    )->pack();
    $f->Label(
        -text => 'Cashier: ' . $ENV{USER},
        -font => $FONT_SM
    )->pack();
    return $f;
}

sub status_frame {
    my $this = shift;
    my $htx  = $this->{htx};
    my $f    = $this->Frame(-borderwidth => 1, -relief => 'groove');
    $f->Label(
        -text => 'Status info goes here',
        -font => "$FONT_XS bold"
    )->pack();
    my $dbstat = $htx->{dbh} || '---';
    $htx->{stat_db_lbl} = $f->Label(
        -text => "Database: $dbstat",
        -font => $FONT_XS
    )->pack(-anchor => 'w');
    $htx->{stat_rep_lbl} = $f->Label(
        -text => 'Replication: XX',
        -font => $FONT_XS
    )->pack(-anchor => 'w');
    $htx->{stat_lan_lbl} = $f->Label(
        -text => 'LAN: XX',
        -font => $FONT_XS
    )->pack(-anchor => 'w');
    $htx->{stat_net_lbl} = $f->Label(
        -text => 'Internet: XX',
        -font => $FONT_XS
    )->pack(-anchor => 'w');
    return $f;
}

sub _update_current_time {
    my $lbl = shift;
    $lbl->configure(
        -text => strftime("%a %d-%b-%Y %H:%M:%S %Z", localtime(time())));
}

1;
