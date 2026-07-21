abstract class AppConstants {
  static const appName = 'Live Auction';
  static const defaultCurrency = 'USD';
  static const maxBidIncrementPercentage = 30.0;
  static const minAuctionDuration = Duration(hours: 1);
  static const maxAuctionDuration = Duration(days: 30);
  static const maxImageUploadSize = 5 * 1024 * 1024;
  static const maxImagesPerAuction = 6;
  static const paginationLimit = 20;
  static const searchDebounce = Duration(milliseconds: 500);
  static const transactionTimeout = Duration(seconds: 30);
  static const transactionMaxAttempts = 5;
}
