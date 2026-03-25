import 'package:equatable/equatable.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../../core/network/response_parser.dart';

class ConversationModel extends Equatable {
  const ConversationModel({
    required this.id,
    required this.peerId,
    required this.name,
    required this.lastMessage,
    required this.unreadCount,
    this.updatedAt,
    this.peer,
  });

  final int id;
  final int peerId;
  final String name;
  final String lastMessage;
  final int unreadCount;
  final DateTime? updatedAt;
  final UserModel? peer;

  String get displayName => name.isEmpty ? 'Unknown User' : name;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    final peerMap = _readPeerMap(json);
    final lastMessageMap = _readNestedMap(json, const [
      'last_message',
      'lastMessage',
      'message_data',
    ]);

    return ConversationModel(
      id: ResponseParser.toInt(json['conversation_id'] ?? json['id']),
      peerId: ResponseParser.toInt(
        peerMap['id'] ??
            json['peer_id'] ??
            json['other_user_id'] ??
            json['recipient_id'] ??
            json['receiver_id'] ??
            json['user_id'],
      ),
      name: ResponseParser.string(
        peerMap['full_name'] ??
            peerMap['name'] ??
            json['recipient_name'] ??
            json['receiver_name'] ??
            json['name'],
      ),
      lastMessage: ResponseParser.string(
        lastMessageMap['message'] ??
            json['last_message'] ??
            json['message'] ??
            json['body'],
      ),
      unreadCount: ResponseParser.toInt(
        json['unread_count'] ?? json['unread'] ?? json['unread_messages_count'],
      ),
      updatedAt: ResponseParser.toDateTime(
        json['updated_at'] ??
            lastMessageMap['created_at'] ??
            json['created_at'],
      ),
      peer: peerMap.isEmpty ? null : UserModel.fromJson(peerMap),
    );
  }

  static Map<String, dynamic> _readPeerMap(Map<String, dynamic> json) {
    return _readNestedMap(json, const [
      'other_user',
      'user',
      'participant',
      'recipient',
      'receiver',
      'peer',
    ]);
  }

  static Map<String, dynamic> _readNestedMap(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return const <String, dynamic>{};
  }

  @override
  List<Object?> get props => [
    id,
    peerId,
    name,
    lastMessage,
    unreadCount,
    updatedAt,
    peer,
  ];
}
