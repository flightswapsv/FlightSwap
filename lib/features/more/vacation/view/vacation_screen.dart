import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../shared/more_ui.dart';

class VacationScreen extends StatefulWidget {
  const VacationScreen({super.key});

  @override
  State<VacationScreen> createState() => _VacationScreenState();
}

class _VacationScreenState extends State<VacationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _offerController = TextEditingController(
    text: 'MAR',
  );
  final TextEditingController _askController = TextEditingController(
    text: 'APR',
  );
  bool _myVacation = true;
  bool _showComposer = false;
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  int? _selectedPublishedTripId;
  List<_VacationItem> _items = const [];
  List<_VacationItem> _filtered = const [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilter);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      final endpoint = _myVacation
          ? ApiEndpoints.vacationSwapHistory
          : ApiEndpoints.vacationSwaps;
      final response = await dio.get(endpoint);
      final items = ResponseParser.dataList(
        response.data,
      ).map(_VacationItem.fromJson).toList();
      setState(() {
        _items = items;
        _loading = false;
        _error = null;
      });
      _applyFilter();
    } catch (e) {
      setState(() {
        _items = const [];
        _loading = false;
        _error = errorMessageFrom(e, fallback: 'Could not load vacation swaps');
      });
      _applyFilter();
    }
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filtered = _items.where((item) {
        if (query.isEmpty) return true;
        return item.flightNumber.toLowerCase().contains(query) ||
            item.offerMonth.toLowerCase().contains(query) ||
            item.askMonth.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _publish() async {
    if (_selectedPublishedTripId == null || _selectedPublishedTripId == 0) {
      showAppErrorSnackBar(context, 'Select a vacation swap first');
      return;
    }

    setState(() => _submitting = true);
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      await dio.post(
        ApiEndpoints.vacationSwapRequest,
        data: {
          'published_trip_id': _selectedPublishedTripId,
          'message':
              'Offer ${_offerController.text.trim()} for ${_askController.text.trim()}',
        },
      );
      if (!mounted) return;
      setState(() {
        _showComposer = false;
        _submitting = false;
        _selectedPublishedTripId = null;
      });
      showAppSuccessSnackBar(context, 'Vacation request was sent');
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppErrorSnackBar(
        context,
        errorMessageFrom(e, fallback: 'Could not send vacation request.'),
      );
    }
  }

  Future<void> _pickMonth(
    TextEditingController controller, {
    bool applyLabel = false,
  }) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _MonthPickerDialog(
        initialValue: controller.text,
        applyLabel: applyLabel,
      ),
    );
    if (selected != null) {
      setState(() => controller.text = selected);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _offerController.dispose();
    _askController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = MoreUi.text(context);
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: 'Vacation'),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                _VacationTabs(
                  myVacation: _myVacation,
                  onChanged: (value) {
                    setState(() {
                      _myVacation = value;
                      _showComposer = false;
                      _selectedPublishedTripId = null;
                    });
                    _load();
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (!_myVacation) ...[
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showComposer = !_showComposer),
                        child: CircleAvatar(
                          radius: 12.5,
                          backgroundColor: MoreUi.isDark(context)
                              ? Colors.white
                              : const Color(0xFFE6E6E6),
                          child: Icon(Icons.add, size: 21, color: textColor),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: _SearchField(controller: _searchController),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_showComposer) ...[
                  _VacationComposer(
                    offerController: _offerController,
                    askController: _askController,
                    submitting: _submitting,
                    onOfferTap: () => _pickMonth(_offerController),
                    onAskTap: () =>
                        _pickMonth(_askController, applyLabel: true),
                    onPublish: _publish,
                    onCancel: () => setState(() => _showComposer = false),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 50),
                    child: CircularProgressIndicator(),
                  )
                else if (_filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Text(
                      _error ?? 'No vacation swaps found',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MoreUi.text(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  ..._filtered.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _VacationCard(
                        item: item,
                        requestable: !_myVacation && !item.closed,
                        onExpand: () {
                          if (_myVacation) return;
                          setState(() {
                            _selectedPublishedTripId = item.id;
                            _offerController.text = item.offerMonth;
                            _askController.text = item.askMonth;
                            _showComposer = true;
                          });
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VacationTabs extends StatelessWidget {
  const _VacationTabs({required this.myVacation, required this.onChanged});
  final bool myVacation;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFE4E7EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              title: 'My vacation',
              selected: myVacation,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _TabButton(
              title: 'Brows',
              selected: !myVacation,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3B78E7) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF2F6FD8),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31,
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: MoreUi.isDark(context)
              ? Colors.black
              : const Color(0xFF434343),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFE8EBF1),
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
        ),
      ),
    );
  }
}

class _VacationComposer extends StatelessWidget {
  const _VacationComposer({
    required this.offerController,
    required this.askController,
    required this.submitting,
    required this.onOfferTap,
    required this.onAskTap,
    required this.onPublish,
    required this.onCancel,
  });

  final TextEditingController offerController;
  final TextEditingController askController;
  final bool submitting;
  final VoidCallback onOfferTap;
  final VoidCallback onAskTap;
  final VoidCallback onPublish;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            _BluePill(label: 'OFFER'),
            _BluePill(label: 'ASK'),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DatePill(label: 'Date', onTap: onOfferTap),
            ),
            const SizedBox(width: 18),
            const Text(
              'FOR',
              style: TextStyle(
                color: Color(0xFFF78A1D),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _DatePill(label: 'Date', onTap: onAskTap),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _VacationCard(
          item: _VacationItem(
            id: 0,
            flightNumber: 'REQUEST',
            offerMonth: offerController.text,
            askMonth: askController.text,
          ),
          onExpand: onOfferTap,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            ElevatedButton(
              onPressed: submitting ? null : onPublish,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B78E7),
                foregroundColor: Colors.white,
                minimumSize: const Size(108, 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Publish',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: onCancel,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4040),
                foregroundColor: Colors.white,
                minimumSize: const Size(92, 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VacationCard extends StatelessWidget {
  const _VacationCard({
    required this.item,
    required this.onExpand,
    this.requestable = false,
  });
  final _VacationItem item;
  final VoidCallback onExpand;
  final bool requestable;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: item.closed ? 84 : 78,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2F6FD8), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _MonthText(item.offerMonth)),
              const Text(
                'For',
                style: TextStyle(
                  color: Color(0xFFF78A1D),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(child: _MonthText(item.askMonth, alignEnd: true)),
            ],
          ),
          if (!item.closed)
            GestureDetector(
              onTap: onExpand,
              child: Icon(
                requestable ? Icons.send_outlined : Icons.keyboard_arrow_down,
                color: const Color(0xFF2F6FD8),
                size: 26,
              ),
            )
          else
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4040),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'CLOSE',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF2F6FD8)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.chat_bubble,
                    color: Color(0xFF2F6FD8),
                    size: 18,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MonthText extends StatelessWidget {
  const _MonthText(this.value, {this.alignEnd = false});
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Text(
      value.toUpperCase(),
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      style: const TextStyle(
        color: Color(0xFF2F6FD8),
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.calendar_month_outlined, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: MoreUi.text(context),
          side: const BorderSide(color: Color(0xFF2F6FD8)),
          minimumSize: const Size(76, 30),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _BluePill extends StatelessWidget {
  const _BluePill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF3B78E7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({
    required this.initialValue,
    required this.applyLabel,
  });
  final String initialValue;
  final bool applyLabel;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  static const months = [
    'Mar',
    'Apr',
    'Sep',
    'Jun',
    'Jul',
    'Mar',
    'Apr',
    'Sep',
    'Sep',
    'Apr',
    'Sep',
    'Jun',
  ];
  late String selected;

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue.isEmpty ? 'Sep' : widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: MoreUi.bg(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF2F6FD8)),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: months.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisExtent: 36,
              ),
              itemBuilder: (context, index) {
                final month = months[index];
                final active = month.toLowerCase() == selected.toLowerCase();
                return GestureDetector(
                  onTap: () => setState(() => selected = month),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF3B78E7)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        month,
                        style: TextStyle(
                          color: active ? Colors.white : MoreUi.text(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, selected),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B78E7),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  widget.applyLabel ? 'Select' : 'Apply',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF4040),
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VacationItem {
  const _VacationItem({
    required this.id,
    required this.flightNumber,
    required this.offerMonth,
    required this.askMonth,
    this.closed = false,
  });

  final int id;
  final String flightNumber;
  final String offerMonth;
  final String askMonth;
  final bool closed;

  factory _VacationItem.fromJson(Map<String, dynamic> json) {
    final trip = _readTrip(json);
    return _VacationItem(
      id: _toInt(trip['id'] ?? json['id'] ?? json['swap_id']),
      flightNumber:
          (trip['flight_number'] ?? json['employee_id'] ?? json['id'] ?? '--')
              .toString(),
      offerMonth: _monthLabel(
        trip['date'] ??
            json['offer_month'] ??
            json['published_month'] ??
            json['from_month'],
        fallback: 'MAR',
      ),
      askMonth: _monthLabel(
        json['requested_date'] ??
            json['ask_month'] ??
            json['requested_month'] ??
            json['to_month'],
        fallback: 'APR',
      ),
      closed: _toBool(
        json['closed'] ?? json['is_closed'] ?? json['status'] == 'closed',
      ),
    );
  }

  static Map<String, dynamic> _readTrip(Map<String, dynamic> json) {
    for (final key in ['published_trip', 'trip', 'flight']) {
      final value = json[key];
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }
    return json;
  }

  static int _toInt(dynamic value) =>
      int.tryParse(value?.toString() ?? '') ?? 0;
  static String _monthLabel(dynamic value, {required String fallback}) {
    final raw = value?.toString();
    if (raw == null || raw.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      return DateFormat('MMM').format(parsed).toUpperCase();
    }
    return raw.toUpperCase();
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    final norm = value?.toString().toLowerCase();
    return norm == 'true' || norm == '1';
  }
}
