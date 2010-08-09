#=============================================================================
#
# Hauntix Point of Sale - Sale Item Object - one line on a receipt
#
#-----------------------------------------------------------------------------

use strict;
use warnings;

package htx::sale;
  use htx;
  use Term::Emit qw/:all/;

  require Exporter;
  our @ISA    = qw(Exporter);
  our @EXPORT = qw(
    $SALE_TYPE_PRODUCT
    $SALE_TYPE_UPGRADE
    $SALE_TYPE_DISCOUNT
  );
  our $SALE_TYPE_PRODUCT  = 'prd';
  our $SALE_TYPE_UPGRADE  = 'upg';
  our $SALE_TYPE_DISCOUNT = 'dsc';

  my @COLS = qw/trnId salType salName salQuantity salCost salPaid salIsTaxable salIsTicket salIsTimed salPickupCount/;
  my $DEBUG = $ENV{'HTX_DEBUG'} || 0;

# A sale line-item - creates new record in d/b, with a new salId.
#  But if a salId is given, just the object is created, without the database.
#  $s = new::sale->new(htx => $htx, ...)
#  if ($s->error) ...
sub new {
    emit __PACKAGE__ . "::new()" if $DEBUG;
    my $class = shift;
    my %cargs = _c(@_);
    my $this  = {
        err            => q{},
        htx            => $cargs{htx},
        show           => $cargs{show}  || undef,         #Related show object (convienence)
        salId          => $cargs{salId} || 0,             #int not null unique auto_increment primary key comment "ID for this record",
        trnId          => $cargs{trnid} || 0,             #int comment "Transaction ID in transactions table",
        salType        => $cargs{saltype} || q{},         #char(3) comment "type code: prd, dsc, upg, ...",
        salName        => $cargs{salname} || q{},         #varchar(32) not null comment "Item name - product, discount, or upgrade",
        salQuantity    => $cargs{salquantity} || 1,       #int not null default 1 comment "Number of this product sold at this price",
        salCost        => $cargs{salcost} || 0,           #int not null comment "cost per-item, units: cents",
        salPaid        => $cargs{salpaid} || 0,           #int not null comment "actual amt paid per-item, after discounts, unit: cents",
        salIsTaxable   => $cargs{salistaxable}   || 0,    #boolean comment "item is taxed?",
        salIsTicket    => $cargs{salisticket}    || 0,    #boolean comment "is the item a ticket?",
        salIsTimed     => $cargs{salistimed}     || 0,    #boolean comment "is this for a timed event?",
        salPickupCount => $cargs{salpickupcount} || 0,    #int default 0 comment "Count of pickups done on this item"
    };
    bless($this, $class);
    return $this if $this->{salId};

    my $htx = $this->{htx};
    my $db = $htx->{db};
    my $sql = "INSERT INTO sales SET "
            . join(q{,}, map {"$_ = " . $db->quote($this->{$_})} @COLS)
            . q{;};
    emit_text "SQL = $sql" if $DEBUG;
    my $err = $db->insert($sql);
    if ($db->error) {
        $this->{err} = "Error creating new sale record: " . $db->error;
        emit_error {-reason => $this->{err}} if $DEBUG;
        return $this;
    }

    # Get back the sale ID
    $this->{salId} = $db->last_id;
    $this->{err} = "Error getting sale ID: " . $db->error if $db->error;
    emit_error {-reason => $this->{err}} if $DEBUG && $this->{err};
    return $this;
}

# Object constructor: Creates new sale object, loading info from the database.
#  Sets the error string if the record does not exist:
#    $s = htx::sale->load(htx->$htx, salId => $salId);
#    if ($s->error) ...
sub load {
    emit __PACKAGE__ . "::load()" if $DEBUG;
    my $class = shift;
    my %cargs = _c(@_);
    my $this  = {
        err            => q{},
        htx            => $cargs{htx},
        show           => $cargs{show}  || undef,
        salId          => $cargs{salid} || 0,
    };
    bless($this, $class);

    # Look for the record
    my $htx = $this->{htx};
    my $db = $htx->{db};
    my $sql = "SELECT " 
        . join(q{,}, @COLS)
        . " FROM sales WHERE salId = " . $db->quote($this->{salId})
        . q{;};
    emit_text "SQL = $sql" if $DEBUG;
    my $recs = $db->select($sql);
    if ($db->error) {
        $this->{err} = "Error loading existing sale record: " . $db->error;
        emit_error {-reason => $this->{err}} if $DEBUG;
        return $this;
    }
    if (@$recs != 1) {
        $this->{err} = "Not one sale record found for sale ID $this->{salId}";
        emit_error {-reason => $this->{err}} if $DEBUG;
        return $this;
    }
    foreach my $k (@COLS) {
        $this->{$k} = $recs->[0]->{$k} || q{};
    }

    # If sale item is a ticket, find the related show
    if ($this->{salIsTicket} && !$this->{show}) {

        # Find first ticket with this salID and get it's shoId
        my $sql = "SELECT shoId FROM tickets" 
                . " WHERE salId = " . $db->quote($this->{salId})
                . " LIMIT 1;";
        emit_text "SQL = $sql" if $DEBUG;
        my $rec = $db->select($sql);
        if ($db->error) {
            $this->{err} = "Error finding ticket for sale $this->{salId}: " . $db->error;
            emit_error {-reason => $this->{err}} if $DEBUG;
            return $this;
        }

        # Note: it's not an error if the ticket has no shoId.
        #  That's how a pre-purchased ticket is represented.
        if (@$recs == 1 && $recs->[1]->{shoId}) {
            $this->{show} = htx::show->load(-htx => $this->{htx},
                                            -shoId => $recs->[1]->{shoId});
            # But it is an error if the ticket has a shoId for a non-existant show
            if ($this->{show}->error) {
                $this->{err} = "No show for sale $this->{salId}'s ticket: " . $this->{show}->error;
                $this->{show} = undef;  # toss the object
                emit_error {-reason => $this->{err}} if $DEBUG;
                return $this;
            }
        }
    }
    return $this;
}

# Save the object out to the database
sub save {
    emit __PACKAGE__ . "::save()" if $DEBUG;
    my $this = shift;
    my $htx = $this->{htx};
    my $db = $htx->{db};
    my $sql = "UPDATE sales SET " 
        . join(q{,}, map {"$_ = " . $db->quote($this->{$_})} @COLS)
        . " WHERE salId = " . $db->quote($this->{salId})
        . q{;};
    emit_text "SQL = $sql" if $DEBUG;
    my $rec = $db->update($sql);
    if ($db->error) {
        $this->{err} = "Error updating existing sale record: " . $db->error;
        emit_error {-reason => $this->{err}} if $DEBUG;
        return $this;
    }
    $this->{err} = q{};
    return $this;
}

# Return current error status
sub error {
    my $this = shift;
    return $this->{err};
}

1;
