# Test data for the hauntix database
use hauntix;

insert into config set
  cfgName = "htx.version",
  cfgValue = "0.2";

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
  prdClass = "WMMI",
  prdIsTicket = true,
  prdScreenPosition = 8;

insert into products set
  prdName = "VIP Upgrade",
  prdCost = 500,
  prdClass = "VIP",
  prdIsTicket = true,
  prdScreenPosition = 11;

insert into products set
  prdName = "Regular Timed",
  prdCost = 1300,
  prdClass = "REG",
  prdIsTicket = true,
  prdIsTimed = true;
#  prdScreenPosition = 9;

insert into products set
  prdName = "VIP Timed",
  prdCost = 1800,
  prdClass = "VIP",
  prdIsTicket = true,
  prdIsTimed = true;
#  prdScreenPosition = 12;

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



insert into shows set shoTime = "2010-10-01 19:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 19:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 20:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 20:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 20:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 20:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 21:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 21:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 21:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 21:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 22:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 22:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 22:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 22:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 23:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 23:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-01 23:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-01 23:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-02 19:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 19:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 20:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 20:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 20:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 20:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 21:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 21:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 21:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 21:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 22:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 22:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 22:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 22:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 23:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 23:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-02 23:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-02 23:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-03 19:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-03 19:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-03 20:00:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-03 20:00:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-03 20:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-03 20:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-03 21:00:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-03 21:00:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-03 21:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-03 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-08 19:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 19:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 20:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 20:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 20:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 20:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 21:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 21:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 21:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 21:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 22:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 22:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 22:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 22:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 23:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 23:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-08 23:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-08 23:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-09 19:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 19:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 20:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 20:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 20:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 20:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 21:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 21:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 21:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 21:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 22:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 22:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 22:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 22:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 23:00:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 23:00:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-09 23:30:00", shoClass = "REG", shoCost = 1500, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-09 23:30:00", shoClass = "VIP", shoCost = 2000, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-10 19:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-10 19:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-10 20:00:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-10 20:00:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-10 20:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-10 20:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-10 21:00:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-10 21:00:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-10 21:30:00", shoClass = "REG", shoCost = 1300, shoCapBoo =  50, shoCapWeb = 25;
insert into shows set shoTime = "2010-10-10 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-10-15 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-16 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-17 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-22 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-23 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-24 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-25 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-26 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-27 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-28 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-29 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-30 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;
insert into shows set shoTime = "2010-10-31 21:30:00", shoClass = "VIP", shoCost = 1800, shoCapBoo =  15, shoCapWeb = 10;

insert into shows set shoTime = "2010-07-04 21:30:00", shoClass = "REG", shoCost = 2750, shoCapBoo =  30, shoCapWeb =  0, shoName="Independence";
insert into shows set shoTime = "2010-07-04 21:30:00", shoClass = "VIP", shoCost = 4950, shoCapBoo =  20, shoCapWeb =  0, shoName="Independence";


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
insert into tickets set shoId = 1, tixCode= 109, tixPool="w";
insert into tickets set shoId = 1, tixCode=4844, tixPool="w";
insert into tickets set shoId = 1, tixCode=1113, tixPool="w";
insert into tickets set shoId = 1, tixCode=2044, tixPool="w";

insert into tickets set shoId = 2, tixCode=4884, tixPool="b";
insert into tickets set shoId = 2, tixCode=8289, tixPool="b";
insert into tickets set shoId = 2, tixCode=1335, tixPool="b";
insert into tickets set shoId = 2, tixCode=5522, tixPool="b";
insert into tickets set shoId = 2, tixCode=   7, tixPool="b";
insert into tickets set shoId = 2, tixCode=1235, tixPool="b";
insert into tickets set shoId = 2, tixCode=1255, tixPool="b";
insert into tickets set shoId = 2, tixCode=3713, tixPool="b";
insert into tickets set shoId = 2, tixCode=7713, tixPool="b";
insert into tickets set shoId = 2, tixCode=6778, tixPool="b";

insert into tickets set shoId = 2, tixCode=1453, tixPool="w";
insert into tickets set shoId = 2, tixCode=1233, tixPool="w";
insert into tickets set shoId = 2, tixCode=2344, tixPool="w";
insert into tickets set shoId = 2, tixCode=1314, tixPool="w";
insert into tickets set shoId = 2, tixCode=9908, tixPool="w";
insert into tickets set shoId = 2, tixCode=0404, tixPool="w";
insert into tickets set shoId = 2, tixCode=2341, tixPool="w";
insert into tickets set shoId = 2, tixCode=5665, tixPool="w";
insert into tickets set shoId = 2, tixCode=3455, tixPool="w";
insert into tickets set shoId = 2, tixCode=4667, tixPool="w";

insert into tickets set shoId = 3, tixCode=1312, tixPool="b";
insert into tickets set shoId = 3, tixCode=3156, tixPool="b";
insert into tickets set shoId = 3, tixCode=4413, tixPool="b";
insert into tickets set shoId = 3, tixCode=7613, tixPool="b";
insert into tickets set shoId = 3, tixCode=1233, tixPool="b";
insert into tickets set shoId = 3, tixCode= 550, tixPool="b";
insert into tickets set shoId = 3, tixCode=1440, tixPool="b";
insert into tickets set shoId = 3, tixCode=9962, tixPool="b";
insert into tickets set shoId = 3, tixCode=8672, tixPool="b";
insert into tickets set shoId = 3, tixCode=2344, tixPool="b";

insert into tickets set shoId = 3, tixCode=2222, tixPool="w";
insert into tickets set shoId = 3, tixCode=2444, tixPool="w";
insert into tickets set shoId = 3, tixCode=9585, tixPool="w";
insert into tickets set shoId = 3, tixCode=8557, tixPool="w";
insert into tickets set shoId = 3, tixCode=4584, tixPool="w";
insert into tickets set shoId = 3, tixCode=2345, tixPool="w";
insert into tickets set shoId = 3, tixCode= 109, tixPool="w";
insert into tickets set shoId = 3, tixCode=4844, tixPool="w";
insert into tickets set shoId = 3, tixCode=1113, tixPool="w";
insert into tickets set shoId = 3, tixCode=2044, tixPool="w";

insert into tickets set shoId = 4, tixCode=4884, tixPool="b";
insert into tickets set shoId = 4, tixCode=8289, tixPool="b";
insert into tickets set shoId = 4, tixCode=1335, tixPool="b";
insert into tickets set shoId = 4, tixCode=5522, tixPool="b";
insert into tickets set shoId = 4, tixCode=   7, tixPool="b";
insert into tickets set shoId = 4, tixCode=1235, tixPool="b";
insert into tickets set shoId = 4, tixCode=1255, tixPool="b";
insert into tickets set shoId = 4, tixCode=3713, tixPool="b";
insert into tickets set shoId = 4, tixCode=7713, tixPool="b";
insert into tickets set shoId = 4, tixCode=6778, tixPool="b";

insert into tickets set shoId = 4, tixCode=1453, tixPool="w";
insert into tickets set shoId = 4, tixCode=1233, tixPool="w";
insert into tickets set shoId = 4, tixCode=2344, tixPool="w";
insert into tickets set shoId = 4, tixCode=1314, tixPool="w";
insert into tickets set shoId = 4, tixCode=9908, tixPool="w";
insert into tickets set shoId = 4, tixCode=0404, tixPool="w";
insert into tickets set shoId = 4, tixCode=2341, tixPool="w";
insert into tickets set shoId = 4, tixCode=5665, tixPool="w";
insert into tickets set shoId = 4, tixCode=3455, tixPool="w";
insert into tickets set shoId = 4, tixCode=4667, tixPool="w";

insert into tickets set shoId = 5, tixCode=1312, tixPool="b";
insert into tickets set shoId = 5, tixCode=3156, tixPool="b";
insert into tickets set shoId = 5, tixCode=4413, tixPool="b";
insert into tickets set shoId = 5, tixCode=7613, tixPool="b";
insert into tickets set shoId = 5, tixCode=1233, tixPool="b";
insert into tickets set shoId = 5, tixCode= 550, tixPool="b";
insert into tickets set shoId = 5, tixCode=1440, tixPool="b";
insert into tickets set shoId = 5, tixCode=9962, tixPool="b";
insert into tickets set shoId = 5, tixCode=8672, tixPool="b";
insert into tickets set shoId = 5, tixCode=2344, tixPool="b";

insert into tickets set shoId = 5, tixCode=2222, tixPool="w";
insert into tickets set shoId = 5, tixCode=2444, tixPool="w";
insert into tickets set shoId = 5, tixCode=9585, tixPool="w";
insert into tickets set shoId = 5, tixCode=8557, tixPool="w";
insert into tickets set shoId = 5, tixCode=4584, tixPool="w";
insert into tickets set shoId = 5, tixCode=2345, tixPool="w";
insert into tickets set shoId = 5, tixCode= 109, tixPool="w";
insert into tickets set shoId = 5, tixCode=4844, tixPool="w";
insert into tickets set shoId = 5, tixCode=1113, tixPool="w";
insert into tickets set shoId = 5, tixCode=2044, tixPool="w";

insert into tickets set shoId = 6, tixCode=4884, tixPool="b";
insert into tickets set shoId = 6, tixCode=8289, tixPool="b";
insert into tickets set shoId = 6, tixCode=1335, tixPool="b";
insert into tickets set shoId = 6, tixCode=5522, tixPool="b";
insert into tickets set shoId = 6, tixCode=   7, tixPool="b";
insert into tickets set shoId = 6, tixCode=1235, tixPool="b";
insert into tickets set shoId = 6, tixCode=1255, tixPool="b";
insert into tickets set shoId = 6, tixCode=3713, tixPool="b";
insert into tickets set shoId = 6, tixCode=7713, tixPool="b";
insert into tickets set shoId = 6, tixCode=6778, tixPool="b";

insert into tickets set shoId = 6, tixCode=1453, tixPool="w";
insert into tickets set shoId = 6, tixCode=1233, tixPool="w";
insert into tickets set shoId = 6, tixCode=2344, tixPool="w";
insert into tickets set shoId = 6, tixCode=1314, tixPool="w";
insert into tickets set shoId = 6, tixCode=9908, tixPool="w";
insert into tickets set shoId = 6, tixCode=0404, tixPool="w";
insert into tickets set shoId = 6, tixCode=2341, tixPool="w";
insert into tickets set shoId = 6, tixCode=5665, tixPool="w";
insert into tickets set shoId = 6, tixCode=3455, tixPool="w";
insert into tickets set shoId = 6, tixCode=4667, tixPool="w";

insert into tickets set shoId = 7, tixCode=1312, tixPool="b";
insert into tickets set shoId = 7, tixCode=3156, tixPool="b";
insert into tickets set shoId = 7, tixCode=4413, tixPool="b";
insert into tickets set shoId = 7, tixCode=7613, tixPool="b";
insert into tickets set shoId = 7, tixCode=1233, tixPool="b";
insert into tickets set shoId = 7, tixCode= 550, tixPool="b";
insert into tickets set shoId = 7, tixCode=1440, tixPool="b";
insert into tickets set shoId = 7, tixCode=9962, tixPool="b";
insert into tickets set shoId = 7, tixCode=8672, tixPool="b";
insert into tickets set shoId = 7, tixCode=2344, tixPool="b";

insert into tickets set shoId = 7, tixCode=2222, tixPool="w";
insert into tickets set shoId = 7, tixCode=2444, tixPool="w";
insert into tickets set shoId = 7, tixCode=9585, tixPool="w";
insert into tickets set shoId = 7, tixCode=8557, tixPool="w";
insert into tickets set shoId = 7, tixCode=4584, tixPool="w";
insert into tickets set shoId = 7, tixCode=2345, tixPool="w";
insert into tickets set shoId = 7, tixCode= 109, tixPool="w";
insert into tickets set shoId = 7, tixCode=4844, tixPool="w";
insert into tickets set shoId = 7, tixCode=1113, tixPool="w";
insert into tickets set shoId = 7, tixCode=2044, tixPool="w";

insert into tickets set shoId = 8, tixCode=4884, tixPool="b";
insert into tickets set shoId = 8, tixCode=8289, tixPool="b";
insert into tickets set shoId = 8, tixCode=1335, tixPool="b";
insert into tickets set shoId = 8, tixCode=5522, tixPool="b";
insert into tickets set shoId = 8, tixCode=   7, tixPool="b";
insert into tickets set shoId = 8, tixCode=1235, tixPool="b";
insert into tickets set shoId = 8, tixCode=1255, tixPool="b";
insert into tickets set shoId = 8, tixCode=3713, tixPool="b";
insert into tickets set shoId = 8, tixCode=7713, tixPool="b";
insert into tickets set shoId = 8, tixCode=6778, tixPool="b";

insert into tickets set shoId = 8, tixCode=1453, tixPool="w";
insert into tickets set shoId = 8, tixCode=1233, tixPool="w";
insert into tickets set shoId = 8, tixCode=2344, tixPool="w";
insert into tickets set shoId = 8, tixCode=1314, tixPool="w";
insert into tickets set shoId = 8, tixCode=9908, tixPool="w";
insert into tickets set shoId = 8, tixCode=0404, tixPool="w";
insert into tickets set shoId = 8, tixCode=2341, tixPool="w";
insert into tickets set shoId = 8, tixCode=5665, tixPool="w";
insert into tickets set shoId = 8, tixCode=3455, tixPool="w";
insert into tickets set shoId = 8, tixCode=4667, tixPool="w";


insert into tickets set shoId = 21, tixCode=1312, tixPool="b";
insert into tickets set shoId = 21, tixCode=3156, tixPool="b";
insert into tickets set shoId = 21, tixCode=4413, tixPool="b";
insert into tickets set shoId = 21, tixCode=7613, tixPool="b";
insert into tickets set shoId = 21, tixCode=1233, tixPool="b";
insert into tickets set shoId = 21, tixCode= 550, tixPool="b";
insert into tickets set shoId = 21, tixCode=1440, tixPool="b";
insert into tickets set shoId = 21, tixCode=9962, tixPool="b";
insert into tickets set shoId = 21, tixCode=8672, tixPool="b";
insert into tickets set shoId = 21, tixCode=2344, tixPool="b";

insert into tickets set shoId = 21, tixCode=2222, tixPool="w";
insert into tickets set shoId = 21, tixCode=2444, tixPool="w";
insert into tickets set shoId = 21, tixCode=9585, tixPool="w";
insert into tickets set shoId = 21, tixCode=8557, tixPool="w";
insert into tickets set shoId = 21, tixCode=4584, tixPool="w";
insert into tickets set shoId = 21, tixCode=2345, tixPool="w";
insert into tickets set shoId = 21, tixCode= 109, tixPool="w";
insert into tickets set shoId = 21, tixCode=4844, tixPool="w";
insert into tickets set shoId = 21, tixCode=1113, tixPool="w";
insert into tickets set shoId = 21, tixCode=2044, tixPool="w";

insert into tickets set shoId = 22, tixCode=4884, tixPool="b";
insert into tickets set shoId = 22, tixCode=8289, tixPool="b";
insert into tickets set shoId = 22, tixCode=1335, tixPool="b";
insert into tickets set shoId = 22, tixCode=5522, tixPool="b";
insert into tickets set shoId = 22, tixCode=   7, tixPool="b";
insert into tickets set shoId = 22, tixCode=1235, tixPool="b";
insert into tickets set shoId = 22, tixCode=1255, tixPool="b";
insert into tickets set shoId = 22, tixCode=3713, tixPool="b";
insert into tickets set shoId = 22, tixCode=7713, tixPool="b";
insert into tickets set shoId = 22, tixCode=6778, tixPool="b";

insert into tickets set shoId = 22, tixCode=1453, tixPool="w";
insert into tickets set shoId = 22, tixCode=1233, tixPool="w";
insert into tickets set shoId = 22, tixCode=2344, tixPool="w";
insert into tickets set shoId = 22, tixCode=1314, tixPool="w";
insert into tickets set shoId = 22, tixCode=9908, tixPool="w";
insert into tickets set shoId = 22, tixCode=0404, tixPool="w";
insert into tickets set shoId = 22, tixCode=2341, tixPool="w";
insert into tickets set shoId = 22, tixCode=5665, tixPool="w";
insert into tickets set shoId = 22, tixCode=3455, tixPool="w";
insert into tickets set shoId = 22, tixCode=4667, tixPool="w";

insert into tickets set shoId = 23, tixCode=1312, tixPool="b";
insert into tickets set shoId = 23, tixCode=3156, tixPool="b";
insert into tickets set shoId = 23, tixCode=4413, tixPool="b";
insert into tickets set shoId = 23, tixCode=7613, tixPool="b";
insert into tickets set shoId = 23, tixCode=1233, tixPool="b";
insert into tickets set shoId = 23, tixCode= 550, tixPool="b";
insert into tickets set shoId = 23, tixCode=1440, tixPool="b";
insert into tickets set shoId = 23, tixCode=9962, tixPool="b";
insert into tickets set shoId = 23, tixCode=8672, tixPool="b";
insert into tickets set shoId = 23, tixCode=2344, tixPool="b";

insert into tickets set shoId = 23, tixCode=2222, tixPool="w";
insert into tickets set shoId = 23, tixCode=2444, tixPool="w";
insert into tickets set shoId = 23, tixCode=9585, tixPool="w";
insert into tickets set shoId = 23, tixCode=8557, tixPool="w";
insert into tickets set shoId = 23, tixCode=4584, tixPool="w";
insert into tickets set shoId = 23, tixCode=2345, tixPool="w";
insert into tickets set shoId = 23, tixCode= 109, tixPool="w";
insert into tickets set shoId = 23, tixCode=4844, tixPool="w";
insert into tickets set shoId = 23, tixCode=1113, tixPool="w";
insert into tickets set shoId = 23, tixCode=2044, tixPool="w";

insert into tickets set shoId = 24, tixCode=4884, tixPool="b";
insert into tickets set shoId = 24, tixCode=8289, tixPool="b";
insert into tickets set shoId = 24, tixCode=1335, tixPool="b";
insert into tickets set shoId = 24, tixCode=5522, tixPool="b";
insert into tickets set shoId = 24, tixCode=   7, tixPool="b";
insert into tickets set shoId = 24, tixCode=1235, tixPool="b";
insert into tickets set shoId = 24, tixCode=1255, tixPool="b";
insert into tickets set shoId = 24, tixCode=3713, tixPool="b";
insert into tickets set shoId = 24, tixCode=7713, tixPool="b";
insert into tickets set shoId = 24, tixCode=6778, tixPool="b";

insert into tickets set shoId = 24, tixCode=1453, tixPool="w";
insert into tickets set shoId = 24, tixCode=1233, tixPool="w";
insert into tickets set shoId = 24, tixCode=2344, tixPool="w";
insert into tickets set shoId = 24, tixCode=1314, tixPool="w";
insert into tickets set shoId = 24, tixCode=9908, tixPool="w";
insert into tickets set shoId = 24, tixCode=0404, tixPool="w";
insert into tickets set shoId = 24, tixCode=2341, tixPool="w";
insert into tickets set shoId = 24, tixCode=5665, tixPool="w";
insert into tickets set shoId = 24, tixCode=3455, tixPool="w";
insert into tickets set shoId = 24, tixCode=4667, tixPool="w";

insert into tickets set shoId = 25, tixCode=1312, tixPool="b";
insert into tickets set shoId = 25, tixCode=3156, tixPool="b";
insert into tickets set shoId = 25, tixCode=4413, tixPool="b";
insert into tickets set shoId = 25, tixCode=7613, tixPool="b";
insert into tickets set shoId = 25, tixCode=1233, tixPool="b";
insert into tickets set shoId = 25, tixCode= 550, tixPool="b";
insert into tickets set shoId = 25, tixCode=1440, tixPool="b";
insert into tickets set shoId = 25, tixCode=9962, tixPool="b";
insert into tickets set shoId = 25, tixCode=8672, tixPool="b";
insert into tickets set shoId = 25, tixCode=2344, tixPool="b";

insert into tickets set shoId = 25, tixCode=2222, tixPool="w";
insert into tickets set shoId = 25, tixCode=2444, tixPool="w";
insert into tickets set shoId = 25, tixCode=9585, tixPool="w";
insert into tickets set shoId = 25, tixCode=8557, tixPool="w";
insert into tickets set shoId = 25, tixCode=4584, tixPool="w";
insert into tickets set shoId = 25, tixCode=2345, tixPool="w";
insert into tickets set shoId = 25, tixCode= 109, tixPool="w";
insert into tickets set shoId = 25, tixCode=4844, tixPool="w";
insert into tickets set shoId = 25, tixCode=1113, tixPool="w";
insert into tickets set shoId = 25, tixCode=2044, tixPool="w";

insert into tickets set shoId = 26, tixCode=4884, tixPool="b";
insert into tickets set shoId = 26, tixCode=8289, tixPool="b";
insert into tickets set shoId = 26, tixCode=1335, tixPool="b";
insert into tickets set shoId = 26, tixCode=5522, tixPool="b";
insert into tickets set shoId = 26, tixCode=   7, tixPool="b";
insert into tickets set shoId = 26, tixCode=1235, tixPool="b";
insert into tickets set shoId = 26, tixCode=1255, tixPool="b";
insert into tickets set shoId = 26, tixCode=3713, tixPool="b";
insert into tickets set shoId = 26, tixCode=7713, tixPool="b";
insert into tickets set shoId = 26, tixCode=6778, tixPool="b";

insert into tickets set shoId = 26, tixCode=1453, tixPool="w";
insert into tickets set shoId = 26, tixCode=1233, tixPool="w";
insert into tickets set shoId = 26, tixCode=2344, tixPool="w";
insert into tickets set shoId = 26, tixCode=1314, tixPool="w";
insert into tickets set shoId = 26, tixCode=9908, tixPool="w";
insert into tickets set shoId = 26, tixCode=0404, tixPool="w";
insert into tickets set shoId = 26, tixCode=2341, tixPool="w";
insert into tickets set shoId = 26, tixCode=5665, tixPool="w";
insert into tickets set shoId = 26, tixCode=3455, tixPool="w";
insert into tickets set shoId = 26, tixCode=4667, tixPool="w";

insert into tickets set shoId = 27, tixCode=1312, tixPool="b";
insert into tickets set shoId = 27, tixCode=3156, tixPool="b";
insert into tickets set shoId = 27, tixCode=4413, tixPool="b";
insert into tickets set shoId = 27, tixCode=7613, tixPool="b";
insert into tickets set shoId = 27, tixCode=1233, tixPool="b";
insert into tickets set shoId = 27, tixCode= 550, tixPool="b";
insert into tickets set shoId = 27, tixCode=1440, tixPool="b";
insert into tickets set shoId = 27, tixCode=9962, tixPool="b";
insert into tickets set shoId = 27, tixCode=8672, tixPool="b";
insert into tickets set shoId = 27, tixCode=2344, tixPool="b";

insert into tickets set shoId = 27, tixCode=2222, tixPool="w";
insert into tickets set shoId = 27, tixCode=2444, tixPool="w";
insert into tickets set shoId = 27, tixCode=9585, tixPool="w";
insert into tickets set shoId = 27, tixCode=8557, tixPool="w";
insert into tickets set shoId = 27, tixCode=4584, tixPool="w";
insert into tickets set shoId = 27, tixCode=2345, tixPool="w";
insert into tickets set shoId = 27, tixCode= 109, tixPool="w";
insert into tickets set shoId = 27, tixCode=4844, tixPool="w";
insert into tickets set shoId = 27, tixCode=1113, tixPool="w";
insert into tickets set shoId = 27, tixCode=2044, tixPool="w";

insert into tickets set shoId = 28, tixCode=4884, tixPool="b";
insert into tickets set shoId = 28, tixCode=8289, tixPool="b";
insert into tickets set shoId = 28, tixCode=1335, tixPool="b";
insert into tickets set shoId = 28, tixCode=5522, tixPool="b";
insert into tickets set shoId = 28, tixCode=   7, tixPool="b";
insert into tickets set shoId = 28, tixCode=1235, tixPool="b";
insert into tickets set shoId = 28, tixCode=1255, tixPool="b";
insert into tickets set shoId = 28, tixCode=3713, tixPool="b";
insert into tickets set shoId = 28, tixCode=7713, tixPool="b";
insert into tickets set shoId = 28, tixCode=6778, tixPool="b";

insert into tickets set shoId = 28, tixCode=1453, tixPool="w";
insert into tickets set shoId = 28, tixCode=1233, tixPool="w";
insert into tickets set shoId = 28, tixCode=2344, tixPool="w";
insert into tickets set shoId = 28, tixCode=1314, tixPool="w";
insert into tickets set shoId = 28, tixCode=9908, tixPool="w";
insert into tickets set shoId = 28, tixCode=0404, tixPool="w";
insert into tickets set shoId = 28, tixCode=2341, tixPool="w";
insert into tickets set shoId = 28, tixCode=5665, tixPool="w";
insert into tickets set shoId = 28, tixCode=3455, tixPool="w";
insert into tickets set shoId = 28, tixCode=4667, tixPool="w";


insert into tickets set shoId = 41, tixCode=1312, tixPool="b";
insert into tickets set shoId = 41, tixCode=3156, tixPool="b";
insert into tickets set shoId = 41, tixCode=4413, tixPool="b";
insert into tickets set shoId = 41, tixCode=7613, tixPool="b";
insert into tickets set shoId = 41, tixCode=1233, tixPool="b";
insert into tickets set shoId = 41, tixCode= 550, tixPool="b";
insert into tickets set shoId = 41, tixCode=1440, tixPool="b";
insert into tickets set shoId = 41, tixCode=9962, tixPool="b";
insert into tickets set shoId = 41, tixCode=8672, tixPool="b";
insert into tickets set shoId = 41, tixCode=2344, tixPool="b";

insert into tickets set shoId = 41, tixCode=2222, tixPool="w";
insert into tickets set shoId = 41, tixCode=2444, tixPool="w";
insert into tickets set shoId = 41, tixCode=9585, tixPool="w";
insert into tickets set shoId = 41, tixCode=8557, tixPool="w";
insert into tickets set shoId = 41, tixCode=4584, tixPool="w";
insert into tickets set shoId = 41, tixCode=2345, tixPool="w";
insert into tickets set shoId = 41, tixCode= 109, tixPool="w";
insert into tickets set shoId = 41, tixCode=4844, tixPool="w";
insert into tickets set shoId = 41, tixCode=1113, tixPool="w";
insert into tickets set shoId = 41, tixCode=2044, tixPool="w";

insert into tickets set shoId = 42, tixCode=4884, tixPool="b";
insert into tickets set shoId = 42, tixCode=8289, tixPool="b";
insert into tickets set shoId = 42, tixCode=1335, tixPool="b";
insert into tickets set shoId = 42, tixCode=5522, tixPool="b";
insert into tickets set shoId = 42, tixCode=   7, tixPool="b";
insert into tickets set shoId = 42, tixCode=1235, tixPool="b";
insert into tickets set shoId = 42, tixCode=1255, tixPool="b";
insert into tickets set shoId = 42, tixCode=3713, tixPool="b";
insert into tickets set shoId = 42, tixCode=7713, tixPool="b";
insert into tickets set shoId = 42, tixCode=6778, tixPool="b";

insert into tickets set shoId = 42, tixCode=1453, tixPool="w";
insert into tickets set shoId = 42, tixCode=1233, tixPool="w";
insert into tickets set shoId = 42, tixCode=2344, tixPool="w";
insert into tickets set shoId = 42, tixCode=1314, tixPool="w";
insert into tickets set shoId = 42, tixCode=9908, tixPool="w";
insert into tickets set shoId = 42, tixCode=0404, tixPool="w";
insert into tickets set shoId = 42, tixCode=2341, tixPool="w";
insert into tickets set shoId = 42, tixCode=5665, tixPool="w";
insert into tickets set shoId = 42, tixCode=3455, tixPool="w";
insert into tickets set shoId = 42, tixCode=4667, tixPool="w";

insert into tickets set shoId = 43, tixCode=1312, tixPool="b";
insert into tickets set shoId = 43, tixCode=3156, tixPool="b";
insert into tickets set shoId = 43, tixCode=4413, tixPool="b";
insert into tickets set shoId = 43, tixCode=7613, tixPool="b";
insert into tickets set shoId = 43, tixCode=1233, tixPool="b";
insert into tickets set shoId = 43, tixCode= 550, tixPool="b";
insert into tickets set shoId = 43, tixCode=1440, tixPool="b";
insert into tickets set shoId = 43, tixCode=9962, tixPool="b";
insert into tickets set shoId = 43, tixCode=8672, tixPool="b";
insert into tickets set shoId = 43, tixCode=2344, tixPool="b";

insert into tickets set shoId = 43, tixCode=2222, tixPool="w";
insert into tickets set shoId = 43, tixCode=2444, tixPool="w";
insert into tickets set shoId = 43, tixCode=9585, tixPool="w";
insert into tickets set shoId = 43, tixCode=8557, tixPool="w";
insert into tickets set shoId = 43, tixCode=4584, tixPool="w";
insert into tickets set shoId = 43, tixCode=2345, tixPool="w";
insert into tickets set shoId = 43, tixCode= 109, tixPool="w";
insert into tickets set shoId = 43, tixCode=4844, tixPool="w";
insert into tickets set shoId = 43, tixCode=1113, tixPool="w";
insert into tickets set shoId = 43, tixCode=2044, tixPool="w";

insert into tickets set shoId = 44, tixCode=4884, tixPool="b";
insert into tickets set shoId = 44, tixCode=8289, tixPool="b";
insert into tickets set shoId = 44, tixCode=1335, tixPool="b";
insert into tickets set shoId = 44, tixCode=5522, tixPool="b";
insert into tickets set shoId = 44, tixCode=   7, tixPool="b";
insert into tickets set shoId = 44, tixCode=1235, tixPool="b";
insert into tickets set shoId = 44, tixCode=1255, tixPool="b";
insert into tickets set shoId = 44, tixCode=3713, tixPool="b";
insert into tickets set shoId = 44, tixCode=7713, tixPool="b";
insert into tickets set shoId = 44, tixCode=6778, tixPool="b";

insert into tickets set shoId = 44, tixCode=1453, tixPool="w";
insert into tickets set shoId = 44, tixCode=1233, tixPool="w";
insert into tickets set shoId = 44, tixCode=2344, tixPool="w";
insert into tickets set shoId = 44, tixCode=1314, tixPool="w";
insert into tickets set shoId = 44, tixCode=9908, tixPool="w";
insert into tickets set shoId = 44, tixCode=0404, tixPool="w";
insert into tickets set shoId = 44, tixCode=2341, tixPool="w";
insert into tickets set shoId = 44, tixCode=5665, tixPool="w";
insert into tickets set shoId = 44, tixCode=3455, tixPool="w";
insert into tickets set shoId = 44, tixCode=4667, tixPool="w";

insert into tickets set shoId = 45, tixCode=1312, tixPool="b";
insert into tickets set shoId = 45, tixCode=3156, tixPool="b";
insert into tickets set shoId = 45, tixCode=4413, tixPool="b";
insert into tickets set shoId = 45, tixCode=7613, tixPool="b";
insert into tickets set shoId = 45, tixCode=1233, tixPool="b";
insert into tickets set shoId = 45, tixCode= 550, tixPool="b";
insert into tickets set shoId = 45, tixCode=1440, tixPool="b";
insert into tickets set shoId = 45, tixCode=9962, tixPool="b";
insert into tickets set shoId = 45, tixCode=8672, tixPool="b";
insert into tickets set shoId = 45, tixCode=2344, tixPool="b";

insert into tickets set shoId = 45, tixCode=2222, tixPool="w";
insert into tickets set shoId = 45, tixCode=2444, tixPool="w";
insert into tickets set shoId = 45, tixCode=9585, tixPool="w";
insert into tickets set shoId = 45, tixCode=8557, tixPool="w";
insert into tickets set shoId = 45, tixCode=4584, tixPool="w";
insert into tickets set shoId = 45, tixCode=2345, tixPool="w";
insert into tickets set shoId = 45, tixCode= 109, tixPool="w";
insert into tickets set shoId = 45, tixCode=4844, tixPool="w";
insert into tickets set shoId = 45, tixCode=1113, tixPool="w";
insert into tickets set shoId = 45, tixCode=2044, tixPool="w";

insert into tickets set shoId = 46, tixCode=4884, tixPool="b";
insert into tickets set shoId = 46, tixCode=8289, tixPool="b";
insert into tickets set shoId = 46, tixCode=1335, tixPool="b";
insert into tickets set shoId = 46, tixCode=5522, tixPool="b";
insert into tickets set shoId = 46, tixCode=   7, tixPool="b";
insert into tickets set shoId = 46, tixCode=1235, tixPool="b";
insert into tickets set shoId = 46, tixCode=1255, tixPool="b";
insert into tickets set shoId = 46, tixCode=3713, tixPool="b";
insert into tickets set shoId = 46, tixCode=7713, tixPool="b";
insert into tickets set shoId = 46, tixCode=6778, tixPool="b";

insert into tickets set shoId = 46, tixCode=1453, tixPool="w";
insert into tickets set shoId = 46, tixCode=1233, tixPool="w";
insert into tickets set shoId = 46, tixCode=2344, tixPool="w";
insert into tickets set shoId = 46, tixCode=1314, tixPool="w";
insert into tickets set shoId = 46, tixCode=9908, tixPool="w";
insert into tickets set shoId = 46, tixCode=0404, tixPool="w";
insert into tickets set shoId = 46, tixCode=2341, tixPool="w";
insert into tickets set shoId = 46, tixCode=5665, tixPool="w";
insert into tickets set shoId = 46, tixCode=3455, tixPool="w";
insert into tickets set shoId = 46, tixCode=4667, tixPool="w";

insert into tickets set shoId = 47, tixCode=1312, tixPool="b";
insert into tickets set shoId = 47, tixCode=3156, tixPool="b";
insert into tickets set shoId = 47, tixCode=4413, tixPool="b";
insert into tickets set shoId = 47, tixCode=7613, tixPool="b";
insert into tickets set shoId = 47, tixCode=1233, tixPool="b";
insert into tickets set shoId = 47, tixCode= 550, tixPool="b";
insert into tickets set shoId = 47, tixCode=1440, tixPool="b";
insert into tickets set shoId = 47, tixCode=9962, tixPool="b";
insert into tickets set shoId = 47, tixCode=8672, tixPool="b";
insert into tickets set shoId = 47, tixCode=2344, tixPool="b";

insert into tickets set shoId = 47, tixCode=2222, tixPool="w";
insert into tickets set shoId = 47, tixCode=2444, tixPool="w";
insert into tickets set shoId = 47, tixCode=9585, tixPool="w";
insert into tickets set shoId = 47, tixCode=8557, tixPool="w";
insert into tickets set shoId = 47, tixCode=4584, tixPool="w";
insert into tickets set shoId = 47, tixCode=2345, tixPool="w";
insert into tickets set shoId = 47, tixCode= 109, tixPool="w";
insert into tickets set shoId = 47, tixCode=4844, tixPool="w";
insert into tickets set shoId = 47, tixCode=1113, tixPool="w";
insert into tickets set shoId = 47, tixCode=2044, tixPool="w";

insert into tickets set shoId = 48, tixCode=4884, tixPool="b";
insert into tickets set shoId = 48, tixCode=8289, tixPool="b";
insert into tickets set shoId = 48, tixCode=1335, tixPool="b";
insert into tickets set shoId = 48, tixCode=5522, tixPool="b";
insert into tickets set shoId = 48, tixCode=   7, tixPool="b";
insert into tickets set shoId = 48, tixCode=1235, tixPool="b";
insert into tickets set shoId = 48, tixCode=1255, tixPool="b";
insert into tickets set shoId = 48, tixCode=3713, tixPool="b";
insert into tickets set shoId = 48, tixCode=7713, tixPool="b";
insert into tickets set shoId = 48, tixCode=6778, tixPool="b";

insert into tickets set shoId = 48, tixCode=1453, tixPool="w";
insert into tickets set shoId = 48, tixCode=1233, tixPool="w";
insert into tickets set shoId = 48, tixCode=2344, tixPool="w";
insert into tickets set shoId = 48, tixCode=1314, tixPool="w";
insert into tickets set shoId = 48, tixCode=9908, tixPool="w";
insert into tickets set shoId = 48, tixCode=0404, tixPool="w";
insert into tickets set shoId = 48, tixCode=2341, tixPool="w";
insert into tickets set shoId = 48, tixCode=5665, tixPool="w";
insert into tickets set shoId = 48, tixCode=3455, tixPool="w";
insert into tickets set shoId = 48, tixCode=4667, tixPool="w";

insert into tickets set shoId = 61, tixCode=1312, tixPool="b";
insert into tickets set shoId = 61, tixCode=3156, tixPool="b";
insert into tickets set shoId = 61, tixCode=4413, tixPool="b";
insert into tickets set shoId = 61, tixCode=7613, tixPool="b";
insert into tickets set shoId = 61, tixCode=1233, tixPool="b";
insert into tickets set shoId = 61, tixCode= 550, tixPool="b";
insert into tickets set shoId = 61, tixCode=1440, tixPool="b";
insert into tickets set shoId = 61, tixCode=9962, tixPool="b";
insert into tickets set shoId = 61, tixCode=8672, tixPool="b";
insert into tickets set shoId = 61, tixCode=2344, tixPool="b";

insert into tickets set shoId = 61, tixCode=2222, tixPool="w";
insert into tickets set shoId = 61, tixCode=2444, tixPool="w";
insert into tickets set shoId = 61, tixCode=9585, tixPool="w";
insert into tickets set shoId = 61, tixCode=8557, tixPool="w";
insert into tickets set shoId = 61, tixCode=4584, tixPool="w";
insert into tickets set shoId = 61, tixCode=2345, tixPool="w";
insert into tickets set shoId = 61, tixCode= 109, tixPool="w";
insert into tickets set shoId = 61, tixCode=4844, tixPool="w";
insert into tickets set shoId = 61, tixCode=1113, tixPool="w";
insert into tickets set shoId = 61, tixCode=2044, tixPool="w";

insert into tickets set shoId = 62, tixCode=4884, tixPool="b";
insert into tickets set shoId = 62, tixCode=8289, tixPool="b";
insert into tickets set shoId = 62, tixCode=1335, tixPool="b";
insert into tickets set shoId = 62, tixCode=5522, tixPool="b";
insert into tickets set shoId = 62, tixCode=   7, tixPool="b";
insert into tickets set shoId = 62, tixCode=1235, tixPool="b";
insert into tickets set shoId = 62, tixCode=1255, tixPool="b";
insert into tickets set shoId = 62, tixCode=3713, tixPool="b";
insert into tickets set shoId = 62, tixCode=7713, tixPool="b";
insert into tickets set shoId = 62, tixCode=6778, tixPool="b";

insert into tickets set shoId = 62, tixCode=1453, tixPool="w";
insert into tickets set shoId = 62, tixCode=1233, tixPool="w";
insert into tickets set shoId = 62, tixCode=2344, tixPool="w";
insert into tickets set shoId = 62, tixCode=1314, tixPool="w";
insert into tickets set shoId = 62, tixCode=9908, tixPool="w";
insert into tickets set shoId = 62, tixCode=0404, tixPool="w";
insert into tickets set shoId = 62, tixCode=2341, tixPool="w";
insert into tickets set shoId = 62, tixCode=5665, tixPool="w";
insert into tickets set shoId = 62, tixCode=3455, tixPool="w";
insert into tickets set shoId = 62, tixCode=4667, tixPool="w";

insert into tickets set shoId = 63, tixCode=1312, tixPool="b";
insert into tickets set shoId = 63, tixCode=3156, tixPool="b";
insert into tickets set shoId = 63, tixCode=4413, tixPool="b";
insert into tickets set shoId = 63, tixCode=7613, tixPool="b";
insert into tickets set shoId = 63, tixCode=1233, tixPool="b";
insert into tickets set shoId = 63, tixCode= 550, tixPool="b";
insert into tickets set shoId = 63, tixCode=1440, tixPool="b";
insert into tickets set shoId = 63, tixCode=9962, tixPool="b";
insert into tickets set shoId = 63, tixCode=8672, tixPool="b";
insert into tickets set shoId = 63, tixCode=2344, tixPool="b";

insert into tickets set shoId = 63, tixCode=2222, tixPool="w";
insert into tickets set shoId = 63, tixCode=2444, tixPool="w";
insert into tickets set shoId = 63, tixCode=9585, tixPool="w";
insert into tickets set shoId = 63, tixCode=8557, tixPool="w";
insert into tickets set shoId = 63, tixCode=4584, tixPool="w";
insert into tickets set shoId = 63, tixCode=2345, tixPool="w";
insert into tickets set shoId = 63, tixCode= 109, tixPool="w";
insert into tickets set shoId = 63, tixCode=4844, tixPool="w";
insert into tickets set shoId = 63, tixCode=1113, tixPool="w";
insert into tickets set shoId = 63, tixCode=2044, tixPool="w";

insert into tickets set shoId = 64, tixCode=4884, tixPool="b";
insert into tickets set shoId = 64, tixCode=8289, tixPool="b";
insert into tickets set shoId = 64, tixCode=1335, tixPool="b";
insert into tickets set shoId = 64, tixCode=5522, tixPool="b";
insert into tickets set shoId = 64, tixCode=   7, tixPool="b";
insert into tickets set shoId = 64, tixCode=1235, tixPool="b";
insert into tickets set shoId = 64, tixCode=1255, tixPool="b";
insert into tickets set shoId = 64, tixCode=3713, tixPool="b";
insert into tickets set shoId = 64, tixCode=7713, tixPool="b";
insert into tickets set shoId = 64, tixCode=6778, tixPool="b";

insert into tickets set shoId = 64, tixCode=1453, tixPool="w";
insert into tickets set shoId = 64, tixCode=1233, tixPool="w";
insert into tickets set shoId = 64, tixCode=2344, tixPool="w";
insert into tickets set shoId = 64, tixCode=1314, tixPool="w";
insert into tickets set shoId = 64, tixCode=9908, tixPool="w";
insert into tickets set shoId = 64, tixCode=0404, tixPool="w";
insert into tickets set shoId = 64, tixCode=2341, tixPool="w";
insert into tickets set shoId = 64, tixCode=5665, tixPool="w";
insert into tickets set shoId = 64, tixCode=3455, tixPool="w";
insert into tickets set shoId = 64, tixCode=4667, tixPool="w";

insert into tickets set shoId = 65, tixCode=1312, tixPool="b";
insert into tickets set shoId = 65, tixCode=3156, tixPool="b";
insert into tickets set shoId = 65, tixCode=4413, tixPool="b";
insert into tickets set shoId = 65, tixCode=7613, tixPool="b";
insert into tickets set shoId = 65, tixCode=1233, tixPool="b";
insert into tickets set shoId = 65, tixCode= 550, tixPool="b";
insert into tickets set shoId = 65, tixCode=1440, tixPool="b";
insert into tickets set shoId = 65, tixCode=9962, tixPool="b";
insert into tickets set shoId = 65, tixCode=8672, tixPool="b";
insert into tickets set shoId = 65, tixCode=2344, tixPool="b";

insert into tickets set shoId = 65, tixCode=2222, tixPool="w";
insert into tickets set shoId = 65, tixCode=2444, tixPool="w";
insert into tickets set shoId = 65, tixCode=9585, tixPool="w";
insert into tickets set shoId = 65, tixCode=8557, tixPool="w";
insert into tickets set shoId = 65, tixCode=4584, tixPool="w";
insert into tickets set shoId = 65, tixCode=2345, tixPool="w";
insert into tickets set shoId = 65, tixCode= 109, tixPool="w";
insert into tickets set shoId = 65, tixCode=4844, tixPool="w";
insert into tickets set shoId = 65, tixCode=1113, tixPool="w";
insert into tickets set shoId = 65, tixCode=2044, tixPool="w";

insert into tickets set shoId = 66, tixCode=4884, tixPool="b";
insert into tickets set shoId = 66, tixCode=8289, tixPool="b";
insert into tickets set shoId = 66, tixCode=1335, tixPool="b";
insert into tickets set shoId = 66, tixCode=5522, tixPool="b";
insert into tickets set shoId = 66, tixCode=   7, tixPool="b";
insert into tickets set shoId = 66, tixCode=1235, tixPool="b";
insert into tickets set shoId = 66, tixCode=1255, tixPool="b";
insert into tickets set shoId = 66, tixCode=3713, tixPool="b";
insert into tickets set shoId = 66, tixCode=7713, tixPool="b";
insert into tickets set shoId = 66, tixCode=6778, tixPool="b";

insert into tickets set shoId = 66, tixCode=1453, tixPool="w";
insert into tickets set shoId = 66, tixCode=1233, tixPool="w";
insert into tickets set shoId = 66, tixCode=2344, tixPool="w";
insert into tickets set shoId = 66, tixCode=1314, tixPool="w";
insert into tickets set shoId = 66, tixCode=9908, tixPool="w";
insert into tickets set shoId = 66, tixCode=0404, tixPool="w";
insert into tickets set shoId = 66, tixCode=2341, tixPool="w";
insert into tickets set shoId = 66, tixCode=5665, tixPool="w";
insert into tickets set shoId = 66, tixCode=3455, tixPool="w";
insert into tickets set shoId = 66, tixCode=4667, tixPool="w";

insert into tickets set shoId = 67, tixCode=1312, tixPool="b";
insert into tickets set shoId = 67, tixCode=3156, tixPool="b";
insert into tickets set shoId = 67, tixCode=4413, tixPool="b";
insert into tickets set shoId = 67, tixCode=7613, tixPool="b";
insert into tickets set shoId = 67, tixCode=1233, tixPool="b";
insert into tickets set shoId = 67, tixCode= 550, tixPool="b";
insert into tickets set shoId = 67, tixCode=1440, tixPool="b";
insert into tickets set shoId = 67, tixCode=9962, tixPool="b";
insert into tickets set shoId = 67, tixCode=8672, tixPool="b";
insert into tickets set shoId = 67, tixCode=2344, tixPool="b";

insert into tickets set shoId = 67, tixCode=2222, tixPool="w";
insert into tickets set shoId = 67, tixCode=2444, tixPool="w";
insert into tickets set shoId = 67, tixCode=9585, tixPool="w";
insert into tickets set shoId = 67, tixCode=8557, tixPool="w";
insert into tickets set shoId = 67, tixCode=4584, tixPool="w";
insert into tickets set shoId = 67, tixCode=2345, tixPool="w";
insert into tickets set shoId = 67, tixCode= 109, tixPool="w";
insert into tickets set shoId = 67, tixCode=4844, tixPool="w";
insert into tickets set shoId = 67, tixCode=1113, tixPool="w";
insert into tickets set shoId = 67, tixCode=2044, tixPool="w";

insert into tickets set shoId = 68, tixCode=4884, tixPool="b";
insert into tickets set shoId = 68, tixCode=8289, tixPool="b";
insert into tickets set shoId = 68, tixCode=1335, tixPool="b";
insert into tickets set shoId = 68, tixCode=5522, tixPool="b";
insert into tickets set shoId = 68, tixCode=   7, tixPool="b";
insert into tickets set shoId = 68, tixCode=1235, tixPool="b";
insert into tickets set shoId = 68, tixCode=1255, tixPool="b";
insert into tickets set shoId = 68, tixCode=3713, tixPool="b";
insert into tickets set shoId = 68, tixCode=7713, tixPool="b";
insert into tickets set shoId = 68, tixCode=6778, tixPool="b";

insert into tickets set shoId = 68, tixCode=1453, tixPool="w";
insert into tickets set shoId = 68, tixCode=1233, tixPool="w";
insert into tickets set shoId = 68, tixCode=2344, tixPool="w";
insert into tickets set shoId = 68, tixCode=1314, tixPool="w";
insert into tickets set shoId = 68, tixCode=9908, tixPool="w";
insert into tickets set shoId = 68, tixCode=0404, tixPool="w";
insert into tickets set shoId = 68, tixCode=2341, tixPool="w";
insert into tickets set shoId = 68, tixCode=5665, tixPool="w";
insert into tickets set shoId = 68, tixCode=3455, tixPool="w";
insert into tickets set shoId = 68, tixCode=4667, tixPool="w";

insert into tickets set shoId = 93, tixCode=4534, tixPool="b";
insert into tickets set shoId = 93, tixCode=8289, tixPool="b";
insert into tickets set shoId = 93, tixCode=1335, tixPool="b";
insert into tickets set shoId = 93, tixCode=5522, tixPool="b";
insert into tickets set shoId = 93, tixCode=   7, tixPool="b";
insert into tickets set shoId = 93, tixCode=1235, tixPool="b";
insert into tickets set shoId = 93, tixCode=1255, tixPool="b";
insert into tickets set shoId = 93, tixCode=3713, tixPool="b";
insert into tickets set shoId = 93, tixCode=7713, tixPool="b";
insert into tickets set shoId = 93, tixCode=6778, tixPool="b";
insert into tickets set shoId = 93, tixCode=4534, tixPool="b";
insert into tickets set shoId = 93, tixCode=8289, tixPool="b";
insert into tickets set shoId = 93, tixCode=1335, tixPool="b";
insert into tickets set shoId = 93, tixCode=5522, tixPool="b";
insert into tickets set shoId = 93, tixCode=   7, tixPool="b";
insert into tickets set shoId = 93, tixCode=1235, tixPool="b";
insert into tickets set shoId = 93, tixCode=1255, tixPool="b";
insert into tickets set shoId = 93, tixCode=3713, tixPool="b";
insert into tickets set shoId = 93, tixCode=7713, tixPool="b";
insert into tickets set shoId = 93, tixCode=6778, tixPool="b";

insert into tickets set shoId = 94, tixCode=4534, tixPool="b";
insert into tickets set shoId = 94, tixCode=8289, tixPool="b";
insert into tickets set shoId = 94, tixCode=1335, tixPool="b";
insert into tickets set shoId = 94, tixCode=5522, tixPool="b";
insert into tickets set shoId = 94, tixCode=   7, tixPool="b";
insert into tickets set shoId = 94, tixCode=1235, tixPool="b";
insert into tickets set shoId = 94, tixCode=1255, tixPool="b";
insert into tickets set shoId = 94, tixCode=3713, tixPool="b";
insert into tickets set shoId = 94, tixCode=7713, tixPool="b";
insert into tickets set shoId = 94, tixCode=6778, tixPool="b";
insert into tickets set shoId = 94, tixCode=4534, tixPool="b";
insert into tickets set shoId = 94, tixCode=8289, tixPool="b";
insert into tickets set shoId = 94, tixCode=1335, tixPool="b";
insert into tickets set shoId = 94, tixCode=5522, tixPool="b";
insert into tickets set shoId = 94, tixCode=   7, tixPool="b";
insert into tickets set shoId = 94, tixCode=1235, tixPool="b";
insert into tickets set shoId = 94, tixCode=1255, tixPool="b";
insert into tickets set shoId = 94, tixCode=3713, tixPool="b";
insert into tickets set shoId = 94, tixCode=7713, tixPool="b";
insert into tickets set shoId = 94, tixCode=6778, tixPool="b";


