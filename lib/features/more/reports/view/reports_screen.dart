import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../data/models/report_model.dart';
import '../data/repositories/reports_repository.dart';
import '../../shared/more_ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ReportsRepository _repository;
  final ScrollController _scrollController = ScrollController();
  bool _loading = true;
  bool _loadingMore = false;
  int _page = 1;
  int _lastPage = 1;
  String? _error;
  List<_ReportItem> _reports = const [];

  @override
  void initState() {
    super.initState();
    _repository = ReportsRepository(context.read<AuthRepository>());
    _scrollController.addListener(_onScroll);
    _load();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (_scrollController.offset >= max - 200) _loadMore();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _page = 1;
      _lastPage = 1;
      _reports = const [];
    });
    try {
      final result = await _repository.getMyReports(page: 1);
      setState(() {
        _reports = result.items.map(_ReportItem.fromModel).toList();
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _reports = const [];
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadReports'),
        );
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final result = await _repository.getMyReports(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _reports = [..._reports, ...result.items.map(_ReportItem.fromModel)];
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: context.tr('reports')),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 700,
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
                        _error ?? context.tr('noReportsYet'),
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
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  itemCount: _reports.length + (_loadingMore ? 1 : 0),
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (index == _reports.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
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
                ),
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
    final normalizedStatus = item.status.toLowerCase();
    final processing =
        normalizedStatus == 'processing' || normalizedStatus == 'pending';
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
      decoration: BoxDecoration(
        color: MoreUi.isDark(context) ? const Color(0xFF0F172A).withValues(alpha: 0.6) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MoreUi.isDark(context) ? const Color(0xFF334155) : const Color(0xFF2F6FD8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                item.id,
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.userName,
                      style: TextStyle(
                        color: MoreUi.text(context),
                        fontSize: AppFonts.s14,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.userCode,
                      style: const TextStyle(
                        color: Color(0xFFF0C531),
                        fontSize: AppFonts.s16,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(
                item.status,
                style: TextStyle(
                  color: processing
                      ? const Color(0xFFF78A1D)
                      : const Color(0xFF29C85A),
                  fontSize: AppFonts.s16,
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
                context.tr('admin'),
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s15,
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
            ? const Color(0xFF58A9B7).withValues(alpha: 0.3)
            : const Color(0xFF6E9BE5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: AppFonts.s14, height: 1.5),
      ),
    );
  }
}

class _ReportItem {
  const _ReportItem({
    required this.id,
    required this.userName,
    required this.userCode,
    required this.status,
    required this.text,
    this.adminReply,
    this.expanded = false,
  });

  final String id;
  final String userName;
  final String userCode;
  final String status;
  final String text;
  final String? adminReply;
  final bool expanded;

  _ReportItem copyWith({bool? expanded}) => _ReportItem(
    id: id,
    userName: userName,
    userCode: userCode,
    status: status,
    text: text,
    adminReply: adminReply,
    expanded: expanded ?? this.expanded,
  );

  factory _ReportItem.fromModel(ReportModel model) => _ReportItem(
    id: model.id,
    userName: model.userName,
    userCode: model.userCode,
    status: model.status,
    text: model.text,
    adminReply: model.adminReply,
  );
}
