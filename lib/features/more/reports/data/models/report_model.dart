import 'package:equatable/equatable.dart';

class ReportModel extends Equatable {
  const ReportModel({
    required this.id,
    required this.userName,
    required this.userCode,
    required this.status,
    required this.text,
    this.adminReply,
  });

  final String id;
  final String userName;
  final String userCode;
  final String status;
  final String text;
  final String? adminReply;

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    final reportedUser = json['reported_user'] is Map
        ? Map<String, dynamic>.from(json['reported_user'] as Map)
        : const <String, dynamic>{};

    final userCode =
        (reportedUser['employee_id'] ??
                json['reported_user_code'] ??
                json['user_code'])
            ?.toString()
            .trim();

    final userName = (reportedUser['name'] ?? json['reported_user_name'])
        ?.toString()
        .trim();

    return ReportModel(
      id: (json['report_id'] ?? json['id'] ?? '').toString(),
      userName:
          (userName?.isNotEmpty == true ? userName : 'Unknown User') ??
          'Unknown User',
      userCode:
          (userCode?.isNotEmpty == true
              ? userCode
              : (userName?.isNotEmpty == true ? userName : '---')) ??
          '---',
      status: (json['status'] ?? 'pending').toString(),
      text: (json['details'] ?? json['reason'] ?? json['message'] ?? '')
          .toString(),
      adminReply: (json['resolution'] ?? json['admin_reply'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, userName, userCode, status, text, adminReply];
}
