# Haunted Mines 2012 initial data
use hauntix;

insert into config set
  cfgName = "htx.version",
  cfgValue = "0.7";

insert into config set
  cfgName = "tax.rate",
  cfgValue = "0.039";


# Tickets
insert into products set
  prdName = "Regular Victim",
  prdCost = 1500,
  prdClass = "REG",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = false,   # Agent must select the show
  prdScreenPosition = 1;

insert into products set
  prdName = "Regular Victim",
  prdCost = 1500,
  prdClass = "REG",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = true,    # Autopicks the next available show
  prdScreenPosition = 2;


insert into products set
  prdName = "VIP Victim",
  prdCost = 2000,
  prdClass = "VIP",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = false,   # Agent must select the show
  prdScreenPosition = 4;

insert into products set
  prdName = "VIP Victim",
  prdCost = 2000,
  prdClass = "VIP",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = true,    # Autopicks the next available show
  prdScreenPosition = 5;


# Merchandise products
insert into products set
  prdName = "Beanie",
  prdCost = 1000,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 0;

insert into products set
  prdName = "Headband",
  prdCost = 1500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 3;

insert into products set
  prdName = "Cap",
  prdCost = 1500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 6;

insert into products set
  prdName = "T-Shirt",
  prdCost = 1500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 9;

insert into products set
  prdName = "Sweatpants",
  prdCost = 2000,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 12;

insert into products set
  prdName = "Hoodie",
  prdCost = 3500,
  prdIsTaxable = false,
  prdClass = "merchandise",
  prdScreenPosition = 15;


# Discounts
insert into discounts set
  dscName = "VIP Upgrade Credit",
  dscMethod = "FixedAmount",
  dscAmount = 1500,
  dscScreenPosition = 11;

insert into discounts set
  dscName = "Group Discount",
  dscMethod = "FixedAmount",
  dscAmount = 500,
  dscScreenPosition = 17;

insert into discounts set
  dscName = "Hero Discount",
  dscMethod = "FixedAmount",
  dscAmount = 300,
  dscScreenPosition = 23;


# Daily Shows - this year we are doing tickets for specific days
#   Thus one show for each day, for each class
#   Note:  setting shoId is optional, but it makes it easier when reading the d/b: 100s for REG, 200s for VIP
insert into shows set shoId=101, shoTime="2012-09-20 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="2:00:00";
insert into shows set shoId=102, shoTime="2012-09-21 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="4:00:00";
insert into shows set shoId=103, shoTime="2012-09-22 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="4:00:00";
insert into shows set shoId=104, shoTime="2012-09-27 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="2:00:00";
insert into shows set shoId=105, shoTime="2012-09-28 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="4:00:00";
insert into shows set shoId=106, shoTime="2012-09-29 19:30:00", shoClass="REG", shoName="Regular Victim", shoCost=1000, shoSellUntil="4:00:00";
insert into shows set shoId=107, shoTime="2012-10-04 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="2:30:00";
insert into shows set shoId=108, shoTime="2012-10-05 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="4:30:00";
insert into shows set shoId=109, shoTime="2012-10-06 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="4:30:00";
insert into shows set shoId=110, shoTime="2012-10-11 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="2:30:00";
insert into shows set shoId=111, shoTime="2012-10-12 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="4:30:00";
insert into shows set shoId=112, shoTime="2012-10-13 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="4:30:00";
insert into shows set shoId=113, shoTime="2012-10-18 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="2:30:00";
insert into shows set shoId=114, shoTime="2012-10-19 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="4:30:00";
insert into shows set shoId=115, shoTime="2012-10-20 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="4:30:00";
insert into shows set shoId=116, shoTime="2012-10-25 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="2:30:00";
insert into shows set shoId=117, shoTime="2012-10-26 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="4:30:00";
insert into shows set shoId=118, shoTime="2012-10-27 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=2000, shoSellUntil="4:30:00";
insert into shows set shoId=119, shoTime="2012-10-30 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="2:30:00";
insert into shows set shoId=120, shoTime="2012-10-31 19:00:00", shoClass="REG", shoName="Regular Victim", shoCost=1500, shoSellUntil="2:30:00";

insert into shows set shoId=201, shoTime="2012-09-20 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="2:00:00";
insert into shows set shoId=202, shoTime="2012-09-21 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="4:00:00";
insert into shows set shoId=203, shoTime="2012-09-22 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="4:00:00";
insert into shows set shoId=204, shoTime="2012-09-27 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="2:00:00";
insert into shows set shoId=205, shoTime="2012-09-28 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="4:00:00";
insert into shows set shoId=206, shoTime="2012-09-29 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil="4:00:00";
insert into shows set shoId=207, shoTime="2012-10-04 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="2:30:00";
insert into shows set shoId=208, shoTime="2012-10-05 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="4:30:00";
insert into shows set shoId=209, shoTime="2012-10-06 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="4:30:00";
insert into shows set shoId=210, shoTime="2012-10-11 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="2:30:00";
insert into shows set shoId=211, shoTime="2012-10-12 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="4:30:00";
insert into shows set shoId=212, shoTime="2012-10-13 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="4:30:00";
insert into shows set shoId=213, shoTime="2012-10-18 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="2:30:00";
insert into shows set shoId=214, shoTime="2012-10-19 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="4:30:00";
insert into shows set shoId=215, shoTime="2012-10-20 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="4:30:00";
insert into shows set shoId=216, shoTime="2012-10-25 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="2:30:00";
insert into shows set shoId=217, shoTime="2012-10-26 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="4:30:00";
insert into shows set shoId=218, shoTime="2012-10-27 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=3000, shoSellUntil="4:30:00";
insert into shows set shoId=219, shoTime="2012-10-30 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="2:30:00";
insert into shows set shoId=220, shoTime="2012-10-31 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil="2:30:00";

# To insert tickets, use htx-mktix, then htx-sync to balance to web

