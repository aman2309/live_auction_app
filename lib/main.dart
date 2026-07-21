import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'config/firebase/firebase_options.dart';
import 'app.dart';
import 'core/di/di_container.dart';
import 'core/errors/error_handler.dart';
import 'core/firebase_services/messaging_service.dart';
import 'core/firebase_services/server_time_service.dart';
import 'presentation/providers/provider_overrides.dart';
import 'config/routes/route_names.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await _configureFirestoreOfflinePersistence();
  await _initializeCrashlytics();
  await initDependencies();

  await _calibrateServerTime();
  await _initializeMessaging();

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  ErrorWidget.builder = (FlutterErrorDetails details) {
    AppError.report(details.exception, details.stack);
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Something went wrong',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The app encountered an unexpected error.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  };

  runZonedGuarded(
    () {
      runApp(ProviderScope(
        overrides: providerOverrides,
        child: AuctionApp(),
      ));
    },
    (error, stackTrace) {
      FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    },
  );

  _setupNotificationNavigation();
}

Future<void> _configureFirestoreOfflinePersistence() async {
  final firestore = FirebaseFirestore.instance;
  const settings = Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  firestore.settings = settings;
}

Future<void> _initializeCrashlytics() async {
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
}

Future<void> _initializeMessaging() async {
  final messagingService = sl<MessagingService>();
  await messagingService.initialize();
  await messagingService.initializeLocalNotifications();
}

Future<void> _calibrateServerTime() async {
  final serverTime = sl<ServerTimeService>();
  await serverTime.calibrate();
}

void _setupNotificationNavigation() {
  final messagingService = sl<MessagingService>();

  messagingService.onForegroundNotificationTap((payload) {
    _navigateFromPayload(payload);
  });

  messagingService.onMessageOpenedApp((message) {
    final payload = jsonEncode(message.data);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateFromPayload(payload);
    });
  });

  messagingService.getInitialMessage().then((message) {
    if (message != null) {
      final payload = jsonEncode(message.data);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateFromPayload(payload);
      });
    }
  });
}

void _navigateFromPayload(String? payload) {
  if (payload == null || payload.isEmpty) return;

  try {
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final referenceId = data['referenceId'] as String?;
    final type = data['type'] as String?;

    if (referenceId == null) return;

    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    final context = navigator.context;
    switch (type) {
      case 'bid_placed':
      case 'outbid':
      case 'auction_won':
      case 'auction_ended':
      case 'auction_started':
      case 'auction_ending_soon':
      case 'auction_confirmed':
      case 'winner_disputed':
        context.push(RouteNames.auctionDetailsPath(referenceId));
        break;
    }
  } catch (_) {}
}
