abstract class AnalyticsService {
  Future<void> logEvent({required String name, Map<String, dynamic>? parameters});
  Future<void> logSignUp({required String method});
  Future<void> logLogin({required String method});
  Future<void> logAuctionCreated({required String auctionId});
  Future<void> logBidPlaced({required String auctionId, required double amount});
  Future<void> logAuctionViewed({required String auctionId});
  Future<void> setCurrentUserId(String? userId);
  Future<void> setScreenName(String screenName);
}
