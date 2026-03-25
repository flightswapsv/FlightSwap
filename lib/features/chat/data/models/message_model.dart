import 'package:equatable/equatable.dart';

import '../../../../core/network/response_parser.dart';

class MessageModel extends Equatable {
  const MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    this.messageType = 'text',
    this.deliveryStatus,
    this.createdAt,
  });

  final int id;
  final int senderId;
  final int receiverId;
  final String message;
  final String messageType;
  final String? deliveryStatus;
  final DateTime? createdAt;

  bool isMine(int currentUserId) => senderId == currentUserId;

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: ResponseParser.toInt(json['message_id'] ?? json['id']),
      senderId: ResponseParser.toInt(json['sender_id'] ?? json['from_user_id']),
      receiverId: ResponseParser.toInt(
        json['receiver_id'] ?? json['to_user_id'],
      ),
      message: ResponseParser.string(
        json['message'] ?? json['body'] ?? json['content'],
      ),
      messageType: ResponseParser.string(
        json['message_type'],
        fallback: 'text',
      ),
      deliveryStatus:
          ResponseParser.string(json['delivery_status'], fallback: '').isEmpty
          ? null
          : ResponseParser.string(json['delivery_status']),
      createdAt: ResponseParser.toDateTime(json['created_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    senderId,
    receiverId,
    message,
    messageType,
    deliveryStatus,
    createdAt,
  ];
}
