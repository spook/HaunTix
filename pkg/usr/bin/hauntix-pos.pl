#!/usr/bin/perl -w
use strict;
use FindBin;
use Config::Std;
use DBI;
use POSIX;
use Tk;
use Tk::ROText;
use utf8;

use lib "$FindBin::RealBin/../lib";
use htx;

# Constants
our $CONFIG_FILE = '../../../etc/opt/hauntix/hauntix.conf'; # later... /etc/opt/hauntix/hauntix.conf

my $COLOR_BG      = "#555533";  # purple-ish
my $COLOR_FG      = "#000000";
my $COLOR_DIM     = "#aaaaaa";
my $COLOR_RED     = "maroon";
my $COLOR_BTN_NOP = "#e3e3e3";  # Unused POS button background
my $COLOR_BTN_PRD = "#c5e3c5";  # Product button background (green-ish)
my $COLOR_BTN_TAX = "#e3dcc5";  # Taxable Product button background (gold-ish)
my $COLOR_BTN_UPG = "#c5c5e3";  # Upgrade button background (blue-ish)
my $COLOR_BTN_DSC = "#e3c5c5";  # Discount button background (red-ish)
my $COLOR_TXT_NOP = "black";    # Ordinary text
my $COLOR_TXT_PRD = "#008000";  # Product text (green-ish)
my $COLOR_TXT_TAX = "#806000";  # Taxable Product text (gold-ish)
my $COLOR_TXT_UPG = "#000080";  # Upgrade text (blue-ish)
my $COLOR_TXT_DSC = "#800000";  # Discount text (red-ish)

my $FONT_XL = "sans-serif 28";  # Standard extra large font
my $FONT_LG = "sans-serif 21";  # Standard large font
my $FONT_BG = "sans-serif 17";  # Standard big font
my $FONT_MD = "sans-serif 12";  # Standard medium font
my $FONT_SM = "sans-serif 9";   # Standard small font
my $FONT_XS = "sans-serif 7";   # Standard extra small font

my $NUMBAR_MODE_QTY = 'Q';      # Quantity mode
my $NUMBAR_MODE_MSG = 'M';      # Message mode
my $NUMBAR_MODE_TOT = 'T';      # Total mode
my $NUMBAR_MODE_CHG = 'C';      # Change mode

my $TRN_PHASE_NEW = 'n';        # New, unstarted transaction
my $TRN_PHASE_OPN = 'o';        # Open transaction - ringing up items
my $TRN_PHASE_PAY = 'p';        # Payment phase of transaction
my $TRN_PHASE_FIN = 'f';        # Completed transaction

# Globals & config
my $htx = {};
read_config $CONFIG_FILE => $htx->{cfg};

# Create & populate the initial window
layout_screen($htx);

# Setup some initial processing
$htx->{mw}->after( 470, sub { connect_db($htx); } );
update_numbar(
    $htx,
    -mode => $NUMBAR_MODE_MSG,
    -text => "Welcome to Hauntix!"
);

# Display the page
MainLoop;
exit 0;

# Layout main screen
sub layout_screen {
    my $htx = shift;
    my $mw = $htx->{mw} = MainWindow->new( -background => "#555533" );

    # Set us fullscreen
    my $sh = $mw->screenheight;
    my $sw = $mw->screenwidth;
    $mw->geometry("${sw}x${sh}+0+0");
    $mw->resizable( 0, 0 );    # Can't change size
    $mw->overrideredirect(1);  # remove all window decorations
    $mw->title("Hauntix Ticketing System")
        ; #not visible, since we turn of window decos, but useful when debugging

    # Main screen portions
    $htx->{head_f}
        = $mw->Frame( -borderwidth => 3, -relief => 'ridge' )->form(
        -left   => '%0',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%10'
        );
    $htx->{body_f} = $mw->Frame(
        -borderwidth => 3,
        -relief      => 'ridge',
        -background  => "#553355"
        )->form(
        -left   => '%0',
        -right  => '%100',
        -top    => '%10',
        -bottom => '%93'
        );
    $htx->{foot_f}
        = $mw->Frame( -borderwidth => 3, -relief => 'ridge' )->form(
        -left   => '%69',
        -right  => '%100',
        -top    => '%93',
        -bottom => '%100'
        );

    # Other components
    layout_head($htx);
    layout_body($htx);
    layout_foot($htx);
}

sub layout_head {
    my $htx  = shift;
    my $mw   = $htx->{mw};
    my $head = $htx->{head_f}
        = $mw->Frame( -borderwidth => 3, -relief => 'ridge' )->form(
        -left   => '%0',
        -top    => '%0',
        -right  => '%100',
        -bottom => '%10'
        );
    my $lf = $htx->{head_left_f}
        = $head->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%00',
        -right  => '%25',
        -top    => '%1',
        -bottom => '%99'
        );
    my $mf = $htx->{head_mid_f}
        = $head->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%25',
        -right  => '%75',
        -top    => '%1',
        -bottom => '%99'
        );
    my $rf = $htx->{head_right_f}
        = $head->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%75',
        -right  => '%100',
        -top    => '%1',
        -bottom => '%99'
        );
    layout_head_userinfo($htx);
    layout_head_title($htx);
    layout_head_stat($htx);
}

sub layout_head_title {
    my $htx = shift;
    my $f   = $htx->{head_mid_f};
    $f->Label(
        -text => 'Hauntix Ticketing System',
        -font => "$FONT_LG bold"
    )->pack();

    # Setup time clock
    my $clock = $f->Label(
        -text => '00:00:00',
        -font => $FONT_MD
    )->pack();
    $f->repeat( 1000, sub { update_current_time($clock) } );
}

sub layout_head_userinfo {
    my $htx = shift;
    my $f   = $htx->{head_left_f};
    $f->Label(
        -text => 'User info goes here',
        -font => "$FONT_XS bold"
    )->pack();
}

sub layout_head_stat {
    my $htx = shift;
    my $f   = $htx->{head_right_f};
    $f->Label(
        -text => 'Status info goes here',
        -font => "$FONT_XS bold"
    )->pack();
    my $dbstat = $htx->{dbh} || '---';
    $htx->{stat_db_lbl} = $f->Label(
        -text => "Database: $dbstat",
        -font => $FONT_SM
    )->pack( -anchor => 'w' );
    $htx->{stat_rep_lbl} = $f->Label(
        -text => 'Replication: XX',
        -font => $FONT_SM
    )->pack( -anchor => 'w' );
    $htx->{stat_lan_lbl} = $f->Label(
        -text => 'LAN: XX',
        -font => $FONT_SM
    )->pack( -anchor => 'w' );
    $htx->{stat_net_lbl} = $f->Label(
        -text => 'Internet: XX',
        -font => $FONT_SM
    )->pack( -anchor => 'w' );
}

sub layout_body {
    my $htx = shift;

    layout_body_numbar($htx);
    layout_body_keypad($htx);
    layout_body_items($htx);
    layout_body_tally($htx);
    layout_body_take($htx);
}

sub layout_body_numbar {
    my $htx = shift;
    my $f   = $htx->{body_f};
    my $nbf = $htx->{numbar_f}
        = $f->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%0',
        -right  => '%19',
        -top    => '%1',
        -bottom => '%16'
        );

    $htx->{numbar_lbl}
        = $nbf->Label( -text => '0', -font => $FONT_XL, -wraplength => 220 )
        ->pack(
        -padx   => 5,
        -side   => 'bottom',
        -anchor => 'se',
        -expand => 1
        );

    $htx->{numbar_mode} = $NUMBAR_MODE_QTY;
    $htx->{numbar_qty}  = $nbf->Label(
        -text       => 'Quantity',
        -font       => $FONT_SM,
        -foreground => $COLOR_FG
    )->pack( -padx => 5, -side => 'left', -anchor => 'nw', -expand => 1 );
    $htx->{numbar_msg} = $nbf->Label(
        -text       => 'Msg',
        -font       => $FONT_SM,
        -foreground => $COLOR_DIM
    )->pack( -padx => 5, -side => 'left', -anchor => 'n', -expand => 1 );
    $htx->{numbar_tot} = $nbf->Label(
        -text       => 'Total',
        -font       => $FONT_SM,
        -foreground => $COLOR_DIM
    )->pack( -padx => 5, -side => 'left', -anchor => 'n', -expand => 1 );
    $htx->{numbar_chg} = $nbf->Label(
        -text       => 'Chg',
        -font       => $FONT_SM,
        -foreground => $COLOR_DIM
    )->pack( -padx => 5, -side => 'left', -anchor => 'ne', -expand => 1 );
}

sub layout_body_keypad {
    my $htx = shift;
    my $f   = $htx->{body_f};
    my $k   = $f->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%0',
        -right  => '%19',
        -top    => '%17',
        -bottom => '%60'
    );

    my $i = 0;
    foreach my $n (qw{7 8 9 4 5 6 1 2 3 0 . C}) {
        $k->Button(
            -text    => $n,
            -font    => $FONT_XL,
            -command => sub {
                update_numbar(
                    $htx,
                    -mode   => $NUMBAR_MODE_QTY,
                    -append => $n
                );
            }
            )->grid(
            -row    => int( $i / 3 ),
            -column => $i % 3,
            -sticky => 'nsew'
            );
        ++$i;
    }

    # Keypad bindings too
    foreach my $key ( 0 .. 9 ) {
        $htx->{mw}->bind(
            "<Key-$key>" => sub {
                update_numbar(
                    $htx,
                    -mode   => $NUMBAR_MODE_QTY,
                    -append => $key
                );
            }
        );
        $htx->{mw}->bind(
            "<KP_$key>" => sub {
                update_numbar(
                    $htx,
                    -mode   => $NUMBAR_MODE_QTY,
                    -append => $key
                );
            }
        );
    }
    $htx->{mw}->bind(
        "<period>" => sub {
            update_numbar( $htx, -mode => $NUMBAR_MODE_QTY, -append => q{.} );
        }
    );
    $htx->{mw}->bind(
        "<KP_Decimal>" => sub {
            update_numbar( $htx, -mode => $NUMBAR_MODE_QTY, -append => q{.} );
        }
    );
}

sub layout_body_take {
    my $htx = shift;
    my $f   = $htx->{body_f};
    my $g   = $htx->{take_f} = $f->Frame(
        -borderwidth => 1,
        -relief      => 'groove'
        )->form(
        -left   => '%0',
        -right  => '%68',
        -top    => '%61',
        -bottom => '%99'
        );

    # J-frame is for check or cc detail info
    my $j = $htx->{take_j} = $g->Frame(
        -borderwidth => 1,
        -relief      => 'ridge'
        )->form(
        -left   => '301',
        -right  => '%99',
        -top    => '%0',
        -bottom => '180'
        );

    # K-frame is for the 3-C (cash, check ,cc) buttons
    my $k = $htx->{take_k} = $g->Frame(
        -borderwidth => 1,
        -relief      => 'ridge'
        )->form(
        -left   => '%0',
        -right  => '300',
        -top    => '%0',
        -bottom => '180'
        );

    $k->Label(
        -text => "Enter amount tended and press payment type.\n"
            . "For exact amount, just press payment type.",
##-wraplength => 190,
        -font => $FONT_SM
        )->form(
        -left   => '%1',
        -right  => '%99',
        -top    => '%1',
        -bottom => '%24'
        );
    $k->Button(
        -text    => 'Cash',
        -font    => $FONT_BG,
        -command => sub { process_cash($htx); }
        )->form(
        -left   => '%1',
        -right  => '%33',
        -top    => '%25',
        -bottom => '%49'
        );
    $k->Button(
        -text    => 'Check',
        -font    => $FONT_BG,
        -command => sub { process_check($htx); }
        )->form(
        -left   => '%34',
        -right  => '%66',
        -top    => '%25',
        -bottom => '%49'
        );
    $k->Button(
        -text    => 'CC',
        -font    => $FONT_BG,
        -command => sub { process_cc($htx); }
        )->form(
        -left   => '%67',
        -right  => '%99',
        -top    => '%25',
        -bottom => '%49'
        );
    $k->Button(
        -text    => '$20',
        -font    => $FONT_BG,
        -command => sub { process_cash( $htx, 2000 ); }
        )->form(
        -left   => '%1',
        -right  => '%33',
        -top    => '%50',
        -bottom => '%74'
        );
    $k->Button(
        -text    => '$50',
        -font    => $FONT_BG,
        -command => sub { process_cash( $htx, 5000 ); }
        )->form(
        -left   => '%34',
        -right  => '%66',
        -top    => '%50',
        -bottom => '%74'
        );
    $k->Button(
        -text    => '$100',
        -font    => $FONT_BG,
        -command => sub { process_cash( $htx, 10000 ); }
        )->form(
        -left   => '%67',
        -right  => '%99',
        -top    => '%50',
        -bottom => '%74'
        );
    $k->Button(
        -text    => 'Cancel',
        -font    => $FONT_BG,
        -command => sub { process_nosale($htx); }
        )->form(
        -left   => '%1',
        -right  => '%49',
        -top    => '%75',
        -bottom => '%99'
        );
    $k->Button(
        -text => 'New Sale',
        -font => $FONT_BG,
        ##-command => sub {process_nosale($htx);}
        )->form(
        -left   => '%50',
        -right  => '%99',
        -top    => '%75',
        -bottom => '%99'
        );

}

sub layout_body_items {
    my $htx = shift;
    my $f   = $htx->{body_f};

    # Nuke it if already there
    $htx->{body_items_f}->destroy()
        if $htx->{body_items_f} && Tk::Exists( $htx->{body_items_f} );

    # Frame for the products & discounts (items) area
    my $k = $htx->{body_items_f}
        = $f->Frame( -borderwidth => 1, -relief => 'groove' )->form(
        -left   => '%20',
        -right  => '%68',
        -top    => '%1',
        -bottom => '%60'
        );

    # Is the database ready?
    my $dbh = $htx->{dbh};
    if ( !$dbh ) {
        $k->Label(
            -text =>
                "Waiting on database (database unavailable).\nCannot lookup products and discounts yet.",
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }

    # Products
    my $icnt   = 0;
    my %itmpos = ();
    my $sth
        = $dbh->prepare(
        "SELECT prdName,prdCost,prdIsTaxable,prdIsTicket,prdScreenPosition FROM products;"
        );
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement preparation error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    $sth->execute();
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement execution error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    while ( my $h = $sth->fetchrow_hashref() ) {
        $htx->{items}->{ $h->{prdName} } = {
            itmName           => $h->{prdName},
            itmCost           => $h->{prdCost},
            itmScreenPosition => $h->{prdScreenPosition},
            itmIsTaxable      => $h->{prdIsTaxable},
            itmIsTicket       => $h->{prdIsTicket},
            itmType           => "prd"
        };
        $itmpos{ $h->{prdScreenPosition} } = $h->{prdName};
        ++$icnt;
    }

    # Upgrades
    $sth = $dbh->prepare(
        "SELECT upgName,upgCost,upgScreenPosition FROM upgrades;");
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement preparation error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    $sth->execute();
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement execution error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    while ( my $h = $sth->fetchrow_hashref() ) {
        my $cost = $h->{upgCost};
        if ( !defined $cost ) {

            # TODO: Lookup old and new product costs
            $cost = 1;    #*** TEMPORARY, set cost to 1 cent
        }
        $htx->{items}->{ $h->{upgName} } = {
            itmName           => $h->{upgName},
            itmCost           => $cost,
            itmScreenPosition => $h->{upgScreenPosition},
            itmType           => "upg"
        };
        $itmpos{ $h->{upgScreenPosition} } = $h->{upgName}
            if defined $h->{upgScreenPosition};
        ++$icnt;
    }

    # Discounts
    $sth = $dbh->prepare(
        "SELECT dscName,dscAmount,dscScreenPosition FROM discounts;");
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement preparation error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    $sth->execute();
    if ( $sth->err() ) {
        $k->Label(
            -text       => "SQL statement execution error.\n" . $sth->err(),
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }
    while ( my $h = $sth->fetchrow_hashref() ) {
        $htx->{items}->{ $h->{dscName} } = {
            itmName           => $h->{dscName},
            itmCost           => -$h->{dscAmount},
            itmScreenPosition => $h->{dscScreenPosition},
            itmType           => "dsc"
        };
        $itmpos{ $h->{dscScreenPosition} } = $h->{dscName}
            if defined $h->{dscScreenPosition};
        ++$icnt;
    }

    # Do we have any buttons to show?
    if ( !$icnt ) {
        $k->Label(
            -text =>
                "No products or discounts in database\nare defined and set visible!",
            -foreground => 'maroon'
        )->pack( -expand => 1, -fill => 'both' );
        $k->after( 3000, sub { layout_body_items($htx); } ); # try again later
        return 0;
    }

    # Display the buttons
    my $cols   = 4;
    my $rows   = 6;
    my $colwid = int( 100 / $cols );
    my $rowwid = int( 100 / $rows );
    for my $i ( 0 .. ( $rows * $cols - 1 ) ) {
        my $btntext     = q{};
        my $state       = 'disabled';
        my $background  = $COLOR_BTN_NOP;
        my $borderwidth = 1;
        my @btncmd      = ();
        if ( exists $itmpos{$i} ) {
            my $itmnam = $itmpos{$i};
            $btntext     = $itmnam;
            $state       = 'normal';
            $borderwidth = 3;
            @btncmd = ( -command => sub { process_item( $htx, $itmnam ); } );
            $background
                = ( ( $htx->{items}->{$itmnam}->{itmType} eq 'prd' )
                    && !$htx->{items}->{$itmnam}->{itmIsTaxable} )
                ? $COLOR_BTN_PRD
                : ( ( $htx->{items}->{$itmnam}->{itmType} eq 'prd' )
                    && $htx->{items}->{$itmnam}->{itmIsTaxable} )
                ? $COLOR_BTN_TAX
                : ( $htx->{items}->{$itmnam}->{itmType} eq 'upg' )
                ? $COLOR_BTN_UPG
                : ( $htx->{items}->{$itmnam}->{itmType} eq 'dsc' )
                ? $COLOR_BTN_DSC
                : $COLOR_BTN_NOP;
        }
        my $wantrow = int( $i / $cols );
        my $wantcol = $i % $cols;
        my ( $l, $r )
            = ( $wantcol * $colwid, ( $wantcol + 1 ) * $colwid - 1 );
        my ( $t, $b )
            = ( $wantrow * $rowwid, ( $wantrow + 1 ) * $rowwid - 1 );
        $k->Button(
            -text        => $btntext,
            -font        => $FONT_MD,
            -state       => $state,
            -background  => $background,
            -borderwidth => $borderwidth,
            -wraplength  => 110,
            @btncmd
            )->form(
            -left   => [ "%" . $l, 2 ],
            -right  => [ "%" . $r, 2 ],
            -top    => [ "%" . $t, 9 ],
            -bottom => [ "%" . $b, 9 ]
            );
    }
}

sub layout_body_tally {
    my $htx = shift;
    my $f   = $htx->{body_f};
    my $k   = $htx->{tally_f} = $f->Frame(
        -borderwidth => 1,
        -relief      => 'groove'
        )->form(
        -left   => '%69',
        -right  => '%100',
        -top    => '%1',
        -bottom => '%99'
        );
    $htx->{tally_g} = $k->Label(
        -text => "Ready.\nScan tickets or select products.",
        -font => $FONT_MD
    )->pack( -anchor => 'center' );
}

sub layout_foot {
    my $htx  = shift;
    my $mw   = $htx->{mw};
    my $foot = $htx->{foot_f};

    $foot->Button(
        -text    => 'Quit',
        -command => sub {exit},
    )->pack( -side => 'bottom' );
}

# Cleanup sub args
sub cleanup_args {
    my %args  = @_;
    my %clean = ();
    foreach my $k ( keys %args ) {
        my $ck = lc $k;
        $ck =~ s/^\s*-//;
        $clean{$ck} = $args{$k};
    }
    return %clean;
}

# Put commas every three digits, watching for decimal point too
sub commify {
    my $a = shift;
    $a = reverse $a;
    $a =~ s/(\d{3})(?=\d)(?!\d*\.)/$1,/g;
    $a = reverse $a;
    return $a;
}

# Connect to database
sub connect_db {
    my $htx = shift;

    my $driver = $htx->{cfg}->{db}->{drvr} || "mysql";
    my $db     = $htx->{cfg}->{db}->{name} || "Hauntix";
    my $host   = $htx->{cfg}->{db}->{host} || "localhost";
    my $port   = $htx->{cfg}->{db}->{port} || 3306;
    my $user   = $htx->{cfg}->{db}->{user} || "hauntix";
    my $pass   = $htx->{cfg}->{db}->{pass} || "Scary!";
    my $dsn    = "dbi:$driver:database=$db;host=$host;port=$port";
###    $mf->Label(-text=>"Connecting to database <$db> on <$host:$port>...")->pack;
    my $dbh = $htx->{dbh} = DBI->connect( $dsn, $user, $pass,
        { RaiseError => 1, AutoCommit => 1 } );
###    $mf->Label(-text=>"Connected, handle=$dbh")->pack;
    my $dbstat = $htx->{dbh} || '---';
    $htx->{stat_db_lbl}->configure(
        -text       => "Database: $dbstat",
        -foreground => 'dark green'
    );
}

# Are we done with the payment phase (ie, done with the transaction)?
sub done_with_transaction {
    my $htx = shift;
    if ( $htx->{current_transaction}->{change} >= 0 ) {

        # We're done
        $htx->{current_transaction}->{phase} = $TRN_PHASE_FIN;

 # disable appropriate buttons (do as part of sub change_transaction_phase()?)

        # Write the transaction & sales record

        # Issue the receipt

        # Setup auto-new-sale timer...
    }
    else {

        # Need more payment still
        $htx->{current_transaction}->{phase} = $TRN_PHASE_PAY;
    }
}

#
# Return a new transaction record
#
sub new_transaction {
    return {
        trnCashAmount  => 0,
        trnCheckAmount => 0,
        trnCCAmount    => 0,
        taxAmount      => 0,
        total          => 0,
        change         => 0,
        items          => [],
        phase          => $TRN_PHASE_NEW
    };
}

#
# Accept cash - sale is completed when balance goes to zero (or change must be given)
#
sub process_cash {
    my ( $htx, $amt ) = @_;    # Amount is an int, unit:cents

    # If no amount given, then read from numbar
### TODO:  If numbar is in Total mode, and no amount is given, then take that as the cash amount
    if ( !$amt ) {
        my $lbl = $htx->{numbar_lbl};
        my $val = $lbl->cget( -text );
        $val =~ s/^\$//;
        $amt = int( $val * 100 )
            if $val && $val =~ m/^\d+(\.\d*)?$/;
    }

    # Legit amount?
    return unless $amt =~ m/^\d+$/;

    # Add the cash we're given
    $htx->{current_transaction}->{trnCashAmount} += $amt;

    # Update things
    $htx->{current_transaction}->{phase}
        = update_tally($htx);    # btw, this updates the change
    update_numbar(
        $htx,
        -mode => $NUMBAR_MODE_CHG,
        -text => $htx->{current_transaction}->{change} / 100.0
    );

    # Done with transaction?
    done_with_transaction($htx);
}

#
# Process Credit Cards
#
sub process_cc {
}

#
# Accept cash - sale is completed when balance goes to zero (or change must be given)
#
sub process_check {
    my ( $htx, $amt ) = @_;    # Amount is an int, unit:cents

    # If no amount given, then read from numbar
    if ( !$amt ) {
### TODO: ... if numbar is in Qty mode
        my $lbl = $htx->{numbar_lbl};
        my $val = $lbl->cget( -text );
        $val =~ s/^\$//;
        $amt = int( $val * 100 )
            if $val && $val =~ m/^\d+(\.\d*)?$/;
    }
### TODO:  If numbar is in Total mode, and no amount is given, then take that as the check amount

    # Legit amount?
    return unless $amt =~ m/^\d+$/;

    # Add the cash we're given
    $htx->{current_transaction}->{trnCheckAmount} += $amt;

    # Update things
    # Update display elements
    update_tally($htx);    # btw, this updates the change
    update_numbar(
        $htx,
        -mode => $NUMBAR_MODE_CHG,
        -text => $htx->{current_transaction}->{change} / 100.0
    );

    # Done with transaction?
    done_with_transaction($htx);
}

#
# Builds up the transaction and sales records,
#  as items (products, discounts, upgrades) are rung-up.
#
sub process_item {
    my ( $htx, $itmName ) = @_;

    # Get quantity multiplier
    my $qty = 1;
    my $lbl = $htx->{numbar_lbl};
    my $val = $lbl->cget( -text );
    $qty = $val
        if $val && $val =~ m/^\d+$/;

    # Lookup this item      TODO: verify it's found
    my $typ     = $htx->{items}->{$itmName}->{itmType};
    my $percost = $htx->{items}->{$itmName}->{itmCost};
    my $taxable = $htx->{items}->{$itmName}->{itmIsTaxable} || 0;

    # Make new transaction record if needed
    $htx->{current_transaction} = new_transaction()
        if !$htx->{current_transaction};
    $htx->{current_transaction}->{phase} = $TRN_PHASE_OPN;  # Open transaction

    # Create or update the sale item record
    my $this_item = undef;
    my $items     = $htx->{current_transaction}->{items};    #array ref
    foreach my $item (@$items) {
        if (   $item->{itmName} eq $itmName
            && $item->{itmCost} == $percost )
        {
            $this_item = $item;
            last;
        }
    }
    if ($this_item) {

        # Update quantity
        $this_item->{itmQuantity} += $qty;
    }
    else {

        # Add it to the list
        $this_item = {
            itmType      => $typ,
            itmQuantity  => $qty,
            itmName      => $itmName,
            itmCost      => $percost,
            itmIsTaxable => $taxable
        };
        push @$items, $this_item;
    }

    # Update display elements
    update_tally($htx);    # btw, this updates the total
    update_numbar(
        $htx,
        -mode => $NUMBAR_MODE_TOT,
        -text => $htx->{current_transaction}->{total} / 100.0
    );
}

sub process_nosale {
    my $htx = shift;

    ### TODO: Should we write a trn record indicating the transaction was cancelled?
    ###  Would be useful for security - ie, incase tellers are taking cash and voiding sales.
    $htx->{current_transaction} = new_transaction();
    update_tally($htx);    # btw, this updates the total
    update_numbar(
        $htx,
        -mode => $NUMBAR_MODE_QTY,
        -text => q{0}
    );
}

sub update_current_time {
    my $lbl = shift;
    $lbl->configure(
        -text => strftime( "%a %d-%b-%Y %H:%M:%S %Z", localtime( time() ) ) );
}

# Update the number bar contents, mode, etc
#   -append => 'string to append'
#   -text => 'new text to use'
#   -mode => display mode
sub update_numbar {
    my ( $htx, %args ) = @_;
    %args = cleanup_args(%args);
    my $lbl = $htx->{numbar_lbl};
    my $val = exists $args{text} ? $args{text} : $lbl->cget( -text );

    # Changing display mode?f
    if ( $args{mode} && ( $args{mode} ne $htx->{numbar_mode} ) ) {
        $val = q{}
            if exists
                $args{append}; # When switching into append, clear the display first
        $htx->{numbar_mode} = $args{mode};
    }

    # Appending?
    if ( exists $args{append} ) {
        my $key = $args{append};
        $val .= $key if $key =~ m/^\d+$/;
        $val .= '.' if $key eq '.' && $val !~ m/\./;
        $val = q{} if $key eq 'C';
    }

    # Cleanup the number or text, set indicators, etc
    if ( $htx->{numbar_mode} eq $NUMBAR_MODE_QTY ) {

        # Quantity Mode
        $htx->{numbar_qty}->configure( -foreground => $COLOR_FG );
        $htx->{numbar_msg}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_tot}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_chg}->configure( -foreground => $COLOR_DIM );
        $val =~ s{^0}{};
        $val =~ s{^\.}{0.};
        $val = "0" if $val eq q{};
        ###   $val = commify($val);
        $lbl->configure(
            -foreground => $COLOR_FG,
            -font       => $FONT_XL,
            -text       => $val
        );
    }
    elsif ( $htx->{numbar_mode} eq $NUMBAR_MODE_MSG ) {

        # Message Mode
        $htx->{numbar_qty}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_msg}->configure( -foreground => $COLOR_FG );
        $htx->{numbar_tot}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_chg}->configure( -foreground => $COLOR_DIM );
        $lbl->configure( -foreground => $COLOR_RED, -font => $FONT_MD );
        $lbl->configure( -text => $val );
    }
    elsif ( $htx->{numbar_mode} eq $NUMBAR_MODE_TOT ) {

        # Total/Cash Mode
        $htx->{numbar_qty}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_msg}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_tot}->configure( -foreground => $COLOR_FG );
        $htx->{numbar_chg}->configure( -foreground => $COLOR_DIM );

        $val = q{$} . sprintf( '%4.2f', $val );
        ###   $val = commify($val);
        $lbl->configure(
            -foreground => $COLOR_FG,
            -font       => $FONT_XL,
            -text       => $val
        );
    }
    elsif ( $htx->{numbar_mode} eq $NUMBAR_MODE_CHG ) {

        # Change Mode
        $htx->{numbar_qty}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_msg}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_tot}->configure( -foreground => $COLOR_DIM );
        $htx->{numbar_chg}->configure( -foreground => $COLOR_FG );

        if ( $val < 0 ) {
            $val = "Need\n\$" . sprintf( '%4.2f', -$val );
        }
        else {
            $val = q{$} . sprintf( '%4.2f', $val )
                if $val !~ m{^\$};    # add leading currency symbol
        }
###   $val = commify($val);
        $lbl->configure(
            -foreground => $COLOR_RED,
            -font       => $FONT_XL,
            -text       => $val
        );
    }
    else {

        # Something's amiss!
        $htx->{numbar_qty}->configure( -foreground => $COLOR_RED );
        $htx->{numbar_msg}->configure( -foreground => $COLOR_RED );
        $htx->{numbar_tot}->configure( -foreground => $COLOR_RED );
        $htx->{numbar_lbl}->configure(
            -foreground => $COLOR_RED,
            -font       => $FONT_LG,
            -text       => "Internal Error!"
        );
    }
}

sub update_statii {
    my $htx = shift;
    ### TODO
}

sub update_tally {
    my $htx = shift;
    my $g   = $htx->{tally_g};

    # Nuke it and re-create if already there
    $htx->{tally_g}->destroy()
        if $htx->{tally_g} && Tk::Exists( $htx->{tally_g} );
    $g = $htx->{tally_g}
        = $htx->{tally_f}->Frame()->pack( -fill => 'both', -expand => 1 );

    # Any sale rung up?
    if ( !$htx->{current_transaction}
        || ( $htx->{current_transaction}->{phase} eq $TRN_PHASE_NEW ) )
    {
        $g->Label(
            -text => "Ready.\nScan tickets or select products.",
            -font => $FONT_MD
        )->pack( -anchor => 'center' );
        return;
    }

    # Tally heading - TODO
    $g->Label( -text => "Transaction #12345", -font => $FONT_SM )
        ->pack( -anchor => 'center' );

    # Show products first
    foreach my $item ( @{ $htx->{current_transaction}->{items} } ) {
        next unless $item->{itmType} eq 'prd';
        update_tally_line( $htx, $g, $item );
    }

    # Then show upgrades
    foreach my $item ( @{ $htx->{current_transaction}->{items} } ) {
        next unless $item->{itmType} eq 'upg';
        update_tally_line( $htx, $g, $item );
    }

    # Lastly, show discounts
    foreach my $item ( @{ $htx->{current_transaction}->{items} } ) {
        next unless $item->{itmType} eq 'dsc';
        update_tally_line( $htx, $g, $item );
    }

### TODO:  "Apply To All" comps (discounts) should go after the subtotal line

    # Now the totals
    $htx->{current_transaction}->{total} = update_tally_totals( $htx, $g );

    # Money tended and change
    update_tally_change( $htx, $g );
}

sub update_tally_line {
    my ( $htx, $f, $item ) = @_;
    my $iline = $f->Frame( -height => 28 )->pack( -fill => 'x' );

    my $fg
        = ( $item->{itmType} eq 'prd' )
        && !$item->{itmIsTaxable} ? $COLOR_TXT_PRD
        : ( $item->{itmType} eq 'prd' )
        && $item->{itmIsTaxable} ? $COLOR_TXT_TAX
        : $item->{itmType} eq 'upg' ? $COLOR_TXT_UPG
        : $item->{itmType} eq 'dsc' ? $COLOR_TXT_DSC
        :                             $COLOR_TXT_NOP;

    my $qty    = $item->{itmQuantity};
    my $nam    = $item->{itmName};
    my $per    = $item->{itmCost};
    my $tot    = $per * $qty;
    my $perstr = q{$} . sprintf( '%4.2f', $per / 100.0 );
    $perstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
    my $totstr = q{$} . sprintf( '%4.2f', $tot / 100.0 );
    $totstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
    my $taxstr = $item->{itmIsTaxable} ? q{TX} : q{};

    # TODO if $qty > 999 || length($totstr) > 9 ... use two-line format
    # One-line format
    $iline->Label(
        -text       => $qty,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%0',
        -right  => '%11',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $nam,
        -font       => $FONT_SM,
        -anchor     => 'w',
        -foreground => $fg
        )->form(
        -left   => '%11',
        -right  => '%55',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $perstr,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%55',
        -right  => '%75',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $totstr,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%76',
        -right  => '%98',
        -top    => '%0',
        -bottom => '%100'
        );

    $iline->Label(
        -text       => $taxstr,
        -font       => $FONT_SM,
        -anchor     => 'e',
        -foreground => $fg
        )->form(
        -left   => '%98',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );
}

sub update_tally_totals {
    my ( $htx, $f ) = @_;

    # Add 'em up
    my $prdcount = 0;
    my $upgcount = 0;
    my $dsccount = 0;
    my $subtotal = 0;
    my $taxtotal = 0;
    foreach my $item ( @{ $htx->{current_transaction}->{items} } ) {
        $prdcount += $item->{itmQuantity} if $item->{itmType} eq 'prd';
        $upgcount += $item->{itmQuantity} if $item->{itmType} eq 'upg';
        $dsccount += $item->{itmQuantity} if $item->{itmType} eq 'dsc';
        $subtotal += $item->{itmQuantity} * $item->{itmCost};
        $taxtotal += $item->{itmQuantity} * $item->{itmCost}
            if $item->{itmIsTaxable};
    }

    # Divider line
    my $dline = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    $dline->Label( -text => q{-} x 40, -font => $FONT_SM, -anchor => 'e' )
        ->form(
        -left   => '%50',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );

    # Subtotal
    my $sline = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    $sline->Label( -text => "Subtotal", -font => $FONT_SM, -anchor => 'e' )
        ->form(
        -left   => '%40',
        -right  => '%70',
        -top    => '%0',
        -bottom => '%100'
        );
    my $sstr = q{$} . sprintf( '%4.2f', $subtotal / 100.0 );
    $sstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
    $sline->Label( -text => $sstr, -font => $FONT_SM, -anchor => 'e' )->form(
        -left   => '%71',
        -right  => '%98',
        -top    => '%0',
        -bottom => '%100'
    );

    # Tax
    my $taxrate = 0.074
        ; ### TODO - Get this from a constant somewhere, only applies to certain items too
    my $tax     = int( $taxtotal * $taxrate + 0.5 );                  # Cents
    my $ratestr = sprintf( '%4.2f', $taxrate * 100.0 ) . q{%};
    my $xline   = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    $xline->Label(
        -text   => "$ratestr Tax",
        -font   => $FONT_SM,
        -anchor => 'e'
        )->form(
        -left   => '%40',
        -right  => '%70',
        -top    => '%0',
        -bottom => '%100'
        );
    my $xstr = q{$} . sprintf( '%4.2f', $tax / 100.0 );
    $xstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
    $xline->Label( -text => $xstr, -font => $FONT_SM, -anchor => 'e' )->form(
        -left   => '%71',
        -right  => '%98',
        -top    => '%0',
        -bottom => '%100'
    );

    # Total
    my $total = $subtotal + $tax;
    my $tline = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    $tline->Label(
        -text   => "Total",
        -font   => "$FONT_SM bold",
        -anchor => 'e'
        )->form(
        -left   => '%40',
        -right  => '%70',
        -top    => '%0',
        -bottom => '%100'
        );
    my $tstr = q{$} . sprintf( '%4.2f', $total / 100.0 );
    $tstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
    $tline->Label( -text => $tstr, -font => "$FONT_SM bold", -anchor => 'e' )
        ->form(
        -left   => '%71',
        -right  => '%98',
        -top    => '%0',
        -bottom => '%100'
        );

    # Summary line - at bottom
    my $cline
        = $f->Frame( -height => 35 )->pack( -side => 'bottom', -fill => 'x' );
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

    # Done
    return $total;
}

sub update_tally_change {
    my ( $htx, $f ) = @_;

    # Any money given yet?
    return
        if !$htx->{current_transaction}->{trnCashAmount}
            && !$htx->{current_transaction}->{trnCheckAmount}
            && !$htx->{current_transaction}->{trnCheckAmount};

    # Divider line
    my $dline = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    $dline->Label( -text => q{-} x 40, -font => $FONT_SM, -anchor => 'e' )
        ->form(
        -left   => '%50',
        -right  => '%100',
        -top    => '%0',
        -bottom => '%100'
        );

    # Cash
    if ( $htx->{current_transaction}->{trnCashAmount} ) {
        my $line = $f->Frame( -height => 28 )->pack( -fill => 'x' );
        $line->Label(
            -text   => "Paid Cash",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%40',
            -right  => '%70',
            -top    => '%0',
            -bottom => '%100'
            );
        my $cstr = q{$}
            . sprintf( '%4.2f',
            $htx->{current_transaction}->{trnCashAmount} / 100.0 );
        $cstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
        $line->Label( -text => $cstr, -font => $FONT_SM, -anchor => 'e' )
            ->form(
            -left   => '%71',
            -right  => '%98',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # Check
    if ( $htx->{current_transaction}->{trnCheckAmount} ) {
        my $line = $f->Frame( -height => 28 )->pack( -fill => 'x' );
        my $cinfo = $htx->{current_transaction}->{trnCheckInfo} || q{};
        $line->Label(
            -text   => "Paid Check $cinfo",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%40',
            -right  => '%70',
            -top    => '%0',
            -bottom => '%100'
            );
        my $cstr = q{$}
            . sprintf( '%4.2f',
            $htx->{current_transaction}->{trnCheckAmount} / 100.0 );
        $cstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
        $line->Label( -text => $cstr, -font => $FONT_SM, -anchor => 'e' )
            ->form(
            -left   => '%71',
            -right  => '%98',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # CC
    if ( $htx->{current_transaction}->{trnCCAmount} ) {
        my $line = $f->Frame( -height => 28 )->pack( -fill => 'x' );
        my $cinfo = $htx->{current_transaction}->{trnCCInfo} || q{};
        $line->Label(
            -text   => "Paid CC $cinfo",
            -font   => $FONT_SM,
            -anchor => 'e'
            )->form(
            -left   => '%40',
            -right  => '%70',
            -top    => '%0',
            -bottom => '%100'
            );
        my $cstr = q{$}
            . sprintf( '%4.2f',
            $htx->{current_transaction}->{trnCCAmount} / 100.0 );
        $cstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
        $line->Label( -text => $cstr, -font => $FONT_SM, -anchor => 'e' )
            ->form(
            -left   => '%71',
            -right  => '%98',
            -top    => '%0',
            -bottom => '%100'
            );
    }

    # Change due
    my $change
        = $htx->{current_transaction}->{trnCashAmount}
        + $htx->{current_transaction}->{trnCheckAmount}
        + $htx->{current_transaction}->{trnCCAmount}
        - $htx->{current_transaction}->{total};
    $htx->{current_transaction}->{change} = $change;

    # Show the balance due or change
    my $line = $f->Frame( -height => 28 )->pack( -fill => 'x' );
    if ( $change >= 0 ) {

        # Change due
        $line->Label( -text => "Change", -font => $FONT_SM, -anchor => 'e' )
            ->form(
            -left   => '%40',
            -right  => '%70',
            -top    => '%0',
            -bottom => '%100'
            );
        my $cstr = q{$} . sprintf( '%4.2f', $change / 100.0 );
        $cstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
        $line->Label( -text => $cstr, -font => $FONT_SM, -anchor => 'e' )
            ->form(
            -left   => '%71',
            -right  => '%98',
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
            -left   => '%40',
            -right  => '%70',
            -top    => '%0',
            -bottom => '%100'
            );
        my $cstr = q{$} . sprintf( '%4.2f', -$change / 100.0 );
        $cstr =~ s{\$\-}{\x{2212}\$};    # Put a "real" minus sign in front
        $line->Label(
            -text       => $cstr,
            -font       => $FONT_SM,
            -anchor     => 'e',
            -foreground => $COLOR_RED
            )->form(
            -left   => '%71',
            -right  => '%98',
            -top    => '%0',
            -bottom => '%100'
            );
    }
}
