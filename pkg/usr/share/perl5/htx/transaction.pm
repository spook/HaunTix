#=============================================================================
#
# Hauntix Point of Sale - Transaction Object
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use FindBin;

package htx::transaction;
    use htx::pos_db;
    use htx::pos_rcpt;
    use htx::ticket;
    use POSIX qw/strftime/;
    require Exporter;
    our @ISA    = qw(Exporter);
    our @EXPORT = qw($TRN_PHASE_NEW
                     $TRN_PHASE_OPN
                     $TRN_PHASE_PAY
                     $TRN_PHASE_XCL
                     $TRN_PHASE_FIN);

#
# Design note: Transaction phases
#   Rational for a "Pay" phase - I've got a separate Payment phase because
#   if the transaction gets cancelled, we've got to return some money.
#   If cash or a check, that's easy, we do a popup and tell the agent to
#   return XX dollars or the check.  But if credit card(s), we need to 
#   run return processing on the card(s).  So that's why.
#
our $TRN_PHASE_NEW = 'n';    # New, unstarted transaction
our $TRN_PHASE_OPN = 'o';    # Open transaction - ringing up sales
our $TRN_PHASE_PAY = 'p';    # Payment phase of transaction
our $TRN_PHASE_XCL = 'x';    # Cancelled transaction
our $TRN_PHASE_FIN = 'z';    # Completed transaction

#
# A new transaction
#
sub new {
    my ($class, $htx) = @_;
    my $this = {
### TODO:  add cashier, mod, station etc... to a transaction record
        err     => q{},
        htx     => $htx,
        phase   => $TRN_PHASE_NEW,  # Transaction phase
        sales   => [],              # List of items sold
        tickets => [],              # List of associated tickets
        trnId   => undef,           # Unique transaction ID
        trnTimestamp   => undef,
        trnCashAmount  => 0,        # Units are cents
        trnCheckAmount => 0,        # Units are cents
        trnCheckInfo   => q{},
        trnCCAmount    => 0,        # Units are cents
        trnCCInfo      => q{},
        trnCCApproval  => q{},
        trnCCTransNum  => q{},
        trnTaxRate     => 0,        # Tax rate (ex: 0.05 for 5%)
        taxAmount      => 0,        # Units are cents
        subtotal       => 0,        # Units are cents
        total          => 0,        # Units are cents
        change         => 0,        # Units are cents
        prdcount       => 0,        # Number of products sold
        upgcount       => 0,        # Number of upgrades sold
        dsccount       => 0,        # Number of discounts sold
    };
    bless($this, $class);
    $this->phase_change(undef);
    return $this;
}

#
# Add an item to this transaction's sales
#   Auto correlates similar items
sub add_item {
    my ($this, $item, $qty) = @_;
    my $htx = $this->{htx};
    $item->{trnId} = $this->{trnId};

    # Create or update the sale item record
    my $this_item = undef;
    foreach my $sale (@{$this->{sales}}) {
        if (   $sale->{salName} eq $item->{itmName}
            && $sale->{salCost} == $item->{itmCost}) {
            ### TODO: Price override matching

            # TODO: If the item is a ticket, release what we got 
            #   and re-acquire a chunk at the new quantity.
            #   We do this so if timed tickets, we can get
            #    a chunk in the same timeslot.
            if ($item->{itmIsTicket}) {
                my @tix = htx::ticket::reserve_more_tickets(-htx  => $htx,
                                                            -sale => $sale,
                                                            -like => $sale,  ###???should be a tix object...
                                                            -qty  => $qty);
                push @{$this->{tickets}}, @tix;
            }

            # Existing - update the quantity
            $sale->{salQuantity} += $qty;
            $this->retally;
            $this->phase_check;
            $this->set_display_state;
            return 0;
        }
    }

    # New sale
    my $sal = {salType      => $item->{itmType},
               salName      => $item->{itmName},
               salCost      => $item->{itmCost},
               salQuantity  => $qty,
               salIsTaxable => $item->{itmIsTaxable},
               salIsTicket  => $item->{itmIsTicket},
               ### TODO:  Link the sale to an item, leaving cost & quantity here
              };
    push @{$this->{sales}}, $sal;

    # TODO: If a ticket, reserve the requested quantity
    if ($item->{itmIsTicket}) {
        my @tix = htx::ticket::reserve_tickets(-htx  => $htx,
                                            -sale => $sal,
                                            -qty  => $qty);
        push @{$this->{tickets}}, @tix;
    }

    # refresh things
    $this->retally();
    $this->phase_check;
    $this->set_display_state;
    return 0;
}

sub cash {
    my ($this, $amt) = @_;
    if (defined $amt) {
        $this->{trnCashAmount} += $amt;
        $this->retally;
        $this->phase_check;
        $this->set_display_state;
    }
    return $this->{trnCashAmount};
}

sub cc {
    my ($this, $amt) = @_;
    if (defined $amt) {
        $this->{trnCCAmount} += $amt;
        $this->retally;
        $this->phase_check;
        $this->set_display_state;
    }
    return $this->{trnCCAmount};
}

sub ccinfo {
    my ($this, $info) = @_;
    $this->{trnCCInfo} = $info if defined $info;
    return $this->{trnCCInfo};
}

sub check {
    my ($this, $amt) = @_;
    if (defined $amt) {
        $this->{trnCheckAmount} += $amt;
        $this->retally;
        $this->phase_check;
        $this->set_display_state;
    }
    return $this->{trnCheckAmount};
}

sub checkinfo {
    my ($this, $info) = @_;
    $this->{trnCheckInfo} = $info if defined $info;
    return $this->{trnCheckInfo};
}

# Returns change due (negative means amount still owed)
sub change {
    my $this = shift;
    return $this->{change};
}

# Record transaction to database
#  - Finalizes transaction
#  - writes transaction and all sales records to database
#  - Loads timestamp and transaction ID, for receipt printing, etc...
sub complete {
    my $this = shift;
    my $htx  = $this->{htx};
    my $cfg  = $htx->{cfg};

    # Write the transaction to the database
    $this->_save_transaction;
    die "*** ".$this->error."\n"
        if $this->error;    # TODO: Find a better way!

    # Print the ticket(s)
    foreach my $tic ($this->tickets) {
        $tic->print_ticket;
    }

    # Print the receipt
    my $rct = new htx::pos_rcpt($htx, $this);
    $rct->print_receipt;

    # Sound
    system("aplay -q $cfg->{sound}->{trn_complete} &")
        if $cfg->{sound}->{enabled} 
        && -r $cfg->{sound}->{trn_complete};
}

# Return error string
sub error {
    my $this = shift;
    return $this->{err};
}

# Generate a new 12-digit transaction id
#  two-digit-station-ID + (epochtime-offset) + seq#
sub gentid {
    return time();      ### TODO: temp while trnId is still an int
    my $this = shift;
    my $htx  = $this->{htx};
    my $cfg  = $htx->{cfg};

    my $sid = $cfg->{pos}->{station_id} || 0;
    my $tsp = strftime '%Y%m%d%H%M%S', localtime();
    my $seq = 0;
    return "$sid-$tsp-$seq";
}

# Returns the amount owed (still to pay)
sub owed {
    my $this = shift;
    return -$this->{change};
}

# Returns the amount paid so far
sub paid {
    my $this = shift;
    return $this->{trnCashAmount} + $this->{trnCheckAmount}
        + $this->{trnCCAmount};
}

#
# Set or get the current phase
#
### TODO: hook in phase_change here too, or disallow it to change, only return
sub phase {
    my ($this, $phase) = @_;
    $this->{phase} = $phase if defined $phase;
    return $this->{phase};
}

# Event processing when the transaction phase changes
sub phase_change {
    my ($this, $old_phase) = @_;
    my $htx  = $this->{htx};
    my $cfg  = $htx->{cfg};
    my $mw   = $htx->{mw};
    my $trn  = $htx->{trn};
    my $nums = $htx->{nums};
    my $itms = $htx->{itms};
    my $pays = $htx->{pays};
    my $bill = $htx->{bill};
    my $func = $htx->{func};

# my $old = $old_phase || '-';  #TEMP
# print "Phase change from $old to $this->{phase}\n"; ### TEMP
    if ($this->{phase} eq $TRN_PHASE_NEW) {
        $this->{trnId} = $this->gentid();
        $this->{trnTaxRate} = $cfg->{pos}->{tax_rate};
    }
    elsif ($this->{phase} eq $TRN_PHASE_OPN) {
    }
    elsif ($this->{phase} eq $TRN_PHASE_PAY) {
    }
    elsif ($this->{phase} eq $TRN_PHASE_XCL) {
        # Start timer for auto new-sale
        if ($cfg->{pos}->{auto_new_sale_enabled}) {
            my $delay = $cfg->{pos}->{auto_new_sale_delay} || 5000;
            $func = $htx->{func};
            $func->{auto_new_sale_timer} = $func->after($delay,
                                                  sub{$func->do_new_sale});
        }
    }
    elsif ($this->{phase} eq $TRN_PHASE_FIN) {
        # Complete the transaction
        $this->complete;

        # Start timer for auto new-sale
        if ($cfg->{pos}->{auto_new_sale_enabled}) {
            my $delay = $cfg->{pos}->{auto_new_sale_delay} || 5000;
            $func = $htx->{func};
            $func->{auto_new_sale_timer} = $func->after($delay,
                                                  sub{$func->do_new_sale});
        }
    }
    else {
        die "\n*** Yikes! Bad transaction phase: <$this->{phase}>\n"
            . "  * I must die, this is too messed up!\n";
    }
}

# What phase are we in now?
sub phase_check {
    my $this = shift;
    my $old_phase = $this->{phase};
    $this->{phase}
        = $this->paid() && ($this->owed() <= 0) ? $TRN_PHASE_FIN
        : $this->paid() > 0 ? $TRN_PHASE_PAY
        : @{$this->{sales}} ? $TRN_PHASE_OPN
        :                     $TRN_PHASE_NEW;
    $this->phase_change($old_phase)
        if $this->{phase} ne $old_phase;
    return $this->{phase};
}

# Remove a sale item  ### TODO
sub remove_item {
    my $this = shift;
    ### TODO: Remove item here
    $this->retally;
    $this->phase_check;
    $this->set_display_state;
    return "remove_item() NYI";
}

# Redo taxes and totals
sub retally {
    my $this = shift;

    # Add 'em up
    $this->{prdcount} = 0;
    $this->{upgcount} = 0;
    $this->{dsccount} = 0;
    $this->{subtotal} = 0;
    $this->{taxtotal} = 0;
    foreach my $sale (@{$this->{sales}}) {
        $this->{prdcount} += $sale->{salQuantity}
            if $sale->{salType} eq 'prd';
        $this->{upgcount} += $sale->{salQuantity}
            if $sale->{salType} eq 'upg';
        $this->{dsccount} += $sale->{salQuantity}
            if $sale->{salType} eq 'dsc';
        $this->{subtotal} += $sale->{salQuantity} * $sale->{salCost};
        $this->{taxtotal} += $sale->{salQuantity} * $sale->{salCost}
            if $sale->{salIsTaxable};
    }
    $this->{trnTaxAmount} = int($this->{taxtotal} * $this->{trnTaxRate} + 0.5);
    $this->{total}     = $this->{subtotal} + $this->{trnTaxAmount};
    $this->{change}
        = $this->{trnCashAmount} 
        + $this->{trnCheckAmount}
        + $this->{trnCCAmount}
        - $this->{total};
### TEST
print "\nTransaction tally:\n";
print "  Subtotal \t$this->{subtotal}\n";
print "  Tax Amount \t$this->{trnTaxAmount}\n";
print "  Cash Amount\t$this->{trnCashAmount}\n";
print "  Check Amount\t$this->{trnCheckAmount}\n";
print "  CC Amount\t$this->{trnCCAmount}\n";
print "  Total    \t$this->{total}\n";
print "  Change/owed\t$this->{change}\n";
### END TEST
}

# Return the list of sales
sub sales {
    my $this = shift;
    return @{$this->{sales}};
}

# Subtotal
sub subtotal {
    my $this = shift;
    return $this->{subtotal};
}

# Tax amount
sub tax {
    my $this = shift;
    return $this->{trnTaxAmount};
}

# Tax rate as a percentage
sub taxrate {
    my $this = shift;
    return $this->{trnTaxRate} * 100.0;
}

# Return the list of tickets
sub tickets {
    my $this = shift;
    return @{$this->{tickets}};
}

# Total
sub total {
    my $this = shift;
    return $this->{total};
}

#
# Set display state
#   TODO:  Find a better place for this... in func?
#
sub set_display_state {
    my $this = shift;
    my $htx  = $this->{htx};
    my $cfg  = $htx->{cfg};
    my $mw   = $htx->{mw};
    my $trn  = $htx->{trn};
    my $nums = $htx->{nums};
    my $itms = $htx->{itms};
    my $pays = $htx->{pays};
    my $bill = $htx->{bill};
    my $func = $htx->{func};

    if ($trn->phase eq $TRN_PHASE_NEW) {
        $nums->lit;
        $itms->lit;
        $pays->dim;
    }
    elsif ($trn->phase eq $TRN_PHASE_OPN) {
        $pays->lit;
    }
    elsif ($trn->phase eq $TRN_PHASE_PAY) {
    }
    elsif ($trn->phase eq $TRN_PHASE_XCL) {
        $nums->dim;
        $itms->dim;
        $pays->dim;
    }
    elsif ($trn->phase eq $TRN_PHASE_FIN) {
        $nums->dim;
        $itms->dim;
        $pays->dim;
    }
    else {
        die "\n*** Yikes! Bad transaction phase: <$this->{phase}>\n"
            . "  * I must die, this is too messed up!\n";
    }
    $func->dim_by_phase;
}

sub _save_transaction {
    my $this = shift;
    my $htx = $this->{htx};
    my $dbh = $htx->{dbh};

    ### WORKING HERE

    # Transaction record
    my $sth
        = $dbh->prepare(
        "INSERT INTO transactions SET "
        ." trnId = $this->{trnId},"
        # trnTimestamp timestamp default now(),
        ."trnStatus = ".$dbh->quote($this->{phase}) .q{,}
        ."trnUser = " . $dbh->quote($ENV{USER}) .q{,}
        ."trnCashAmount = $this->{trnCashAmount},"
        ."trnCheckAmount = $this->{trnCheckAmount},"
        ."trnCheckInfo = ".$dbh->quote($this->{trnCheckInfo}).q{,}
        ."trnCCAmount = $this->{trnCCAmount},"
        ."trnCCInfo = ".$dbh->quote($this->{trnCCInfo}).q{,}
        ."trnCCApproval = ".$dbh->quote($this->{trnCCApproval}).q{,}
        ."trnCCTransNum = ".$dbh->quote($this->{trnCCTransNum}).q{,}
        ."trnTaxAmount = ".$dbh->quote($this->{trnTaxAmount}).q{;}
        );
    return $this->{err} = "SQL statement preparation error: " . $sth->err()
        if $sth->err();
    $sth->execute();
    return $this->{err} = "SQL statement execution error: " . $sth->err()
        if $sth->err();

    # Sales records
    foreach my $sale ($this->sales) {
        ### TODO: Make a sale object and put this in there
        my $sth
            = $dbh->prepare(
            "INSERT INTO sales SET "
            ."trnId = " . $dbh->quote($sale->{trnId}) .q{,}
            ."salName = " . $dbh->quote($sale->{salName}) .q{,}
            ."salQuantity = " . $dbh->quote($sale->{salQuantity}) .q{,}
            ."salCost = " . $dbh->quote($sale->{salCost}) .q{,}
            ."salIsTaxable = ".$dbh->quote($sale->{salIsTaxable}).q{;}
            );
        return $this->{err} = "SQL statement preparation error: " . $sth->err()
            if $sth->err();
        $sth->execute();
        return $this->{err} = "SQL statement execution error: " . $sth->err()
            if $sth->err();

        # Get back the sale ID
        $sth = $dbh->prepare("SELECT LAST_INSERT_ID();");
        return ($this->{err} = "SQL statement preparation error: " . $sth->err(),
            undef)
            if $sth->err();
        $sth->execute();
        return ($this->{err} = "SQL statement execution error: " . $sth->err(),
            undef)
            if $sth->err();
        my $ar = $sth->fetchrow_arrayref();
        return ($this->{err} = "Error fetching last_insert_id row: " . $sth->err(),
            undef)
            if $sth->err();
        $sale->{salId} = $ar->[0];

    }

    # Ticket updates
    foreach my $tic ($this->tickets) {

        ### TODO: Move this to the tickets object
        my $sth
            = $dbh->prepare(
            "UPDATE tickets "
            . "SET "
            . "salId = " . $dbh->quote($tic->{sal}->{salId}) .q{,}
            . "tixState = " . $dbh->quote($tic->{tixState}) . q{,}
            . "tixHoldUntil = 0 "
            . "WHERE tixId = " . $dbh->quote($tic->{tixId}) .q{;}
            );
        return $this->{err} = "SQL statement preparation error: " . $sth->err()
            if $sth->err();
        $sth->execute();
        return $this->{err} = "SQL statement execution error: " . $sth->err()
            if $sth->err();
    }

    return $this->{err} = q{};
}


1;
