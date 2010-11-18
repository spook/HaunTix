# Haunted Mines 2010 initial data
use hauntix;

insert into config set
  cfgName = "htx.version",
  cfgValue = "0.5";

insert into config set
  cfgName = "tax.rate",
  cfgValue = "0.039";

insert into products set
  prdName = "Regular Admission",
  prdCost = 1500,
  prdClass = "REG",
  prdIsTicket = true,
  prdScreenPosition = 2;

insert into products set
  prdName = "VIP Admission",
  prdCost = 2000,
  prdClass = "VIP",
  prdIsTicket = true,
  prdScreenPosition = 5;

insert into products set
  prdName = "Museum Admission",
  prdCost = 500,
  prdClass = "MSM",
  prdIsTicket = true,
  prdScreenPosition = 8;

insert into discounts set
  dscName = "VIP Upgrade Credit",
  dscMethod = "FixedAmount",
  dscAmount = 1500,
  dscScreenPosition = 11;

#insert into products set
#  prdName = "Regular Reserved",
#  prdCost = 1300,
#  prdClass = "REG",
#  prdIsTicket = true,
#  prdIsTimed = true;
#  prdScreenPosition = 18;

#insert into products set
#  prdName = "VIP Reserved",
#  prdCost = 1800,
#  prdClass = "VIP",
#  prdIsTicket = true,
#  prdIsTimed = true;
#  prdScreenPosition = 21;

insert into products set
  prdName = "Beanie",
  prdCost = 1000,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 0;

insert into products set
  prdName = "T-Shirt Basic",
  prdCost = 1000,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 3;

insert into products set
  prdName = "T-Shirt Premium",
  prdCost = 1500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 4;

insert into products set
  prdName = "Haunt Shirt",
  prdCost = 1500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 6;

insert into products set
  prdName = "Hoodie",
  prdCost = 3000,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 7;

#insert into upgrades set
#  upgName = "VIP Upgrade",
#  upgFromPrdId = 1,
#  upgToPrdId = 2,
#  upgScreenPosition = 18;    # no upgCost, should be null which means to compute automatically

#insert into discounts set
#  dscName = "Military Discount",
#  dscMethod = "FixedAmount",
#  dscAmount = 300,
#  dscScreenPosition = 2;

#insert into discounts set
#  dscName = "Senior Discount",
#  dscMethod = "FixedAmount",
#  dscAmount = 200,
#  dscScreenPosition = 5;

# First show IDs (#1, #2, #3) are for General Admission tickets - not timed.
#  Thus we set a huge sellUntil time (947 hours is about 5 weeks)
#  MSM are for Museum tickets
insert into shows set shoTime = "2010-10-01 19:30:00", shoClass = "REG", shoName="Regular Admission", shoCost = 1500, shoCapBoo = 25000, shoCapWeb = 25000, shoSellUntil = "947:20:00";
insert into shows set shoTime = "2010-10-01 19:30:00", shoClass = "VIP", shoName="VIP Admission", shoCost = 2000, shoCapBoo = 25000, shoCapWeb = 25000, shoSellUntil = "947:20:00";
insert into shows set shoTime = "2010-10-01 19:30:00", shoClass = "MSM", shoName="Museum Admission", shoCost = 500, shoCapBoo = 7000, shoCapWeb = 7000, shoSellUntil = "947:20:00";

# Now insert some starter GA tickets... (use htx-mktix to generate tickets)
insert into tickets set shoId = 1, tixCode=1312, tixPool="b";
insert into tickets set shoId = 1, tixCode=3156, tixPool="b";
insert into tickets set shoId = 1, tixCode=4413, tixPool="b";
insert into tickets set shoId = 1, tixCode=7613, tixPool="b";
insert into tickets set shoId = 1, tixCode=1233, tixPool="b";
insert into tickets set shoId = 1, tixCode= 550, tixPool="b";
insert into tickets set shoId = 1, tixCode=1440, tixPool="b";
insert into tickets set shoId = 1, tixCode=9962, tixPool="b";
insert into tickets set shoId = 1, tixCode=8672, tixPool="b";
insert into tickets set shoId = 1, tixCode=2344, tixPool="b";

insert into tickets set shoId = 1, tixCode=2222, tixPool="w";
insert into tickets set shoId = 1, tixCode=2444, tixPool="w";
insert into tickets set shoId = 1, tixCode=9585, tixPool="w";
insert into tickets set shoId = 1, tixCode=8557, tixPool="w";
insert into tickets set shoId = 1, tixCode=4584, tixPool="w";
insert into tickets set shoId = 1, tixCode=2345, tixPool="w";
insert into tickets set shoId = 1, tixCode= 159, tixPool="w";
insert into tickets set shoId = 1, tixCode=4844, tixPool="w";
insert into tickets set shoId = 1, tixCode=1713, tixPool="w";
insert into tickets set shoId = 1, tixCode=2044, tixPool="w";


insert into tickets set shoId = 2, tixCode=7372, tixPool="b";
insert into tickets set shoId = 2, tixCode=3357, tixPool="b";
insert into tickets set shoId = 2, tixCode=2413, tixPool="b";
insert into tickets set shoId = 2, tixCode=2613, tixPool="b";
insert into tickets set shoId = 2, tixCode=1223, tixPool="b";
insert into tickets set shoId = 2, tixCode= 520, tixPool="b";
insert into tickets set shoId = 2, tixCode=1340, tixPool="b";
insert into tickets set shoId = 2, tixCode=9462, tixPool="b";
insert into tickets set shoId = 2, tixCode=8652, tixPool="b";
insert into tickets set shoId = 2, tixCode=2344, tixPool="b";

insert into tickets set shoId = 2, tixCode=2122, tixPool="w";
insert into tickets set shoId = 2, tixCode=2414, tixPool="w";
insert into tickets set shoId = 2, tixCode=9185, tixPool="w";
insert into tickets set shoId = 2, tixCode=8527, tixPool="w";
insert into tickets set shoId = 2, tixCode=4484, tixPool="w";
insert into tickets set shoId = 2, tixCode=2365, tixPool="w";
insert into tickets set shoId = 2, tixCode= 509, tixPool="w";
insert into tickets set shoId = 2, tixCode=4834, tixPool="w";
insert into tickets set shoId = 2, tixCode=1133, tixPool="w";
insert into tickets set shoId = 2, tixCode=2144, tixPool="w";


insert into tickets set shoId = 3, tixCode= 553, tixPool="b";
insert into tickets set shoId = 3, tixCode=1444, tixPool="b";
insert into tickets set shoId = 3, tixCode=9965, tixPool="b";
insert into tickets set shoId = 3, tixCode=8676, tixPool="b";
insert into tickets set shoId = 3, tixCode=2347, tixPool="b";

insert into tickets set shoId = 3, tixCode=2385, tixPool="w";
insert into tickets set shoId = 3, tixCode= 199, tixPool="w";
insert into tickets set shoId = 3, tixCode=4844, tixPool="w";
insert into tickets set shoId = 3, tixCode=1133, tixPool="w";
insert into tickets set shoId = 3, tixCode=2024, tixPool="w";


