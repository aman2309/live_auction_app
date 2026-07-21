abstract class RouteNames {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const emailVerification = '/email-verification';
  static const home = '/home';
  static const auctionDetails = '/auction/:id';
  static const createAuction = '/create-auction';
  static const myAuctions = '/my-auctions';
  static const bidHistory = '/bid-history/:auctionId';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const notifications = '/notifications';
  static const winner = '/winner/:auctionId';

  static String auctionDetailsPath(String id) => '/auction/$id';
  static String bidHistoryPath(String auctionId) => '/bid-history/$auctionId';
  static String winnerPath(String auctionId) => '/winner/$auctionId';
}
