import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../data/models/report_model.dart';
import '../data/repositories/reports_repository.dart';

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
      if (!mounted) return;
      setState(() {
        _reports = result.items.map(_ReportItem.fromModel).toList();
        if (_reports.isEmpty) {
          _reports = _ReportItem.demoItems;
        }
        _page = result.currentPage;
        _lastPage = result.lastPage;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _reports = _ReportItem.demoItems;
        _loading = false;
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
      backgroundColor: Colors.black,
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: AdaptiveBody(
          maxWidth: 700,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: SizedBox(
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_ios_new,
                                  color: Colors.white,
                                  size: 13,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Back',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Text(
                        context.tr('reports'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: const Color(0xFF1A1A1A),
                  onRefresh: _load,
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : ListView.separated(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                          itemCount: _reports.length + (_loadingMore ? 1 : 0),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            if (index == _reports.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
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
            ],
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

  bool get _isProcessing {
    final s = item.status.toLowerCase();
    return s == 'processing' || s == 'pending' || s.contains('process');
  }

  bool get _isFinished {
    final s = item.status.toLowerCase();
    return s == 'finished' ||
        s == 'resolved' ||
        s == 'completed' ||
        s == 'done';
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel = _isProcessing
        ? 'Processing'
        : _isFinished
            ? 'Finished'
            : item.status;
    final statusColor =
        _isProcessing ? const Color(0xFFF78A1D) : const Color(0xFF29C85A);
    // Video: expand chevron only on Finished cards.
    final showExpand = _isFinished || item.adminReply != null;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, showExpand ? 4 : 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4A6FA5), width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                item.id,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppFonts.s15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.displayName,
                  style: const TextStyle(
                    color: Color(0xFFD4B45A),
                    fontSize: AppFonts.s15,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                _isProcessing ? Icons.sync : Icons.done_all,
                color: statusColor,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.text.isEmpty ? '—' : item.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: AppFonts.s13,
                height: 1.4,
              ),
            ),
          ),
          if (item.expanded && showExpand) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Image.asset(
                      'assets/images/roster_dummy.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stackTrace) => Container(
                        color: const Color(0xFF1E293B),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.flight,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Image.asset(
                      'assets/images/ui/checkbox.png',
                      width: 28,
                      height: 28,
                      errorBuilder: (_, error, stackTrace) => const Icon(
                        Icons.check_circle,
                        color: Color(0xFF29C85A),
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (showExpand)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 8, 2),
                  child: Icon(
                    item.expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
        ],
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

  String get displayName {
    final code = userCode.trim();
    if (code.isNotEmpty && code != '---') return code;
    return userName;
  }

  _ReportItem copyWith({bool? expanded}) => _ReportItem(
        id: id,
        userName: userName,
        userCode: userCode,
        status: status,
        text: text,
        adminReply: adminReply,
        expanded: expanded ?? this.expanded,
      );

  factory _ReportItem.fromModel(ReportModel model) {
    final rawId = model.id.trim();
    final id = rawId.isEmpty
        ? 'R00000'
        : rawId.startsWith('R')
            ? rawId
            : 'R$rawId';
    return _ReportItem(
      id: id,
      userName: model.userName,
      userCode: model.userCode,
      status: model.status,
      text: model.text,
      adminReply: model.adminReply,
    );
  }

  static const demoItems = <_ReportItem>[
    _ReportItem(
      id: 'R12343',
      userName: 'User-221231',
      userCode: 'User-221231',
      status: 'Processing',
      text:
          'Test Test Test Test Test Test Test Test Test\nTest Test Test Test Test Test Test Test Test\nTest Test Test Test Test Test Test Test Test',
    ),
    _ReportItem(
      id: 'R12343',
      userName: 'Ahmed Khaled',
      userCode: 'Ahmed Khaled',
      status: 'Finished',
      text:
          'Test Test Test Test Test Test Test Test Test\nTest Test Test Test Test Test Test Test Test\nTest Test Test Test Test Test Test Test Test',
      adminReply: 'Reviewed and closed.',
    ),
  ];
}
