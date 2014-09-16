# Haunted Mines 2014 initial data
use hauntix;

insert into config set
  cfgName = "htx.version",
  cfgValue = "0.8";

insert into config set
  cfgName = "tax.rate",
  cfgValue = "0.039";


# Tickets
insert into products set
  prdName = "Reg Victim",
  prdCost = 1300,
  prdClass = "REG",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = false,   # Agent must select the show
  prdScreenPosition = 1;

insert into products set
  prdName = "Reg Victim",
  prdCost = 1300,
  prdClass = "REG",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = true,    # Autopicks the next available show
  prdScreenPosition = 2;


insert into products set
  prdName = "VIP Victim",
  prdCost = 2500,
  prdClass = "VIP",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = false,   # Agent must select the show
  prdScreenPosition = 4;

insert into products set
  prdName = "VIP Victim",
  prdCost = 2500,
  prdClass = "VIP",
  prdWebVisible = true,
  prdIsTicket = true,
  prdIsDaily = true,
  prdIsNextAvail = true,    # Autopicks the next available show
  prdScreenPosition = 5;


insert into products set
  prdName = "Reg Early Days",
  prdCost = 1300,
  prdClass = "RES",
  prdWebVisible = false,
  prdIsTicket = true,
  prdScreenPosition = 10;

insert into products set
  prdName = "VIP Early Days",
  prdCost = 2000,
  prdClass = "VES",
  prdWebVisible = false,
  prdIsTicket = true,
  prdScreenPosition = 13;

insert into products set
  prdName = "Reg Any Day",
  prdCost = 2000,
  prdClass = "RAD",
  prdWebVisible = false,
  prdIsTicket = true,
  prdScreenPosition = 16;

insert into products set
  prdName = "VIP Any Day",
  prdCost = 3000,
  prdClass = "VAD",
  prdWebVisible = false,
  prdIsTicket = true,
  prdScreenPosition = 19;


#insert into products set
#  prdName = "Early Parade",
#  prdCost = 4500,
#  prdClass = "VEP",
#  prdWebVisible = false,
#  prdIsTicket = true,
#  prdScreenPosition = 22;

insert into products set
  prdName = "Parade of Haunts",
  prdCost = 5500,
  prdClass = "VFP",
  prdWebVisible = false,
  prdIsTicket = true,
  prdScreenPosition = 7;

# merch-like product
insert into products set
  prdName = "Cyclops Dome",
  prdCost = 500,
  prdClass = "CYD",
  prdWebVisible = false,
  prdIsTicket = false,
  prdScreenPosition = 26;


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
  dscAmount = 1300,                 # Change from 1300 to 1800 after Oct 9th
  dscScreenPosition = 11;

insert into discounts set
  dscName = "Hero Discount",
  dscMethod = "FixedAmount",
  dscAmount = 200,
  dscScreenPosition = 14;

insert into discounts set
  dscName = "Group 10+ Discount",
  dscMethod = "FixedAmount",
  dscAmount = 100,
  dscScreenPosition = 17;
insert into discounts set
  dscName = "Group 20+ Discount",
  dscMethod = "FixedAmount",
  dscAmount = 200,
  dscScreenPosition = 20;
insert into discounts set
  dscName = "Group 30+ Discount",
  dscMethod = "FixedAmount",
  dscAmount = 300,
  dscScreenPosition = 23;

# Other products
insert into products set
  prdName = "Haunt Donation",
  prdCost = 100,
  prdIsTaxable = false,
  prdClass = "donate",
  prdScreenPosition = 21;
insert into products set
  prdName = "Museum Donation",
  prdCost = 100,
  prdIsTaxable = false,
  prdClass = "donate",
  prdScreenPosition = 24;



# Practice night show
insert into shows set shoId=31 , shoTime="2014-09-13 20:00:00", shoClass="RTN", shoName="Reg Test Nite", shoCost= 9913, shoSellUntil=ADDTIME(shoTime, "0 2:00:00");
insert into shows set shoId=32 , shoTime="2014-09-13 20:00:00", shoClass="VTN", shoName="VIP Test Nite", shoCost=10913, shoSellUntil=ADDTIME(shoTime, "0 2:00:00");

# Special "any day" and "early season" tickets
insert into shows set shoId=51 , shoTime="2014-09-19 19:30:00", shoClass="RES", shoName="Reg Early Days", shoCost=1500, shoSellUntil="2014-10-09 23:59:59";
insert into shows set shoId=52 , shoTime="2014-09-19 19:30:00", shoClass="VES", shoName="VIP Early Days", shoCost=2200, shoSellUntil="2014-10-09 23:59:59";
insert into shows set shoId=71 , shoTime="2014-09-19 19:30:00", shoClass="RAD", shoName="Reg Any Day", shoCost=2000, shoSellUntil="2014-11-01 23:59:59";
insert into shows set shoId=72 , shoTime="2014-09-19 19:30:00", shoClass="VAD", shoName="VIP Any Day", shoCost=2700, shoSellUntil="2014-11-01 23:59:59";

# Parade of Haunts shows
#insert into shows set shoId=91 , shoTime="2014-09-19 19:30:00", shoClass="VEP", shoName="Early #Parade", shoCost=4500, shoSellUntil="2014-11-01 23:59:59";
insert into shows set shoId=92 , shoTime="2014-09-19 19:30:00", shoClass="VFP", shoName="Parade of Haunts", shoCost=5500, shoSellUntil="2014-11-01 23:59:59";


# Daily Shows - we are doing tickets for specific days again this year
#   Thus one show for each day, for each class
#   Note:  setting shoId is optional, but it makes it easier when reading the d/b: 
#   The formant is 100's for REG, 200's for VIP

# Low-price REG
insert into shows set shoId=101, shoTime="2014-09-19 19:30:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=102, shoTime="2014-09-20 19:30:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=103, shoTime="2014-09-26 19:30:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=104, shoTime="2014-09-27 19:30:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=105, shoTime="2014-10-02 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=106, shoTime="2014-10-03 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=107, shoTime="2014-10-04 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=108, shoTime="2014-10-09 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1300, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");

# Low-price VIP
insert into shows set shoId=201, shoTime="2014-09-19 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=202, shoTime="2014-09-20 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=203, shoTime="2014-09-26 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=204, shoTime="2014-09-27 19:30:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:00:00");
insert into shows set shoId=205, shoTime="2014-10-02 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=206, shoTime="2014-10-03 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=207, shoTime="2014-10-04 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=208, shoTime="2014-10-09 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2000, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");

# Full-price REG
insert into shows set shoId=109, shoTime="2014-10-10 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=110, shoTime="2014-10-11 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=111, shoTime="2014-10-16 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=112, shoTime="2014-10-17 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=113, shoTime="2014-10-18 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=114, shoTime="2014-10-19 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=115, shoTime="2014-10-22 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=116, shoTime="2014-10-23 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=117, shoTime="2014-10-24 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=118, shoTime="2014-10-25 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=119, shoTime="2014-10-26 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=120, shoTime="2014-10-29 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=121, shoTime="2014-10-30 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=122, shoTime="2014-10-31 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=123, shoTime="2014-11-01 19:00:00", shoClass="REG", shoName="Reg Victim", shoCost=1800, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");

# Full-price VIP
insert into shows set shoId=209, shoTime="2014-10-10 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=210, shoTime="2014-10-11 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=211, shoTime="2014-10-16 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=212, shoTime="2014-10-17 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=213, shoTime="2014-10-18 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=214, shoTime="2014-10-19 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=215, shoTime="2014-10-22 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=216, shoTime="2014-10-23 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=217, shoTime="2014-10-24 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=218, shoTime="2014-10-25 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=219, shoTime="2014-10-26 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 2:30:00");
insert into shows set shoId=220, shoTime="2014-10-29 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=221, shoTime="2014-10-30 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=222, shoTime="2014-10-31 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");
insert into shows set shoId=223, shoTime="2014-11-01 19:00:00", shoClass="VIP", shoName="VIP Victim", shoCost=2500, shoSellUntil=ADDTIME(shoTime, "0 4:30:00");

# To insert tickets, use htx-mktix, then htx-sync to balance to web

