import 'package:firebase_analytics/firebase_analytics.dart';
import 'analytics_service.dart';
import '../utils/logger.dart';

class AnalyticsServiceImpl implements AnalyticsService {
  final FirebaseAnalytics _analytics;

  AnalyticsServiceImpl({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  @override
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters?.cast<String, Object>());
    } catch (e) {
      Logger.error('Failed to log analytics event: $name', e);
    }
  }

  @override
  Future<void> logSignUp({required String method}) async {
    try {
      await _analytics.logSignUp(signUpMethod: method);
    } catch (e) {
      Logger.error('Failed to log sign up event', e);
    }
  }

  @override
  Future<void> logLogin({required String method}) async {
    try {
      await _analytics.logLogin(loginMethod: method);
    } catch (e) {
      Logger.error('Failed to log login event', e);
    }
  }

  @override
  Future<void> logAuctionCreated({required String auctionId}) async {
    try {
      await logEvent(
        name: 'auction_created',
        parameters: {'auction_id': auctionId},
      );
    } catch (e) {
      Logger.error('Failed to log auction created event', e);
    }
  }

  @override
  Future<void> logBidPlaced({
    required String auctionId,
    required double amount,
  }) async {
    try {
      await logEvent(
        name: 'bid_placed',
        parameters: {
          'auction_id': auctionId,
          'amount': amount,
        },
      );
    } catch (e) {
      Logger.error('Failed to log bid placed event', e);
    }
  }

  @override
  Future<void> logAuctionViewed({required String auctionId}) async {
    try {
      await logEvent(
        name: 'auction_viewed',
        parameters: {'auction_id': auctionId},
      );
    } catch (e) {
      Logger.error('Failed to log auction viewed event', e);
    }
  }

  @override
  Future<void> setCurrentUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
    } catch (e) {
      Logger.error('Failed to set analytics user ID', e);
    }
  }

  @override
  Future<void> setScreenName(String screenName) async {
    try {
      await _analytics.setCurrentScreen(screenName: screenName);
    } catch (e) {
      Logger.error('Failed to set screen name', e);
    }
  }
}
