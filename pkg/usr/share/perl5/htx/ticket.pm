#=============================================================================
#
# Hauntix Point of Sale - Ticket Object
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;

package htx::ticket;
    require Exporter;
    our @ISA    = qw(Exporter);
    our @EXPORT = qw($TIX_STATE_IDLE
        $TIX_STATE_HELD
        $TIX_STATE_SOLD
        $TIX_STATE_USED
        $TIX_STATE_VOID
    );
    sub mkcode;
    use htx;
    use htx::pos_db;
    use POSIX qw/strftime/;

# Ticket states
# TODO:  Handle case of multi-event tickets
our $TIX_STATE_IDLE = 'Idle';    # new, unused ticket
our $TIX_STATE_HELD = 'Held';    # temporarily reserved
our $TIX_STATE_SOLD = 'Sold';    # sold to a purchaser
our $TIX_STATE_USED = 'Used';    # used/expired
our $TIX_STATE_VOID = 'Void';    # voided/cancelled

#
# A ticket
#
sub new {
    my ($class, $htx) = @_;
    my $this = {
        htx   => $htx,
        sal   => undef,
        tixId    => 0,                  # Sequential unencoded ticket number
        tixCode  => 0,                  # Encoded ticket number
        tixName  => q{},                # Item name for this ticket
        tixCost  => 0,                  # Cost in cents
        tixState => $TIX_STATE_IDLE,    # State of this ticket
        tixIsPreprinted => 0,           # Is this a preprinted ticket?
        tixUsedWhen     => undef,       # When this ticket was used
        tixUsedWhere    => q{},         # Location where this was used
    };
    bless($this, $class);
    return $this;
}

# FACTORY METHOD: Create or find ticket(s) and place 'em on hold
sub reserve_tickets {
    my @tix = ();
    my %cargs = _c(@_);
    my $htx = $cargs{htx};
    my $sal = $cargs{sale};

    for (1..($cargs{qty}||1)) {
        my ($err,$tic) = create_and_hold($htx, $sal);
        die "*** ticket failure: $err\n" if $err;       ### TODO: better way to handle this error
        push @tix, $tic;
    }
    return @tix;
}

#my @tix = htx::ticket::reserve_more_tickets(-htx => $htx,
#                                            -sale => $item,
#                                            -like => $sale,
#                                            -qty => $qty);     # additional amount
sub reserve_more_tickets {
    ### TEMP:
    reserve_tickets(@_);
}

# FACTORY METHOD: Create a new ticket and place it on hold
sub create_and_hold {
    my ($htx, $sal) = @_;
    my $dbh = $htx->{dbh};

    # Create the ticket object
    my $tic = new htx::ticket($htx);
    $tic->{sal}      = $sal;
    $tic->{tixState} = $TIX_STATE_HELD;
    $tic->{tixCode}  = mkcode;

    # Load it in the database
    my $hold_duration = "0 00:13:00";   ### TODO: load from config
    my $sth
        = $dbh->prepare("INSERT INTO tickets SET "
            . "salId = "    . $dbh->quote($sal->{salId} || 0) . q{,}
            . "trnId = "    . $dbh->quote($sal->{trnId} || 0) . q{,}
            . "tixCode = "  . $dbh->quote($tic->{tixCode})    . q{,}
            . "tixState = " . $dbh->quote($tic->{tixState})   . q{,}
            . "tixHoldUntil = ADDTIME(NOW()," . $dbh->quote($hold_duration) . ");");
    return ($tic->{err} = "SQL statement preparation error: " . $sth->err(),
        undef)
        if $sth->err();
    $sth->execute();
    return ($tic->{err} = "SQL statement execution error: " . $sth->err(),
        undef)
        if $sth->err();

    # Get back the tixId  TODO:  Make a common db routine for this
    $sth = $dbh->prepare("SELECT LAST_INSERT_ID();");
    return ($tic->{err} = "SQL statement preparation error: " . $sth->err(),
        undef)
        if $sth->err();
    $sth->execute();
    return ($tic->{err} = "SQL statement execution error: " . $sth->err(),
        undef)
        if $sth->err();
    my $ar = $sth->fetchrow_arrayref();
    return ($tic->{err} = "Error fetching last_insert_id row: " . $sth->err(),
        undef)
        if $sth->err();
    $tic->{tixId} = $ar->[0];

    # Return this new ticket object
    return (q{}, $tic);
}

# Print this ticket
sub print_ticket {
    my $this = shift;
    my $htx = $this->{htx};
    my $cfg = $htx->{cfg};

    # Ticket printing enabled?
    my $enabled = $cfg->{pos}->{ticket_print_enabled};
    return if !$enabled;

    # Split by formatter
    my $format = $cfg->{pos}->{ticket_print_format};
    if ($format eq "T055020") {
        # 5.5" x 2" stock
        $this->print_ticket_T055020();
    }
    else {
        # Default (receipt) format
        $this->print_ticket_default_format();
    }
}

sub print_ticket_T055020 {
    ### TODO:  *** Restructure this to a format/driver model
    ### TODO: Error handling

    my $this = shift;
    my $htx = $this->{htx};
    my $cfg = $htx->{cfg};
    my $enabled = $cfg->{pos}->{ticket_print_enabled};
    my $queue = $cfg->{pos}->{ticket_print_queue};

    # Load the appropriate driver
    my $drvnam = $cfg->{pos}->{ticket_print_driver} || "drv_dpl";
    my $drvpth = "htx/$drvnam.pm";
    require $drvpth;
    my $drvmod = "htx::$drvnam";
    my $drv = $this->{drv} = $drvmod->new;
    $drv->queue($queue);

    # Get info
    my $name    = $cfg->{haunt}->{name}    || 'Haunted House';
    my $desc    = $cfg->{haunt}->{desc}    || q{};
    my $slogan  = $cfg->{haunt}->{slogan}  || q{};
    my $site    = $cfg->{haunt}->{site}    || q{};
    my $website = $cfg->{haunt}->{website} || q{};
    my $addr0   = $cfg->{haunt}->{addr0}   || q{};
    my $addr1   = $cfg->{haunt}->{addr1}   || q{};
    my $addr2   = $cfg->{haunt}->{addr2}   || q{};
    my $ticnum = encode($this->{tixId}, $this->{tixCode});
    my $sale = $this->{sal}->{salName};
    my $tclass = $sale =~ m/VIP/i?  "VIP" : "Reg";

    # Reset the printer
    $drv->reset;

    # Body
    $drv->cmd("1X11" . "000" . "0510" . "0001" . "L195021"); # Black bar
    $drv->cmd("1311000" . "0514" . "0050" . "Admit One $tclass");
    $drv->cmd("1911A12" . "0485" . "0005" . "Sat 30-Oct-2010 10:30p");          ### TODO DATE or GA
    $drv->cmd("1X11" . "000" . "0460" . "0001" . "L195021"); # Black bar
    $drv->cmd("1311000" . "0463" . "0047" . "Non-Refundable");

    $drv->cmd("1111000" . "0452" . "0047" . "Hauntix v0.2 TID13470331");        ### TODO transaction id

    $drv->cmd("2911A24" . "0430" . "0142" . $name);
    $drv->cmd("2911A10" . "0413" . "0130" . $desc);
    $drv->cmd("2911A18" . "0425" . "0100" . "10:30 Sat - Oct 30th");            ### TODO DATE or GA
    $drv->cmd("2911A08" . "0393" . "0088" . "Please Arrive 15 Minutes Early.");
    $drv->cmd("2911A10" . "0435" . "0065" . "Western Museum of Mining & Industry");
    $drv->cmd("2911A10" . "0400" . "0050" . $addr0);
    $drv->cmd("2911A12" . "0389" . "0033" . $website);
    $drv->cmd("2911A12" . "0363" . "0017" . "Total Terror!");
    $drv->cmd("2911A08" . "0421" . "0007" . "Ticket is Non-Refundable.  One-time use only.");

    $drv->cmd("1911A08" . "0177" . "0031" . "VIP - VIP - VIP - VIP - VIP")
        if $tclass eq 'VIP';
    $drv->cmd("1e00047" . "0130" . "0013" . $ticnum);   # Barcode
    $drv->cmd("1311000" . "0113" . "0043" . $ticnum);   # HRI

    $drv->cmd("1X11" . "000" . "0100" . "0001" . "B188350007007"); # Box wid hgt thk-t/b thk-sides

    # Stub
    $drv->cmd("1X11" . "000" . "0074" . "0001" . "L190024");     # Black Bar L wid hgt
    $drv->cmd("1911A12" . "0075" . "0005" . "Sat 30-Oct-2010 10:30p");          ### TODO DATE or GA
    $drv->cmd("1e00030" . "0040" . "0013" . $ticnum);   # Barcode
    $drv->cmd("1211000" . "0028" . "0059" . $ticnum);   # HRI
    $drv->cmd("1X11" . "000" . "0003" . "0001" . "L195021");     # Black bar
    $drv->cmd("1311000" . "0007" . "0050" . "Admit One $tclass");

    # Page cut and submit
    $drv->feed_and_cut;
    $drv->submit;
}

sub print_ticket_format_default {
    my $this = shift;
    my $htx = $this->{htx};
    my $cfg = $htx->{cfg};
    my $enabled = $cfg->{pos}->{ticket_print_enabled};
    my $queue = $cfg->{pos}->{ticket_print_queue};

    # Load the appropriate driver
    my $drvnam = $cfg->{pos}->{ticket_print_driver} || "drv_dpl";
    my $drvpth = "htx/$drvnam.pm";
    require $drvpth;
    my $drvmod = "htx::$drvnam";
    my $drv = $this->{drv} = $drvmod->new;
    $drv->queue($queue);

    # Reset the printer
    $drv->reset;

    # Ticket header
    $drv->say("      ADMIT ONE      ", 'rev,wide');
    $drv->say($this->{sal}->{salName}, 'wide,center');
    $drv->say("  GENERAL ADMISSION  ", 'rev,wide');     ### TODO: date or GA
    $drv->say("Non-Refundable",        'wide,center');
    $drv->say(q{ }x42, 'rev');

    # Ticket midsection
    my $name    = $cfg->{haunt}->{name}    || 'Haunted House';
    my $slogan  = $cfg->{haunt}->{slogan}  || q{};
    my $site    = $cfg->{haunt}->{site}    || q{};
    my $addr1   = $cfg->{haunt}->{addr1}   || q{};
    my $addr2   = $cfg->{haunt}->{addr2}   || q{};
    $drv->say(_nl($name),   'tall,wide,center');
    $drv->say(_nl($slogan), 'wide,tiny,bold,center') if $slogan;
    $drv->say(_nl($site),   'center') if $site;
    $drv->say(_nl($addr1),  'center') if $addr1;
    $drv->say(_nl($addr2),  'center') if $addr2;

    my $ticnum = encode($this->{tixId}, $this->{tixCode});
    $drv->say($this->{sal}->{salName}, 'tall,wide,center');
    $drv->say("#$ticnum", 'wide,center');
    my $bc12 = sprintf("%12.12d",$ticnum);
    my $date = strftime("%a %d-%b-%Y %H:%M:%S %Z", localtime(time()));  # TODO: Use transaction date
    $drv->say($date,'tiny,center');
    $drv->barcode($bc12, 'center');
    $drv->say(q{ }x42, 'rev');

    # Tearoff line
    $drv->say;
    $drv->say("---------cut---------", 'wide');
    $drv->say;

    # Stub
    $drv->say("      ADMIT ONE      ", 'rev,wide');
    $drv->say(_nl($name),              'wide,center');
    $drv->say($this->{sal}->{salName}, 'wide,center');
    $drv->barcode($bc12, 'center');
    $drv->say(q{ }x42, 'rev');

    # Page cut and submit
    $drv->feed_and_cut;
    $drv->submit;
}

# Compute a check digit using the credit card method
sub check_digit {
    my $x = int(shift);
    my $k = 0;
    my $n = 0;
    foreach my $d (split(//, reverse $x)) {
        if (++$n & 1) {
            $d *= 2;
            $d -= 9 if $d > 9;
        }
        $k += $d;
    }
    return (10 - ($k % 10)) % 10;
}

# Ticket number to ticket id
#   Checks the code and returns the ticket number.
#   Returns undef if a bad check-digit.
sub decode {
    my $n = shift;
    return undef if length($n) < 4;
    my $k = substr($n, -1, 1);
    my $c = substr($n, -3, 2);
    my $i = substr($n, 0,  length($n) - 3);
    return undef if $k != check_digit("$i$c");
    return $i;
}

# Ticket id (and code) to ticket number
#   We include two digits of randomness in every ticket number
#   to reduce the probability of guessing a code.
#   Then we use a check digit as a quick verification.
#     number = id + two-random-code-digits + check-digit
sub encode {
    my $i = int(shift);            # trims leading zeroes
    my $c = shift || mkcode;       # note - "00" is true
    my $k = check_digit("$i$c");
    return $i . $c . $k;
}

# Make a random ticket code
sub mkcode {
    return sprintf("%2.2d", int(rand(100)));
}

# This is "Robert Jenkins' 32 bit integer hash function"
#   http://www.concentric.net/~Ttwang/tech/inthash.htm
sub hash {
    my $a = shift;
    $a = ($a + 0x7ed55d16) + ($a << 12);
    $a = ($a ^ 0xc761c23c) ^ ($a >> 19);
    $a = ($a + 0x165667b1) + ($a << 5);
    $a = ($a + 0xd3a2646c) ^ ($a << 9);
    $a = ($a + 0xfd7046c5) + ($a << 3);
    $a = ($a ^ 0xb55a4f09) ^ ($a >> 16);
    return $a & 0xffffffff;
}

# Release a held, but unused ticket back to the pool
sub release {
    my $this = shift;

    # check state - must be held
}

# Reserve a ticket in the database
sub reserve {
    my $this = shift;

    # TODO
}

# Allocate/Reserve/Create a chunk of tickets.
#   For example, 7 tix all for the 8pm show.
#  THIS IS A CONSTRUCTOR - Not a member function!
#  It returns a list of ticket objects.
sub allocate_chunk {
    my ($qty, $opts) = @_
        ### TODO
}

1;
