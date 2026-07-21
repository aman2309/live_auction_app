import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../presentation/pages/splash/splash_page.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/auth/forgot_password_page.dart';
import '../../presentation/pages/auth/email_verification_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/auction/auction_details_page.dart';
import '../../presentation/pages/auction/create_auction_page.dart';
import '../../presentation/pages/auction/my_auctions_page.dart';
import '../../presentation/pages/bid/bid_history_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/profile/edit_profile_page.dart';
import '../../presentation/pages/notification/notifications_page.dart';
import '../../presentation/pages/winner/winner_page.dart';
import '../../presentation/pages/common/not_found_page.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/controllers/auth_controller.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      const publicRoutes = {
        RouteNames.splash,
        RouteNames.login,
        RouteNames.register,
      };

      if (publicRoutes.contains(location)) return null;

      if (authState.isLoading || authState.status == AuthStatus.initial) {
        return null;
      }

      if (authState.needsEmailVerification &&
          location != RouteNames.emailVerification) {
        return RouteNames.emailVerification;
      }

      if (authState.isUnauthenticated &&
          !publicRoutes.contains(location) &&
          location != RouteNames.emailVerification) {
        return RouteNames.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RouteNames.emailVerification,
        name: 'emailVerification',
        builder: (context, state) => const EmailVerificationPage(),
      ),
      GoRoute(
        path: RouteNames.home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: RouteNames.auctionDetails,
        name: 'auctionDetails',
        builder: (context, state) => AuctionDetailsPage(
          auctionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.createAuction,
        name: 'createAuction',
        builder: (context, state) => const CreateAuctionPage(),
      ),
      GoRoute(
        path: RouteNames.myAuctions,
        name: 'myAuctions',
        builder: (context, state) => const MyAuctionsPage(),
      ),
      GoRoute(
        path: RouteNames.bidHistory,
        name: 'bidHistory',
        builder: (context, state) => BidHistoryPage(
          auctionId: state.pathParameters['auctionId']!,
        ),
      ),
      GoRoute(
        path: RouteNames.profile,
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: RouteNames.editProfile,
        name: 'editProfile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: RouteNames.winner,
        name: 'winner',
        builder: (context, state) => WinnerPage(
          auctionId: state.pathParameters['auctionId']!,
        ),
      ),
    ],
    errorBuilder: (context, state) => NotFoundPage(
      route: state.matchedLocation,
    ),
  );
});
