import 'package:go_router/go_router.dart';

import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/data/models/registration_options_model.dart';
import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/register_screen.dart';
import '../../features/auth/view/verify_otp_screen.dart';
import '../../features/chat/data/models/conversation_model.dart';
import '../../features/chat/view/chat_screen.dart';
import '../../features/chat/view/chat_user_profile_screen.dart';
import '../../features/chat/view/conversations_screen.dart';
import '../../features/chat/view/report_user_screen.dart';
import '../../features/flight/view/flight_screen.dart';
import '../../features/history/view/history_screen.dart';
import '../../features/more/language/view/language_screen.dart';
import '../../features/more/reports/view/reports_screen.dart';
import '../../features/more/settings/view/settings_screen.dart';
import '../../features/more/support/view/support_screen.dart';
import '../../features/more/vacation/view/vacation_screen.dart';
import '../../features/more/view/more_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter(this.authRepository);
  final AuthRepository authRepository;

  late final GoRouter router = GoRouter(
    initialLocation: RouteNames.login,
    redirect: (_, state) {
      final loggedIn = authRepository.hasToken;
      final authRoutes = {
        RouteNames.login,
        RouteNames.register,
        RouteNames.verifyOtp,
      };
      final isAuthRoute = authRoutes.contains(state.matchedLocation);
      if (!loggedIn && !isAuthRoute) return RouteNames.login;
      if (loggedIn && isAuthRoute) return RouteNames.flight;
      return null;
    },
    routes: [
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
        path: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RouteNames.flight,
        builder: (context, state) => const FlightScreen(),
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
        path: RouteNames.chatConversation,
        builder: (context, state) => const ConversationsScreen(),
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
        path: RouteNames.chatReport,
        builder: (context, state) => ReportUserScreen(
          user: state.extra is UserModel ? state.extra as UserModel : null,
        ),
      ),
      GoRoute(
        path: RouteNames.history,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: RouteNames.more,
        builder: (context, state) => const MoreScreen(),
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
        builder: (context, state) => const SupportScreen(),
      ),
    ],
  );
}
