#!/usr/bin/perl -w
use strict;

use Config::Std;
use Date::Manip;
use Getopt::Long;
use Pod::Usage;
use htx;
use htx::show;
use htx::ticket;
use Term::Emit qw/:all/;

my $opts = {};
GetOptions($opts, "help|h", "config-file|c=s", "verbose|v", "webdb|w",)
    or die "** bad options\n";

# Globals & config
emit "Loading configuration" if $opts->{verbose};
my $htx = {opts => $opts};
read_config $opts->{'config-file'} || $CONFIG_FILE => $htx->{cfg};
emit_ok if $opts->{verbose};

# Database setup
init_db($htx);

# Load shows
my $shows = {};
foreach my $class (qw/REG VIP/) {
    $shows->{$class} = htx::show::availables(
        -htx      => $htx,
        -shoClass => $class,
        -tixPool  => $TIX_POOL_WEB,
    );
}

# Group by dates; get months
my $dates = {};
my $months = {};
foreach my $class (qw/REG VIP/) {
    foreach my $show (@{$shows->{$class}}) {
        $show->{dt} = ParseDateString($show->{shoTime});
        my $ym = UnixDate($show->{dt},"%Y-%m");
        my $ymd = UnixDate($show->{dt},"%Y-%m-%d");
        $dates->{$ymd}->{$class} = $show;
        $months->{$ym}++;
    }
}

foreach my $date (sort keys %$dates) {
    my $rc = $dates->{$date}->{REG}->{count} || 0;
    my $vc = $dates->{$date}->{VIP}->{count} || 0;
    print "$date   $rc   $vc\n";
}

#my $dmb = new Date::Manip::Base;
foreach my $ym (sort keys %$months) {
#
#    my ($y, $m) = split(/\./,$ym);
#    my $last = $dmb->days_in_month($y, $m);
#    my $dow1 = $dmb->day_of_week([$y, $m, 1]);  #1=mon, 7=sun
#    $dow1 %= 7; #now 0=sun, 1=mon
#    print "cal for $ym  (1..$last) starts on $dow1\n";
#
#    my $dom = 0;
#    while ($dom < $last) {
#        print "    ";
#        for my $w (0..6) {
#            $dom++ if $dom || ($w == $dow1);   # start it
#            if (!$dom || ($dom > $last)) {
#                print "   " ;
#            } 
#            else {
#                printf("%2d ", $dom) if $dom;
#            }
#        }
#        print "\n";
#    }

    my $refs = [];
    my $mods = [];
    for my $d (1..31) {
        my $date = sprintf("%s-%2.2d",$ym,$d);
        if ($dates->{$date}) {
            $mods->[$d] = "Open";
            my $rc = $dates->{$date}->{REG}->{count} || 0;
            my $vc = $dates->{$date}->{VIP}->{count} || 0;
            $mods->[$d] .= "<br/>$rc/$vc";
            $refs->[$d] = "http://hauntedmines.org/hmCal?ymd=$date";
        }
    }
    my $table = mkcal($ym, $refs, $mods);
    print $table;

}


exit 0;

sub mkcal {
    my ($ym, $hrefs, $contents) = @_;
    my $html = qq{<table class="calmonth">\n};

    my $dmb = new Date::Manip::Base;
    my ($y, $m) = split(/[\.\-]/,$ym);
    my $last = $dmb->days_in_month($y, $m);
    my $dow1 = $dmb->day_of_week([$y, $m, 1]);  #1=mon, 7=sun
    $dow1 %= 7; # Make sunday be first: now 0=sun, 1=mon, ...

    my $head = $ym; ### TEMP

    $html .= qq{  <tr class="calhead">\n};
    $html .= qq{    <th colspan="7">$head</th>\n};
    $html .= qq{  </tr>\n};

    $html .= qq{  <tr class="caldays">\n};
    $html .= qq{    <th>Sun</th>\n};
    $html .= qq{    <th>Mon</th>\n};
    $html .= qq{    <th>Tue</th>\n};
    $html .= qq{    <th>Wed</th>\n};
    $html .= qq{    <th>Thu</th>\n};
    $html .= qq{    <th>Fri</th>\n};
    $html .= qq{    <th>Sat</th>\n};
    $html .= qq{  </tr>\n};

    my $dom = 0;
    while ($dom < $last) {
        $html .= qq{  <tr class="calweek">\n};
        for my $w (0..6) {
            $dom++ if $dom || ($w == $dow1);   # start it
            $html .= qq{    <td class="calday">};
            $html .= qq{<a href="$hrefs->[$dom]">} if $hrefs->[$dom];
            if (!$dom || ($dom > $last)) {
                $html .= q{&nbsp;};
            } 
            else {
                $html .= qq{<div class="calnum">$dom</div>};
                $html .= $contents->[$dom] || q{};
            }
            $html .= qq{</a>} if $hrefs->[$dom];
            $html .= qq{</td>\n};
        }
        $html .= qq{  </tr>\n};
    }

    $html .= qq{</table>\n};
    return $html;
}


# Initialize the database
sub init_db {
    my $htx   = shift;
    my $opts  = $htx->{opts};
    my $dbloc = $opts->{webdb} ? $htx->{cfg}->{dbweb} : $htx->{cfg}->{db};
    emit "Connecting to database at $dbloc->{host}" if $opts->{verbose};
    my $db = new htx::db;
    $htx->{db} = $db;
    exit emit_error {-reason => $db->error} if $db->error;

    $db->connect($dbloc);
    exit emit_error {-reason => $db->error} if $db->error;

    $db->setup;
    exit emit_error {-reason => $db->error} if $db->error;

    return emit_ok;
}

