# Test data for the Hauntix database
use Hauntix;

insert into config set
  cfgName = "htx.version",
  cfgValue = "0.2";

insert into config set
  cfgName = "tax.rate",
  cfgValue = "0.039";

insert into products set
  prdName = "Regular Ticket",
  prdCost = 1300,
  prdClass = "REG",
  prdIsTicket = true,
  prdScreenPosition = 0;

insert into products set
  prdName = "VIP Ticket",
  prdCost = 1800,
  prdClass = "VIP",
  prdIsTicket = true,
  prdScreenPosition = 3;

insert into products set
  prdName = "Regular Timed",
  prdCost = 1300,
  prdClass = "REG",
  prdIsTicket = true,
  prdIsTimed = true,
  prdScreenPosition = 9;

insert into products set
  prdName = "VIP Timed",
  prdCost = 1800,
  prdClass = "VIP",
  prdIsTicket = true,
  prdIsTimed = true,
  prdScreenPosition = 12;

insert into products set
  prdName = "T-Shirt SM",
  prdCost = 1000,
  prdIsTaxable = true,
  prdClass = "merchandise",
  prdScreenPosition = 1;

insert into products set
  prdName = "T-Shirt MD",
  prdCost = 1000,
  prdIsTaxable = true,
  prdClass = "merchandise",
  prdScreenPosition = 4;

insert into products set
  prdName = "T-Shirt LG",
  prdCost = 1000,
  prdIsTaxable = true,
  prdClass = "merchandise",
  prdScreenPosition = 7;

insert into products set
  prdName = "T-Shirt XL",
  prdCost = 1000,
  prdIsTaxable = true,
  prdClass = "merchandise",
  prdScreenPosition = 10;

insert into upgrades set
  upgName = "VIP Upgrade",
  upgFromPrdId = 1,
  upgToPrdId = 2,
  upgScreenPosition = 18;    # no upgCost, should be null which means to compute automatically

insert into discounts set
  dscName = "Military Discount",
  dscType = "FixedAmount",
  dscAmount = 300,
  dscScreenPosition = 2;

insert into discounts set
  dscName = "Senior Discount",
  dscType = "FixedAmount",
  dscAmount = 200,
  dscScreenPosition = 5;

insert into discounts set
  dscName = "Student Discount",
  dscType = "FixedAmount",
  dscAmount = 100,
  dscScreenPosition = 8;

insert into discounts set
  dscName = "Small Group Discount",
  dscType = "FixedAmount",
  dscAmount = 300,
  dscApplyToAll = true,
  dscMinProducts = 10,
  dscScreenPosition = 11;

insert into discounts set
  dscName = "Large Group Discount",
  dscType = "FixedAmount",
  dscAmount = 500,
  dscApplyToAll = true,
  dscMinProducts = 26,
  dscScreenPosition = 14;

insert into discounts set
  dscName = "Marketing Comp",
  dscType = "Percent",
  dscAmount = 100,
  dscScreenPosition = 20;

insert into discounts set
  dscName = "Bogus Unseen Discount",
  dscType = "FixedAmount",
  dscAmount = 100;  # No dscScreenPosition, should be null
