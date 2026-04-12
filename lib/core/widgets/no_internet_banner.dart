import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../internet/internet_cubit.dart';
import '../internet/internet_state.dart';
import '../localization/app_localizations.dart';

class NoInternetBanner extends StatelessWidget {
  const NoInternetBanner({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InternetCubit, InternetState>(
      builder: (context, state) {
        if (state.status == InternetStatusX.connected) {
          return const SizedBox.shrink();
        }
        return Material(
          color: Colors.red,
          child: SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              child: Text(
                context.tr('noInternetConnection'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        );
      },
    );
  }
}
