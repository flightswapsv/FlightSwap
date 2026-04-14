import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import 'internet_state.dart';

class InternetCubit extends Cubit<InternetState> {
  InternetCubit() : super(const InternetState(InternetStatusX.connected));
  StreamSubscription<InternetStatus>? _subscription;

  void watchConnection() {
    _subscription?.cancel();
    _subscription = InternetConnection().onStatusChange.listen(
      (status) {
        emit(
          InternetState(
            status == InternetStatus.connected
                ? InternetStatusX.connected
                : InternetStatusX.disconnected,
          ),
        );
      },
      onError: (_) => emit(const InternetState(InternetStatusX.disconnected)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
