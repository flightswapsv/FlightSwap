import 'dart:async';
import 'package:flight_swap/features/favorite/view/favorite_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/data/models/registration_options_model.dart';
import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/register_screen.dart';
import '../../features/auth/view/verify_otp_screen.dart';
import '../../features/auth/view/forgot_password_screen.dart';
import '../../features/chat/data/models/conversation_model.dart';
import '../../features/chat/view/chat_screen.dart';
import '../../features/chat/view/chat_user_profile_screen.dart';
import '../../features/chat/view/conversations_screen.dart';
import '../../features/flight/view/flight_screen.dart';
import '../../features/crew/view/crew_screen.dart';
import '../../features/more/language/view/language_screen.dart';
import '../../features/more/reports/view/reports_screen.dart';
import '../../features/more/reports/view/report_user_screen.dart';
import '../../features/more/settings/view/settings_screen.dart';
import '../../features/more/support/view/support_screen.dart';
import '../../features/more/vacation/view/vacation_screen.dart';
import '../../features/more/view/more_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/profile/view/personal_info_screen.dart';
import '../../features/profile/view/fly_info_screen.dart';
import '../../features/profile/view/subscription_screen.dart';
import '../../features/profile/view/matching_notification_screen.dart';
import '../../features/notification/view/notification_screen.dart';
import '../../features/flight/view/matching_results_screen.dart';
import '../../features/splash/view/splash_screen.dart';
import '../widgets/adaptive_layout.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter(this.authRepository, this.authCubit);
  final AuthRepository authRepository;
  final AuthCubit authCubit;

  late final GoRouter router = GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _GoRouterRefreshStream(authCubit.stream),
    redirect: (_, state) {
      if (state.matchedLocation == RouteNames.splash) return null;

      final loggedIn = authRepository.hasToken;
      final authRoutes = {
        RouteNames.login,
        RouteNames.register,
        RouteNames.verifyOtp,
        RouteNames.forgotPassword,
      };
      final isAuthRoute = authRoutes.contains(state.matchedLocation);

      
      final isPublicRoute = state.matchedLocation == RouteNames.moreSupport;

      if (!loggedIn && !isAuthRoute && !isPublicRoute) return RouteNames.login;
      if (loggedIn && isAuthRoute) return RouteNames.flight;
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => RegisterScreen(
          initialOptions: state.extra is RegistrationOptionsData
              ? state.extra as RegistrationOptionsData
              : null,
        ),
      ),
      GoRoute(
        path: RouteNames.verifyOtp,
        builder: (context, state) {
          final extra = state.extra;
          final target = extra is String
              ? extra
              : extra is Map<String, dynamic>
              ? (extra['email']?.toString() ?? extra['phone']?.toString() ?? '')
              : '';
          return VerifyOtpScreen(target: target);
        },
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdaptiveShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.flight,
                builder: (context, state) => const FlightScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.chatConversation,
                builder: (context, state) => const ConversationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.crew,
                builder: (context, state) => const CrewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.favorite,
        builder: (context, state) => const FavoriteScreen(),
      ),
      GoRoute(
        path: RouteNames.chat,
        builder: (context, state) => ChatScreen(
          conversation: state.extra is ConversationModel
              ? state.extra as ConversationModel
              : null,
        ),
      ),
      GoRoute(
        path: RouteNames.chatUserProfile,
        builder: (context, state) => ChatUserProfileScreen(
          conversation: state.extra is ConversationModel
              ? state.extra as ConversationModel
              : null,
        ),
      ),
      GoRoute(
        path: RouteNames.reportUser,
        builder: (context, state) => ReportUserScreen(
          user: state.extra is UserModel ? state.extra as UserModel : null,
        ),
      ),
      GoRoute(
        path: RouteNames.moreVacation,
        builder: (context, state) => const VacationScreen(),
      ),
      GoRoute(
        path: RouteNames.moreReports,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: RouteNames.moreLanguage,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: RouteNames.moreSettings,
        builder: (context, state) => const MoreSettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.moreSupport,
        builder: (context, state) => SupportScreen(
          backButtonText: state.extra as String?,
        ),
      ),
      GoRoute(
        path: RouteNames.profilePersonal,
        builder: (context, state) => const PersonalInfoScreen(),
      ),
      GoRoute(
        path: RouteNames.profileFlyInfo,
        builder: (context, state) => const FlyInfoScreen(),
      ),
      GoRoute(
        path: RouteNames.profileSubscription,
        builder: (context, state) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: RouteNames.profileMatchingNotification,
        builder: (context, state) => const MatchingNotificationScreen(),
      ),
      GoRoute(
        path: RouteNames.notification,
        builder: (context, state) => const NotificationScreen(),
      ),
      GoRoute(
        path: RouteNames.matchingResults,
        builder: (context, state) => const MatchingResultsScreen(),
      ),
    ],
  );
}

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
