import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/starry_background.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../data/repositories/notification_list_repository.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationListRepository _repository;
  List<Map<String, dynamic>> _notifications = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = NotificationListRepository(context.read<AuthRepository>());
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _repository.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = result.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _markRead(Map<String, dynamic> notification) async {
    final id = _readId(notification);
    if (id == null) return;

    try {
      await _repository.markAsRead(id);
      if (!mounted) return;
      setState(() {
        final index = _notifications.indexOf(notification);
        if (index >= 0) {
          _notifications[index] = {
            ...notification,
            'is_read': true,
            'read': true,
          };
        }
      });
    } catch (_) {}
  }

  int? _readId(Map<String, dynamic> notification) {
    final raw = notification['id'] ?? notification['notification_id'];
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }

  Color _borderColor(Map<String, dynamic> notification) {
    final type = (notification['type'] ??
            notification['notification_type'] ??
            notification['label'] ??
            '')
        .toString()
        .toLowerCase();
    if (type.contains('match')) return AppColors.matchAccent;
    if (type.contains('offer')) return AppColors.swapAccent;
    return AppColors.cardBorder;
  }

  String _title(Map<String, dynamic> notification) {
    return (notification['title'] ??
            notification['subject'] ??
            notification['message'] ??
            notification['body'] ??
            'Notification')
        .toString();
  }

  String _subtitle(Map<String, dynamic> notification) {
    return (notification['extra'] ??
            notification['subtitle'] ??
            notification['details'] ??
            notification['description'] ??
            '')
        .toString();
  }

  String _label(Map<String, dynamic> notification) {
    final type = (notification['type'] ??
            notification['notification_type'] ??
            'Alert')
        .toString();
    if (type.isEmpty) return 'Alert';
    return type[0].toUpperCase() + type.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.flight),
      body: StarryBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white24, width: 1.2),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new,
                                color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'Back',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    context.tr('loadFailed'),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: _loadNotifications,
                                    child: Text(context.tr('retry')),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _notifications.isEmpty
                            ? Center(
                                child: Text(
                                  context.tr('noNotifications'),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _loadNotifications,
                                child: ListView.builder(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 16),
                                  itemCount: _notifications.length,
                                  itemBuilder: (context, index) {
                                    final notif = _notifications[index];
                                    final isRead = notif['is_read'] == true ||
                                        notif['read'] == true;

                                    return GestureDetector(
                                      onTap: () => _markRead(notif),
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 16),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.25),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _borderColor(notif),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _label(notif),
                                                    style: TextStyle(
                                                      color: _borderColor(notif),
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    _title(notif),
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight
                                                          .w700,
                                                      fontSize: 16,
                                                      decoration: isRead
                                                          ? TextDecoration
                                                              .lineThrough
                                                          : null,
                                                    ),
                                                  ),
                                                  if (_subtitle(notif)
                                                      .isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      _subtitle(notif),
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            if (!isRead)
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.success,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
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
