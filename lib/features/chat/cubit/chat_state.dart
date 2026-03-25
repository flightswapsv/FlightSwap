import 'package:equatable/equatable.dart';

class ChatState extends Equatable {
  const ChatState({this.loading = false, this.error});
  final bool loading;
  final String? error;
  @override
  List<Object?> get props => [loading, error];
}
