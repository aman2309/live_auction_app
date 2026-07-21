import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/di_container.dart';
import 'auth_provider.dart';
import 'auction_provider.dart';
import 'bid_provider.dart';
import 'notification_provider.dart';
import 'user_provider.dart';

List<Override> get providerOverrides => [
      authControllerProvider.overrideWith(
        (ref) => sl(),
      ),
      auctionControllerProvider.overrideWith(
        (ref) => sl(),
      ),
      bidControllerProvider.overrideWith(
        (ref) => sl(),
      ),
      userControllerProvider.overrideWith(
        (ref) => sl(),
      ),
      notificationControllerProvider.overrideWith(
        (ref) => sl(),
      ),
    ];
