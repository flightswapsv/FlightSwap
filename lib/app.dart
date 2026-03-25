import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/internet/internet_cubit.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/no_internet_banner.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/notifications/cubit/notification_cubit.dart';

class CrewSwapApp extends StatefulWidget {
  const CrewSwapApp({super.key});
  @override
  State<CrewSwapApp> createState() => _CrewSwapAppState();
}

class _CrewSwapAppState extends State<CrewSwapApp> {
  late final AuthRepository authRepository;
  late final AppRouter appRouter;

  @override
  void initState() {
    super.initState();
    authRepository = AuthRepository(AuthRemoteDataSource());
    appRouter = AppRouter(authRepository);
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: authRepository)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LocaleCubit()),
          BlocProvider(create: (_) => InternetCubit()..watchConnection()),
          BlocProvider(
            create: (context) =>
                AuthCubit(context.read<AuthRepository>())..checkSession(),
          ),
          BlocProvider(
            create: (context) =>
                NotificationCubit(context.read<AuthRepository>())..initialize(),
          ),
        ],
        child: Builder(
          builder: (context) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: 'FlightSwap',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: context.watch<ThemeCubit>().state,
              locale: context.watch<LocaleCubit>().state,
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: appRouter.router,
              builder: (context, child) => Stack(
                children: [
                  child ?? const SizedBox.shrink(),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: NoInternetBanner(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
