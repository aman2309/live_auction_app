import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import '../firebase_services/auth_service.dart';
import '../firebase_services/auth_service_impl.dart';
import '../firebase_services/firestore_service.dart';
import '../firebase_services/firestore_service_impl.dart';
import '../firebase_services/storage_service.dart';
import '../firebase_services/storage_service_impl.dart';
import '../firebase_services/messaging_service.dart';
import '../firebase_services/messaging_service_impl.dart';
import '../firebase_services/analytics_service.dart';
import '../firebase_services/analytics_service_impl.dart';
import '../firebase_services/server_time_service.dart';
import '../firebase_services/server_time_service_impl.dart';
import '../services/auction_status_service.dart';
import '../services/auction_status_service_impl.dart';
import '../network/network_info.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/remote/auth_remote_datasource_impl.dart';
import '../../data/datasources/remote/auction_remote_datasource.dart';
import '../../data/datasources/remote/auction_remote_datasource_impl.dart';
import '../../data/datasources/remote/bid_remote_datasource.dart';
import '../../data/datasources/remote/bid_remote_datasource_impl.dart';
import '../../data/datasources/remote/user_remote_datasource.dart';
import '../../data/datasources/remote/user_remote_datasource_impl.dart';
import '../../data/datasources/remote/winner_remote_datasource.dart';
import '../../data/datasources/remote/winner_remote_datasource_impl.dart';
import '../../data/datasources/remote/notification_remote_datasource.dart';
import '../../data/datasources/remote/notification_remote_datasource_impl.dart';
import '../../data/datasources/local/local_datasource.dart';
import '../../data/repositories_impl/auth_repository_impl.dart';
import '../../data/repositories_impl/auction_repository_impl.dart';
import '../../data/repositories_impl/bid_repository_impl.dart';
import '../../data/repositories_impl/user_repository_impl.dart';
import '../../data/repositories_impl/winner_repository_impl.dart';
import '../../data/repositories_impl/notification_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/auction_repository.dart';
import '../../domain/repositories/bid_repository.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/winner_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/auth/sign_in_usecase.dart';
import '../../domain/usecases/auth/sign_up_usecase.dart';
import '../../domain/usecases/auth/sign_out_usecase.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/send_email_verification_usecase.dart';
import '../../domain/usecases/auth/check_email_verified_usecase.dart';
import '../../domain/usecases/auth/send_password_reset_usecase.dart';
import '../../domain/usecases/auction/create_auction_usecase.dart';
import '../../domain/usecases/auction/get_auctions_usecase.dart';
import '../../domain/usecases/auction/get_auction_details_usecase.dart';
import '../../domain/usecases/auction/update_auction_usecase.dart';
import '../../domain/usecases/auction/delete_auction_usecase.dart';
import '../../domain/usecases/auction/stream_auctions_usecase.dart';
import '../../domain/usecases/bid/place_bid_usecase.dart';
import '../../domain/usecases/bid/get_bids_usecase.dart';
import '../../domain/usecases/bid/get_paginated_bids_usecase.dart';
import '../../domain/usecases/bid/stream_bids_usecase.dart';
import '../../domain/usecases/user/get_user_profile_usecase.dart';
import '../../domain/usecases/user/update_user_profile_usecase.dart';
import '../../domain/usecases/user/upload_profile_image_usecase.dart';
import '../../domain/usecases/user/sync_user_profile_usecase.dart';
import '../../domain/usecases/winner/get_winner_by_auction_usecase.dart';
import '../../domain/usecases/winner/stream_winner_by_auction_usecase.dart';
import '../../domain/usecases/notification/get_notifications_usecase.dart';
import '../../domain/usecases/notification/stream_notifications_usecase.dart';
import '../../domain/usecases/notification/stream_unread_count_usecase.dart';
import '../../domain/usecases/notification/mark_notification_read_usecase.dart';
import '../../domain/usecases/notification/mark_all_notifications_read_usecase.dart';
import '../../presentation/controllers/auth_controller.dart';
import '../../presentation/controllers/auction_controller.dart';
import '../../presentation/controllers/bid_controller.dart';
import '../../presentation/controllers/user_controller.dart';
import '../../presentation/controllers/notification_controller.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => FirebaseMessaging.instance);
  sl.registerLazySingleton(() => FirebaseCrashlytics.instance);
  sl.registerLazySingleton(() => FirebaseAnalytics.instance);
  sl.registerLazySingleton(() => InternetConnectionChecker.createInstance());

  sl.registerLazySingleton<AuthService>(
    () => AuthServiceImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<FirestoreService>(
    () => FirestoreServiceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<StorageService>(
    () => StorageServiceImpl(storage: sl()),
  );
  sl.registerLazySingleton<MessagingService>(
    () => MessagingServiceImpl(messaging: sl(), firestoreService: sl()),
  );
  sl.registerLazySingleton<AnalyticsService>(
    () => AnalyticsServiceImpl(analytics: sl()),
  );
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl()),
  );
  sl.registerLazySingleton<ServerTimeService>(
    () => ServerTimeServiceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<AuctionStatusService>(
    () => AuctionStatusServiceImpl(firestore: sl(), serverTimeService: sl()),
  );

  sl.registerLazySingleton<LocalDataSource>(
    () => LocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      authService: sl(),
      firestoreService: sl(),
    ),
  );
  sl.registerLazySingleton<AuctionRemoteDataSource>(
    () => AuctionRemoteDataSourceImpl(firestoreService: sl()),
  );
  sl.registerLazySingleton<BidRemoteDataSource>(
    () => BidRemoteDataSourceImpl(firestoreService: sl()),
  );
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(
      firestoreService: sl(),
      storageService: sl(),
    ),
  );
  sl.registerLazySingleton<WinnerRemoteDataSource>(
    () => WinnerRemoteDataSourceImpl(firestoreService: sl()),
  );
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(firestoreService: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<AuctionRepository>(
    () => AuctionRepositoryImpl(
      auctionRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<BidRepository>(
    () => BidRepositoryImpl(
      bidRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      userRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<WinnerRepository>(
    () => WinnerRepositoryImpl(
      winnerRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      notificationRemoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => SendEmailVerificationUseCase(sl()));
  sl.registerLazySingleton(() => CheckEmailVerifiedUseCase(sl()));
  sl.registerLazySingleton(() => SendPasswordResetUseCase(sl()));
  sl.registerLazySingleton(() => GetAuctionsUseCase(sl()));
  sl.registerLazySingleton(() => GetAuctionDetailsUseCase(sl()));
  sl.registerLazySingleton(() => CreateAuctionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateAuctionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAuctionUseCase(sl()));
  sl.registerLazySingleton(() => StreamAuctionsUseCase(sl()));
  sl.registerLazySingleton(() => PlaceBidUseCase(sl()));
  sl.registerLazySingleton(() => GetBidsUseCase(sl()));
  sl.registerLazySingleton(() => GetPaginatedBidsUseCase(sl()));
  sl.registerLazySingleton(() => StreamBidsUseCase(sl()));
  sl.registerLazySingleton(() => GetUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => UploadProfileImageUseCase(sl()));
  sl.registerLazySingleton(() => SyncUserProfileUseCase(sl()));
  sl.registerLazySingleton(() => GetWinnerByAuctionUseCase(sl()));
  sl.registerLazySingleton(() => StreamWinnerByAuctionUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => StreamNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => StreamUnreadCountUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationReadUseCase(sl()));
  sl.registerLazySingleton(() => MarkAllNotificationsReadUseCase(sl()));

  sl.registerLazySingleton(
    () => AuthController(
      signInUseCase: sl(),
      signUpUseCase: sl(),
      signOutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      sendEmailVerificationUseCase: sl(),
      checkEmailVerifiedUseCase: sl(),
      sendPasswordResetUseCase: sl(),
      syncUserProfileUseCase: sl(),
      authRepository: sl(),
      messagingService: sl(),
      analyticsService: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => AuctionController(
      getAuctionsUseCase: sl(),
      getAuctionDetailsUseCase: sl(),
      createAuctionUseCase: sl(),
      deleteAuctionUseCase: sl(),
      streamAuctionsUseCase: sl(),
      analyticsService: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => BidController(
      getBidsUseCase: sl(),
      placeBidUseCase: sl(),
      streamBidsUseCase: sl(),
      analyticsService: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => UserController(
      getUserProfileUseCase: sl(),
      updateUserProfileUseCase: sl(),
      uploadProfileImageUseCase: sl(),
      syncUserProfileUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => NotificationController(
      getNotificationsUseCase: sl(),
      streamNotificationsUseCase: sl(),
      streamUnreadCountUseCase: sl(),
      markNotificationReadUseCase: sl(),
      markAllNotificationsReadUseCase: sl(),
    ),
  );
}
