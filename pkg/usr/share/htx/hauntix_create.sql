drop database Hauntix;
create database Hauntix;
use Hauntix;

# Configuration data:  name-value pairs
create table config (
    cfgName varchar(16) not null unique,
    cfgValue varchar(64) null
    );

# Represents products we sell
create table products (
    prdId int not null unique auto_increment primary key,
    prdName varchar(32) not null unique comment "Name of the product",
    prdCost int not null default 100 comment "Product's cost in cents",
    prdScreenPosition int unique null comment "Display position on POS screen;null=no-show",
    prdIsTaxable boolean default false comment "Taxable item?",
    prdIsTicket boolean default false comment "Issues a ticket?",
    prdDscClass varchar(16) comment "Discount class"
    );

# Defines product upgrades
create table upgrades (
    upgName varchar(32) not null unique comment "Name of this upgrade",
    upgFromPrdId int not null comment "ID of old product being upgraded",
    upgToPrdId int not null comment "ID of new product resulting from this upgrade",
    upgCost int null comment "Cost of upgrade; if Null is diff in old vs new prdCost's",
    upgScreenPosition int unique null comment "Display position on POS screen"
    );

# Discounts and coupons
create table discounts (
    dscName varchar(32) not null unique comment "Name of coupon or discount",
    dscType enum ("FixedAmount", "Percent"),
    dscAmount int not null comment "Cents off or hundredths of percent off",
    dscApplyToAll boolean default false comment "Apply this discount to the whole transaction?", # If percent its %-off subtotal; if fixed its foreach product in the class
    dscMinProducts int null comment "Minimum number of products in the class that are needed for this discount to apply",
    dscClass varchar(16) null comment "Discount class",
    dscScreenPosition int unique null comment "Display position on POS screen"
    );

# Records items sold as part of a transaction
create table sales (
    trnId int comment "Transaction ID in transactions table",
    salId int not null unique auto_increment primary key comment "Sold item ID",
    salName varchar(32) not null comment "Item name - product, discount, or upgrade",
    salQuantity int not null default 1 comment "Number of this product sold at this price",
    salCost int not null comment "cost per-item, units: cents",
    salIsTaxable boolean comment "item is taxed?"
    );

# Represents tickets
create table tickets (
    trnId int comment "Transaction ID in transactions table",
    salId int comment "Related sale ID for this ticket",
    tixId int not null unique auto_increment primary key comment "Ticket ID",
    tixCode char(2) comment "Unique pairing code for ticket id",
    tixState enum ("Idle", "Held", "Sold", "Used", "Void") default "Idle" comment "State of this ticket",
    tixHoldUntil timestamp default 0 comment "When does the hold expire?",
    tixIsPreprinted boolean default false comment "Is this a preprinted ticket?",
    tixUsedWhen timestamp default 0 comment "When this ticket was used",
    tixUsedWhere varchar(16) comment "Location where this was used"
    );

# Records sales transactions, together with records from the sales table
create table transactions (
    trnId int not null primary key auto_increment,
    trnTimestamp timestamp default now(),
    trnStatus char(1) comment "Disposition phase: final or cancelled",
    trnUser varchar(32) comment "who did this transaction",
    trnCashAmount int not null default 0 comment "Cash amount, unit:cents",
    trnCheckAmount int not null default 0 comment "Check amount, unit:cents",
    trnCheckInfo varchar(24) comment "Check holder name and check number or other info",
    trnCCAmount int not null default 0 comment "Credit Card amount, unit:cents",
    trnCCInfo varchar(24) comment "CC info, such as last 4 digits",
    trnCCApproval varchar(16) comment "Approval number",
    trnCCTransNum varchar(16) comment "CC processing system transaction ID",
    trnTaxAmount int not null default 0 comment "Sales tax paid on the transaction"
    );

# Attempted event entry records - when a customer is scanned into the event
create table scans (
    scnTimestamp timestamp default now(),
    scnCode varchar(16) not null comment "Scanned ticket number - may NOT be a valid ticket so not an fk",
    scnResult enum ("Allowed", "Denied", "ForceAllow", "ForceDeny"),
    usrId int not null comment "User agent who did the scan"
    );


# Initial setup
drop user 'hauntix'@'localhost';
create user 'hauntix'@'localhost' identified by "some.password.goes.here";
grant all on Hauntix.* to 'hauntix'@'localhost';
