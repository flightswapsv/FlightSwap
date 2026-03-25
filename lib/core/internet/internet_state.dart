import 'package:equatable/equatable.dart';

enum InternetStatusX { connected, disconnected }

class InternetState extends Equatable {
  const InternetState(this.status);
  final InternetStatusX status;
  @override
  List<Object?> get props => [status];
}
