drop database Hauntix;
create database Hauntix;
use Hauntix;

# Configuration data:  name-value pairs
create table config (
    cfgName varchar(16) not null unique,
    cfgValue varchar(64) null
    );

# Represents products we sell - think of it as buttons on the cash register
create table products (
    prdId int not null unique auto_increment primary key,
    prdName varchar(32) not null unique comment "Name of the product",
    prdCost int not null default 100 comment "Product's cost in cents",
    prdScreenPosition int unique null comment "Display position on POS screen;null=no-show",
    prdIsTaxable boolean default false comment "Taxable item?",
    prdIsTicket boolean default false comment "Issues a ticket?",
    prdIsTimed boolean default false comment "Is this for a timed event?",
    prdClass varchar(8) comment "Product class (for discount, ticket, etc)"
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
    dscClass varchar(8) null comment "Discount class",
    dscScreenPosition int unique null comment "Display position on POS screen"
    );

# Records items sold as part of a transaction
create table sales (
    trnId int comment "Transaction ID in transactions table",
    salId int not null unique auto_increment primary key comment "ID for this record",
    salName varchar(32) not null comment "Item name - product, discount, or upgrade",
    salQuantity int not null default 1 comment "Number of this product sold at this price",
    salCost int not null comment "cost per-item, units: cents",
    salIsTaxable boolean comment "item is taxed?",
    salPickupCount int default 0 comment "Count of pickups done on this item"
    );

# Defines shows, shwo time, prices, etc
create table shows (
    shoId int not null unique auto_increment primary key,
    shoTime timestamp default 0,
    shoEntryWindow time default "0:20:00" comment "Allowed time from start of show, before sales stop",
    shoClass varchar(8) comment "Class of show: REG, VIP, etc",
    shoCost int not null default 0 comment "unit: cents; Normal cost of this class of show on this date & time",
    shoCap int comment "Capacity (max number of tix)",
    shoWebCap int comment "Tix count alloted for web sales - dynamic"
    );

# Represents tickets
create table tickets (
    trnId int comment "Transaction ID in transactions table",
    salId int comment "Related sale ID for this ticket",
    tixId int not null unique auto_increment primary key comment "Ticket ID",
    tixCode char(2) comment "Unique pairing code for ticket id",
    tixClass varchar(8) comment "Ticket class: Reg, VIP, etc",
    tixState enum ("Idle", "Held", "Sold", "Used", "Void", "Swap") default "Idle" comment "State of this ticket",
    tixShowTime timestamp default 0 comment "Showtime for this ticket, 0 if not a timed ticket (gen admission)",
    tixHoldUntil timestamp default 0 comment "When does the hold expire?",
    tixIsPreprinted boolean default false comment "Is this a preprinted ticket?",
    tixUsedWhen timestamp default 0 comment "When this ticket was used",
    tixUsedWhere varchar(16) comment "Location where this was used",
    tixNote varchar(255) comment "Special note associated with this ticket"
    );

# Transactions: sales plus payment and tax info
create table transactions (
    trnId int not null primary key auto_increment,
    trnTimestamp timestamp default now(),
    trnStatus char(1) comment "Disposition phase: new, open, pay, final or x-cancelled",
    trnUser varchar(32) comment "who did this transaction",
    trnCashAmount int not null default 0 comment "Cash amount, unit:cents",
    trnCheckAmount int not null default 0 comment "Check amount, unit:cents",
    trnCheckInfo varchar(24) comment "Check holder name and check number or other info",
    trnTaxAmount int not null default 0 comment "Sales tax paid on the transaction",
    trnPickupCode int null unique comment "Pickup code for the items in this transaction",
    trnNote varchar(255) comment "Special note associated with this transaction"
    );

# Credit/debit card charges done as part of a transaction
create table charges (
    trnId int comment "Transaction ID in transactions table",
    chgId int not null primary key auto_increment,
    chgTimestamp timestamp default now(),
    chgType enum ("Charge", "Refund", "Void"),
    chgDuplicateMode boolean comment "Is duplicate checking enabled?",
    chgRequestAmount int comment "Amount requested to be charged, in cents",
    chgAmount int comment "Amount charged, in cents",
    chgApprovalCode varchar(6),
    chgBatchNum varchar(6),
    chgCardType varchar(16),
    chgCommercialCardResponseCode char(1) default " ",
    chgExpDate char(4),
    chgMaskedAcctNum varchar(24),
    chgProcessorResponse varchar(32),
    chgResponseCode int,
    chgTransactionID char(12),
    chgAcctNumSource varchar(16),
    chgAcctNumHash char(32) comment "MD5 hash of card account number",
    chgComment varchar(255)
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
