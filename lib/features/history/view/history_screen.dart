import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../data/models/history_model.dart';
import '../data/repositories/history_repository.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HistoryCubit(HistoryRepository(context.read<AuthRepository>()))
            ..fetchHistory(),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : AppColors.primary;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
      bottomNavigationBar: const AppBottomNavBar(
        currentItem: AppNavItem.history,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              'History',
              style: TextStyle(
                color: titleColor,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _HistorySearchField(controller: _searchController),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: BlocBuilder<HistoryCubit, HistoryState>(
                builder: (context, state) {
                  if (state.loading && state.trips.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final trips = state.trips.where((trip) {
                    if (_query.isEmpty) return true;
                    return trip.flightNumber.toLowerCase().contains(_query) ||
                        trip.departure.toLowerCase().contains(_query) ||
                        trip.arrival.toLowerCase().contains(_query) ||
                        trip.date.toLowerCase().contains(_query);
                  }).toList();

                  if (trips.isEmpty) {
                    return Center(
                      child: Text(
                        state.error ?? 'No trips found',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<HistoryCubit>().fetchHistory(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: trips.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          _HistoryCard(trip: trips[index], isDark: isDark),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistorySearchField extends StatelessWidget {
  const _HistorySearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31,
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : const Color(0xFF434343),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1B2030)
              : const Color(0xFFE8EBF1),
          hintText: 'Flight number',
          hintStyle: const TextStyle(color: Color(0xFF8C8F99), fontSize: 15),
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 2),
            child: CircleAvatar(
              radius: 13,
              backgroundColor: Color(0xFF3B78E7),
              child: Icon(Icons.search, color: Colors.white, size: 18),
            ),
          ),
          suffixIcon: const Icon(Icons.tune, color: Color(0xFF3B78E7)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF9AA7BE)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF9AA7BE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF3B78E7)),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.trip, required this.isDark});

  final HistoryModel trip;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final primaryBlue = const Color(0xFF10B7FF);
    final labelBlue = const Color(0xFF2F6FD8);
    final orange = const Color(0xFFFF972D);
    final yellow = const Color(0xFFFFC400);
    final whiteOrGrey = isDark ? Colors.white : const Color(0xFF8A8F9E);
    final border = const Color(0xFF2F6FD8);

    final parsed = DateTime.tryParse(trip.date);
    final monthText = parsed == null
        ? '1.MAR'
        : '${parsed.day}.${_month(parsed.month)}';
    final reportTime = parsed == null ? '19:50' : _reportTime(parsed);
    final loTime = parsed == null ? '19:00' : _loTime(parsed);
    final arrival = trip.arrival.trim().isEmpty
        ? 'OFF'
        : trip.arrival.toUpperCase();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.6),
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                trip.flightNumber.isEmpty
                    ? '--'
                    : trip.flightNumber.toUpperCase(),
                style: TextStyle(
                  color: whiteOrGrey,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Report Time:',
                style: TextStyle(
                  color: labelBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                reportTime,
                style: TextStyle(
                  color: labelBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              const _Tag(text: '10 legs'),
              const SizedBox(width: 6),
              const _Tag(text: 'TVL'),
              const SizedBox(width: 6),
              const _Tag(text: 'CO'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          trip.departure.isEmpty
                              ? 'RUH'
                              : trip.departure.toUpperCase(),
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          monthText,
                          style: const TextStyle(
                            color: Color(0xFF14B0FF),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF14B0FF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LO',
                          style: TextStyle(color: labelBlue, fontSize: 18),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          loTime,
                          style: TextStyle(
                            color: yellow,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          loTime,
                          style: TextStyle(
                            color: yellow,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          loTime,
                          style: TextStyle(
                            color: yellow,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'For',
                  style: TextStyle(
                    color: orange,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          arrival,
                          style: TextStyle(
                            color: arrival == 'OFF' ? orange : primaryBlue,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          monthText,
                          style: const TextStyle(
                            color: Color(0xFF14B0FF),
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF14B0FF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LO',
                          style: TextStyle(color: labelBlue, fontSize: 18),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          arrival == 'OFF' ? 'none' : loTime,
                          style: TextStyle(
                            color: arrival == 'OFF' ? orange : Colors.redAccent,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _month(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }

  String _reportTime(DateTime date) {
    final h = date.hour == 0 ? 19 : date.hour;
    final m = date.minute == 0 ? 50 : date.minute;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String _loTime(DateTime date) {
    final h = date.hour == 0 ? 19 : date.hour;
    final m = date.minute == 0 ? 0 : date.minute;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF3E3200),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFC400)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFC400),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
