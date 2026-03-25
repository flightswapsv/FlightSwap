import 'package:equatable/equatable.dart';

class NotificationState extends Equatable {
  const NotificationState({this.token, this.initialized = false});
  final String? token;
  final bool initialized;
  NotificationState copyWith({String? token, bool? initialized}) =>
      NotificationState(
        token: token ?? this.token,
        initialized: initialized ?? this.initialized,
      );
  @override
  List<Object?> get props => [token, initialized];
}
