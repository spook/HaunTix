#=============================================================================
#
# Hauntix Point of Sale - Database functions
#   Note: This is a collection of functions, not an OO class.
#
#-----------------------------------------------------------------------------

use strict;
use warnings;
use Tk;

package htx::pos_db;
  require Exporter;
  our @ISA    = qw(Exporter);
  our @EXPORT = qw(connect_db load_items save_transaction);

#
# Connect to our database
#
sub connect_db {
    my $htx = shift;

    my $driver = $htx->{cfg}->{db}->{drvr} || "mysql";
    my $db     = $htx->{cfg}->{db}->{name} || "Hauntix";
    my $host   = $htx->{cfg}->{db}->{host} || "localhost";
    my $port   = $htx->{cfg}->{db}->{port} || 3306;
    my $user   = $htx->{cfg}->{db}->{user} || "hauntix";
    my $pass   = $htx->{cfg}->{db}->{pass} || "Scary!";
    my $dsn = "dbi:$driver:database=$db;host=$host;port=$port";
    my $dbh = $htx->{dbh} = DBI->connect($dsn, $user, $pass,
        {RaiseError => 1, AutoCommit => 1});
}

#
# Load sale items: products, upgrades, discounts
#
sub load_items {
    my $htx = shift;
    my $dbh = $htx->{dbh};

    # Products
    my $sth
        = $dbh->prepare(
        "SELECT prdName,prdCost,prdIsTaxable,prdIsTicket,prdScreenPosition FROM products;"
        );
    return "SQL statement preparation error: " . $sth->err()
        if $sth->err();
    $sth->execute();
    return "SQL statement execution error: " . $sth->err()
        if $sth->err();
    while (my $h = $sth->fetchrow_hashref()) {
        $htx->{items}->{$h->{prdName}} = {
            itmName           => $h->{prdName},
            itmCost           => $h->{prdCost},
            itmScreenPosition => $h->{prdScreenPosition},
            itmIsTaxable      => $h->{prdIsTaxable},
            itmIsTicket       => $h->{prdIsTicket},
            itmType           => "prd"
        };
    }
    return "Error fetching database rows: " . $sth->err()
        if $sth->err();

    # Upgrades
    $sth = $dbh->prepare(
        "SELECT upgName,upgCost,upgScreenPosition FROM upgrades;");
    return "SQL statement preparation error: " . $sth->err()
        if $sth->err();
    $sth->execute();
    return "SQL statement execution error: " . $sth->err()
        if $sth->err();
    while (my $h = $sth->fetchrow_hashref()) {
        my $cost = $h->{upgCost};
        if (!defined $cost) {

            # TODO: Lookup old and new product costs
            $cost = 1;    #*** TEMPORARY, set cost to 1 cent
        }
        $htx->{items}->{$h->{upgName}} = {
            itmName           => $h->{upgName},
            itmCost           => $cost,
            itmScreenPosition => $h->{upgScreenPosition},
            itmType           => "upg"
        };
    }
    return "Error fetching database rows: " . $sth->err()
        if $sth->err();

    # Discounts
    $sth = $dbh->prepare(
        "SELECT dscName,dscAmount,dscScreenPosition FROM discounts;");
    return "SQL statement preparation error: " . $sth->err()
        if $sth->err();
    $sth->execute();
    return "SQL statement execution error: " . $sth->err()
        if $sth->err();
    while (my $h = $sth->fetchrow_hashref()) {
        $htx->{items}->{$h->{dscName}} = {
            itmName           => $h->{dscName},
            itmCost           => -$h->{dscAmount},
            itmScreenPosition => $h->{dscScreenPosition},
            itmType           => "dsc"
        };
    }
    return "Error fetching database rows: " . $sth->err()
        if $sth->err();

    return 0;    #OK
}

1;

