import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../shared/more_ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _loading = true;
  String? _error;
  List<_ReportItem> _reports = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      final response = await dio.get(ApiEndpoints.myReports);
      final list = ResponseParser.dataList(
        response.data,
      ).map(_ReportItem.fromJson).toList();
      setState(() {
        _reports = list;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _reports = const [];
        _loading = false;
        _error = errorMessageFrom(e, fallback: 'Could not load reports');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: 'Reports'),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _reports.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(16, 80, 16, 12),
                  children: [
                    Center(
                      child: Text(
                        _error ?? 'No reports yet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MoreUi.text(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  itemBuilder: (context, index) {
                    final item = _reports[index];
                    return _ReportCard(
                      item: item,
                      onToggle: () => setState(() {
                        _reports = [
                          for (int i = 0; i < _reports.length; i++)
                            if (i == index)
                              _reports[i].copyWith(
                                expanded: !_reports[i].expanded,
                              )
                            else
                              _reports[i],
                        ];
                      }),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemCount: _reports.length,
                ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.item, required this.onToggle});
  final _ReportItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final processing = item.status.toLowerCase() == 'processing';
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2F6FD8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                item.id,
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.userCode,
                  style: const TextStyle(
                    color: Color(0xFFF0C531),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                item.status,
                style: TextStyle(
                  color: processing
                      ? const Color(0xFFF78A1D)
                      : const Color(0xFF29C85A),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                processing ? Icons.refresh : Icons.done,
                color: processing
                    ? const Color(0xFFF78A1D)
                    : const Color(0xFF29C85A),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _BubbleBox(text: item.text),
          if (item.expanded && item.adminReply != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Admin',
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _BubbleBox(text: item.adminReply!),
          ],
          const SizedBox(height: 6),
          InkWell(
            onTap: item.adminReply == null ? null : onToggle,
            child: Icon(
              item.expanded
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: item.adminReply == null
                  ? Colors.transparent
                  : MoreUi.muted(context),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleBox extends StatelessWidget {
  const _BubbleBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MoreUi.isDark(context)
            ? const Color(0xFF173B77)
            : const Color(0xFF6E9BE5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
      ),
    );
  }
}

class _ReportItem {
  const _ReportItem({
    required this.id,
    required this.userCode,
    required this.status,
    required this.text,
    this.adminReply,
    this.expanded = false,
  });

  final String id;
  final String userCode;
  final String status;
  final String text;
  final String? adminReply;
  final bool expanded;

  _ReportItem copyWith({bool? expanded}) => _ReportItem(
    id: id,
    userCode: userCode,
    status: status,
    text: text,
    adminReply: adminReply,
    expanded: expanded ?? this.expanded,
  );

  factory _ReportItem.fromJson(Map<String, dynamic> json) {
    return _ReportItem(
      id: (json['report_id'] ?? json['id'] ?? 'R12343').toString(),
      userCode:
          (json['reported_user_code'] ?? json['user_code'] ?? 'User-221231')
              .toString(),
      status: (json['status'] ?? 'Processing').toString(),
      text: (json['details'] ?? json['reason'] ?? json['message'] ?? '')
          .toString(),
      adminReply: json['admin_reply']?.toString(),
    );
  }
}
