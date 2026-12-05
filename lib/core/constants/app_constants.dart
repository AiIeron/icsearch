// Only allow domains of @ust.edu.ph in creating ICSearch account.
const String kUstEmailDomain = '@ust.edu.ph';

// List of reportable item categories.
const List<String> kItemCategories = [
  'Laptops',
  'Tablets',
  'Phones',
  'Wallets',
  'IDs',
  'Keys',
  'Headphones',
  'Peripherals',
  'Tumblers',
  'Bags',
  'Clothing',
  'Others',
];

// List of status options for reporting found items.
const List<String> kReportStatusOptions = [
  'On hand',
  '18th Floor Tech Booth',
  '19th Floor Tech Booth',
];

// Autoarchive duration for reports and claim requests
const Duration kAutoArchiveDuration = Duration(days: 7);
