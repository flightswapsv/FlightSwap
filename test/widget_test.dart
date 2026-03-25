import 'package:crew_swap/features/auth/cubit/auth_cubit.dart';
import 'package:crew_swap/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:crew_swap/features/auth/data/repositories/auth_repository.dart';
import 'package:crew_swap/features/auth/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login screen renders expected fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => AuthCubit(AuthRepository(AuthRemoteDataSource())),
          child: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('FlightSwap'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sing In'), findsOneWidget);
  });
}
