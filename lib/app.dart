import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/dio_interceptor.dart'
;

import 'core/internet/internet_cubit.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/no_internet_banner.dart';
import 'core/widgets/starry_background.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/cubit/auth_state.dart';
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
  late final AuthCubit authCubit;
  late final AppRouter appRouter;
  StreamSubscription? _unauthorizedSub;

  @override
  void initState() {
    super.initState();
    authRepository = AuthRepository(AuthRemoteDataSource());
    authCubit = AuthCubit(authRepository)..checkSession();
    appRouter = AppRouter(authRepository, authCubit);

    DioInterceptor.onRefreshToken = () => authRepository.refreshToken();

    _unauthorizedSub = DioInterceptor.unauthorizedStream.stream.listen((_) {
      if (authCubit.state.status == AuthStatus.authenticated) {
        authCubit.logout();
      }
    });
  }

  @override
  void dispose() {
    _unauthorizedSub?.cancel();
    super.dispose();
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
          BlocProvider.value(value: authCubit),
          BlocProvider(
            create: (context) =>
                NotificationCubit(context.read<AuthRepository>())..initialize(),
          ),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          listenWhen: (prev, curr) =>
              prev.status != curr.status &&
              curr.status == AuthStatus.authenticated,
          listener: (context, state) {
            context.read<NotificationCubit>().registerToken();
          },
          child: Builder(
          builder: (context) {
            final currentLocale = context.watch<LocaleCubit>().state;
            AppLocalizations.setCurrentLocale(currentLocale);
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) => context.tr('appName'),
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: context.watch<ThemeCubit>().state,
              locale: currentLocale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: appRouter.router,
              builder: (context, child) => StarryBackground(
                child: Stack(
                  children: [
                    child ??
                        const ColoredBox(color: AppColors.starryTop),
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: NoInternetBanner(),
                    ),
                  ],
                ),
              ),
            );
          },
          ),
        ),
      ),
    );
  }
}
