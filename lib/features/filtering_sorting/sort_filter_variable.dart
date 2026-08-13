import '../post/model/post_model.dart';

/// Sorting Variable
String? sortBusinessGate;
String? sortConditionMotor;
String? sortminkillo;
String? sortmaxkillo;
double? globalsortminprice;
double? globalsortmaxprice;
int? sortMiancat;
int? sortSubcat;
bool? sortPrice;
bool? sortKilo;
bool? sortYear;
bool? sortDate;

/// Lists
List<String>? sortCarMake = [];
List<String>? sortConditionMotorList = [];
// String? sortGList=[];
List<String>? sortCarModel = [];
List<String>? sortCarTrim = [];
List<String>? sortFuel = [];
List<String>? sortTransmission = [];
List<String>? sortDriveSystem = [];
List<String>? sortLitters = [];
List<String>? sortCylinder = [];
List<String>? sortEngineAspirated = [];
List<String>? sortMillageKm = [];
List<String>? sortCarMakeOrigin = [];
List<String>? sortRegionalSpecs = [];
List<String>? sortBodyCategory = [];
List<String>? sortSpecsTrim = [];
List<String>? sortExtColor = [];
List<String>? sortIntColor = [];
List<String>? sortSteeringSide = [];
List<String>? sortDoors = [];
List<String>? sortSeats = [];
List<String>? sortSunRoof = [];
List<String>? sortConversionBody = [];
List<String>? sortMotorWord = [];
List<String>? sortWarranty = [];
List<String>? sortSellingUAEOnly = [];
List<String>? sortmodelyear = [];
int? sortSellIndex;
int? sortMainIndex;

/// Lists to Display Posts
List<Post>? sortSellNew;
List<Post>? sortSellDamage;
List<Post>? sortSellUsed;
List<Post>? sortAuctionDamage;
List<Post>? sortAuctionUsed;

// For boolean filters
bool? sortIsExport;
bool? sortIsRent;

// For numeric filters
double? sortTypingNumber;
double? sortexportprice;
// For additional list filters
List<String>? sortPrimaryDamage = [];
List<String>? sortSecondaryDamage = [];
List<String>? sortLossType = [];
List<String>? sortExportTo = [];
List<String>? sortRentType = [];
List<String>? tempsortRentType = [];
List<String>? sortSellingCountry = [];
List<String>? sortSellingPrice = [];
List<String>? sortMonthlyPrice = [];
List<String>? sortpaymentmethod = [];

List<String>? sortSale = [];
List<String>? sortKeys = [];
List<String>? sortStart = [];
List<String>? sortCurrentBid = [];

// For subscriber filters
List<String>? sortSubscriberType = [];
List<String>? sortSubscriberCity = [];

// Subscriber options
var subscriberList = [
  "All",
  "Company",
  "Showroom",
  "Dealer",
  "Trader",
  "Broker",
  'Owner',
  'Auction',
];

var cityList = [
  "All",
  "Dubai",
  "Sharjah",
  "Ajman",
  "RAK",
  "Fujairah",
  "Abu Dhabi",
  "UAQ",
  'Al Ain',
];

void resetFilters() {
  sortpaymentmethod = [];
  //sortBusinessGate = null;
  //sortConditionMotor = null;
  sortPrice = null;
  sortKilo = null;
  sortYear = null;
  sortDate = null;
  sortminkillo = null;
  sortmaxkillo = null;
  sortCarMake = [];
  sortConditionMotorList = [];
  sortCarModel = [];
  sortCarTrim = [];
  sortFuel = [];
  sortTransmission = [];
  sortDriveSystem = [];
  sortLitters = [];
  sortCylinder = [];
  sortEngineAspirated = [];
  sortMillageKm = [];
  sortCarMakeOrigin = [];
  sortRegionalSpecs = [];
  sortBodyCategory = [];
  sortSpecsTrim = [];
  sortExtColor = [];
  sortIntColor = [];
  sortSteeringSide = [];
  sortDoors = [];
  sortSeats = [];
  sortSunRoof = [];
  sortConversionBody = [];
  sortMotorWord = [];
  sortWarranty = [];
  sortSellingUAEOnly = [];
  sortSellIndex = null;
  sortMainIndex = null;

  sortSellNew = null;
  sortSellDamage = null;
  sortSellUsed = null;
  sortAuctionDamage = null;
  sortAuctionUsed = null;

  sortIsExport = null;
  //sortIsRent = null;

  sortTypingNumber = null;
  sortexportprice = null;
  sortPrimaryDamage = [];
  sortSecondaryDamage = [];
  sortLossType = [];
  sortExportTo = [];
  sortRentType = [];
  tempsortRentType = [];
  sortSellingCountry = [];
  sortSellingPrice = [];
  sortMonthlyPrice = [];
  sortSale = [];
  sortKeys = [];
  sortStart = [];
  sortCurrentBid = [];

  sortSubscriberType = [];
  sortSubscriberCity = [];
  sortmodelyear = [];
  globalsortminprice = null;
  globalsortmaxprice = null;
}
