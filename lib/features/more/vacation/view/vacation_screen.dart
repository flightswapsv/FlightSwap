import 'dart:ui';
import 'package:flight_swap/core/theme/app_fonts.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/response_parser.dart';
import '../../../../core/widgets/adaptive_layout.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../chat/data/models/conversation_model.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../../../core/router/route_names.dart';
import '../../shared/more_ui.dart';

const List<String> _monthCodes = <String>[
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

const Map<String, String> _englishMonthAliases = <String, String>{
  'JANUARY': 'JAN',
  'FEBRUARY': 'FEB',
  'MARCH': 'MAR',
  'APRIL': 'APR',
  'MAY': 'MAY',
  'JUNE': 'JUN',
  'JULY': 'JUL',
  'AUGUST': 'AUG',
  'SEPTEMBER': 'SEP',
  'OCTOBER': 'OCT',
  'NOVEMBER': 'NOV',
  'DECEMBER': 'DEC',
};

const Map<String, String> _arabicMonthAliases = <String, String>{
  'يناير': 'JAN',
  'فبراير': 'FEB',
  'مارس': 'MAR',
  'أبريل': 'APR',
  'ابريل': 'APR',
  'مايو': 'MAY',
  'يونيو': 'JUN',
  'يوليو': 'JUL',
  'أغسطس': 'AUG',
  'اغسطس': 'AUG',
  'سبتمبر': 'SEP',
  'أكتوبر': 'OCT',
  'اكتوبر': 'OCT',
  'نوفمبر': 'NOV',
  'ديسمبر': 'DEC',
};

String _normalizeMonthCode(String value, {required String fallback}) {
  final raw = value.trim();
  if (raw.isEmpty) return fallback;

  final parsed = DateTime.tryParse(raw);
  if (parsed != null) {
    return DateFormat('MMM', 'en').format(parsed).toUpperCase();
  }

  final upper = raw.toUpperCase();
  for (final code in _monthCodes) {
    if (upper.startsWith(code)) return code;
  }

  final englishAlias = _englishMonthAliases[upper];
  if (englishAlias != null) return englishAlias;

  final arabicAlias = _arabicMonthAliases[raw];
  if (arabicAlias != null) return arabicAlias;

  return fallback;
}

String _localizedMonthLabel(BuildContext context, String value) {
  final code = _normalizeMonthCode(value, fallback: value.toUpperCase());
  switch (code) {
    case 'JAN':
      return context.tr('monthJan');
    case 'FEB':
      return context.tr('monthFeb');
    case 'MAR':
      return context.tr('monthMar');
    case 'APR':
      return context.tr('monthApr');
    case 'MAY':
      return context.tr('monthMay');
    case 'JUN':
      return context.tr('monthJun');
    case 'JUL':
      return context.tr('monthJul');
    case 'AUG':
      return context.tr('monthAug');
    case 'SEP':
      return context.tr('monthSep');
    case 'OCT':
      return context.tr('monthOct');
    case 'NOV':
      return context.tr('monthNov');
    case 'DEC':
      return context.tr('monthDec');
    default:
      return code;
  }
}

class VacationScreen extends StatefulWidget {
  const VacationScreen({super.key});

  @override
  State<VacationScreen> createState() => _VacationScreenState();
}

class _VacationScreenState extends State<VacationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _offerController = TextEditingController();
  final TextEditingController _askController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _offerMonth = '';
  String _askMonth = '';
  bool _myVacation = true;
  bool _showComposer = false;
  bool _showFilter = false;
  String _filterOfferMonth = '';
  String _filterAskMonth = '';
  bool _loading = true;
  bool _loadingMore = false;
  bool _submitting = false;
  int _page = 1;
  int _lastPage = 1;
  String? _error;
  int? _selectedPublishedTripId;
  List<_VacationItem> _items = const [];
  List<_VacationItem> _filtered = const [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilter);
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
      _items = const [];
    });
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      final endpoint = _myVacation
          ? ApiEndpoints.myVacations
          : ApiEndpoints.browseVacations;
      final response = await dio.get(endpoint, queryParameters: {'page': 1});
      final rows = _extractVacationRows(response.data);
      final items = rows.map(_VacationItem.fromJson).toList();
      final pag = ResponseParser.extractPagination(response.data);
      setState(() {
        _items = items;
        _page = pag.$1;
        _lastPage = pag.$2;
        _selectedPublishedTripId =
            items.any(
              (item) => _publishedTripIdOf(item) == _selectedPublishedTripId,
            )
            ? _selectedPublishedTripId
            : null;
        _loading = false;
        _error = null;
      });
      _applyFilter();
    } catch (e) {
      setState(() {
        _items = const [];
        _loading = false;
        _error = errorMessageFrom(
          e,
          fallback: context.tr('couldNotLoadVacationSwaps'),
        );
      });
      _applyFilter();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _lastPage) return;
    setState(() => _loadingMore = true);
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      final endpoint = _myVacation
          ? ApiEndpoints.myVacations
          : ApiEndpoints.browseVacations;
      final response = await dio.get(
        endpoint,
        queryParameters: {'page': _page + 1},
      );
      final rows = _extractVacationRows(response.data);
      final newItems = rows.map(_VacationItem.fromJson).toList();
      final pag = ResponseParser.extractPagination(response.data);
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...newItems];
        _page = pag.$1;
        _lastPage = pag.$2;
        _loadingMore = false;
      });
      _applyFilter();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  List<Map<String, dynamic>> _extractVacationRows(dynamic raw) {
    final root = ResponseParser.asMap(raw);
    final dataMap = ResponseParser.asMap(root['data']);

    final directCandidates = <dynamic>[
      raw,
      root['items'],
      root['swaps'],
      root['favorite'],
      root['results'],
      root['rows'],
      root['data'],
      dataMap['items'],
      dataMap['swaps'],
      dataMap['favorite'],
      dataMap['results'],
      dataMap['rows'],
      dataMap['data'],
    ];

    for (final candidate in directCandidates) {
      final list = ResponseParser.asMapList(candidate);
      if (list.isNotEmpty) return list;
    }

    final parsed = ResponseParser.dataList(raw);
    if (parsed.isNotEmpty) return parsed;

    return _findTripLikeList(root);
  }

  List<Map<String, dynamic>> _findTripLikeList(dynamic node, {int depth = 0}) {
    if (depth > 7) return const [];

    final list = ResponseParser.asMapList(node);
    if (list.isNotEmpty && list.any(_looksLikeVacationRow)) {
      return list;
    }

    final map = ResponseParser.asMap(node);
    if (map.isEmpty) return const [];

    for (final value in map.values) {
      final found = _findTripLikeList(value, depth: depth + 1);
      if (found.isNotEmpty) return found;
    }

    return const [];
  }

  bool _looksLikeVacationRow(Map<String, dynamic> row) {
    const keys = <String>{
      'id',
      'swap_id',
      'trip_id',
      'published_trip_id',
      'trip',
      'published_trip',
      'flight',
      'offer_month',
      'ask_month',
      'published_month',
      'requested_month',
      'from_month',
      'to_month',
      'date',
      'requested_date',
    };
    for (final key in keys) {
      if (row.containsKey(key)) return true;
    }
    return false;
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    final offerFilter = _filterOfferMonth.trim().toUpperCase();
    final askFilter = _filterAskMonth.trim().toUpperCase();
    setState(() {
      _filtered = _items.where((item) {
        if (query.isNotEmpty &&
            !item.flightNumber.toLowerCase().contains(query) &&
            !item.offerMonth.toLowerCase().contains(query) &&
            !item.askMonth.toLowerCase().contains(query)) {
          return false;
        }
        if (offerFilter.isNotEmpty &&
            item.offerMonth.toUpperCase() != offerFilter) {
          return false;
        }
        if (askFilter.isNotEmpty &&
            item.askMonth.toUpperCase() != askFilter) {
          return false;
        }
        return true;
      }).toList();
    });
  }

  bool get _isFilterApplied =>
      _filterOfferMonth.isNotEmpty || _filterAskMonth.isNotEmpty;

  void _clearVacationFilter() {
    setState(() {
      _filterOfferMonth = '';
      _filterAskMonth = '';
    });
    _applyFilter();
  }

  int _publishedTripIdOf(_VacationItem item) {
    final resolved = item.publishedTripId > 0 ? item.publishedTripId : item.id;
    return resolved > 0 ? resolved : 0;
  }

  void _selectVacationItem(_VacationItem item) {
    if (_myVacation || item.closed) return;
    final id = _publishedTripIdOf(item);
    if (id <= 0) return;

    setState(() {
      _selectedPublishedTripId = _selectedPublishedTripId == id ? null : id;
    });
  }

  void _closeVacationItem() {
    setState(() => _selectedPublishedTripId = null);
  }

  Future<void> _messagePublisher(_VacationItem item) async {
    if (item.userId <= 0) {
      showAppErrorSnackBar(context, context.tr('unknownUser'));
      return;
    }

    final fallbackConversation = ConversationModel(
      id: 0,
      peerId: item.userId,
      name: item.userName.trim().isEmpty
          ? context.tr('unknownUser')
          : item.userName.trim(),
      lastMessage: '',
      unreadCount: 0,
    );

    ConversationModel target = fallbackConversation;

    try {
      final repository = ChatRepository(context.read<AuthRepository>());
      final convPage = await repository.getConversations();
      final existing = _findConversationForUser(
        convPage.items,
        item.userId,
        item.userName,
      );
      if (existing != null) {
        target = existing;
      }
    } catch (_) {

    }

    if (!mounted) return;
    context.push(RouteNames.chat, extra: target);
  }

  String _buttonLabelForMonth(BuildContext context, String value) {
    if (value.trim().isEmpty) return context.tr('date');
    return _localizedMonthLabel(
      context,
      _normalizeMonthCode(value, fallback: value),
    );
  }

  ConversationModel? _findConversationForUser(
    List<ConversationModel> conversations,
    int userId,
    String userName,
  ) {
    for (final item in conversations) {
      if (item.peerId == userId || item.peer?.id == userId) {
        return item;
      }
    }

    final normalizedName = userName.trim().toLowerCase();
    if (normalizedName.isEmpty) return null;

    for (final item in conversations) {
      if (item.displayName.trim().toLowerCase() == normalizedName) {
        return item;
      }
    }

    return null;
  }

  Future<void> _publish() async {
    if (_offerMonth.isEmpty || _askMonth.isEmpty) {
      showAppErrorSnackBar(context, context.tr('pleaseCompleteFields'));
      return;
    }

    setState(() => _submitting = true);
    try {
      final authRepository = context.read<AuthRepository>();
      final dio = DioClient(tokenProvider: () => authRepository.token).dio;
      final user = authRepository.currentUser;

      final payload = <String, dynamic>{
        'publisher_id': user?.id,
        'departure_month': _offerMonth,
        'arrival_month': _askMonth,
      };

      await dio.post(ApiEndpoints.publishVacation, data: payload);

      if (!mounted) return;
      setState(() {
        _showComposer = false;
        _submitting = false;
        _offerMonth = '';
        _askMonth = '';
        _offerController.clear();
        _askController.clear();
      });
      showAppSuccessSnackBar(context, context.tr('vacationPublishedSuccessfully'));
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppErrorSnackBar(
        context,
        errorMessageFrom(
          e,
          fallback: context.tr('couldNotSendVacationRequest'),
        ),
      );
    }
  }

  Future<String?> _pickFilterMonth(String current) async {
    final fallbackMonth = DateFormat('MMM', 'en').format(DateTime.now());
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      builder: (_) => _MonthPickerDialog(
        initialValue: current.isEmpty ? fallbackMonth : current,
      ),
    );
  }

  Future<void> _pickMonth({required bool offer}) async {
    final fallbackMonth = DateFormat('MMM', 'en').format(DateTime.now());
    final currentValue = offer ? _offerMonth : _askMonth;
    final picked = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      builder: (_) => _MonthPickerDialog(
        initialValue: currentValue.isEmpty ? fallbackMonth : currentValue,
      ),
    );
    if (!mounted || picked == null) return;

    setState(() {
      if (offer) {
        _offerMonth = picked;
        _offerController.text = _buttonLabelForMonth(context, picked);
      } else {
        _askMonth = picked;
        _askController.text = _buttonLabelForMonth(context, picked);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _offerController.dispose();
    _askController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasTrips = _filtered.isNotEmpty;
    final showComposerSection = !_loading && _showComposer;
    return Scaffold(
      backgroundColor: MoreUi.bg(context),
      appBar: MoreUi.simpleAppBar(context, title: context.tr('vacation')),
      bottomNavigationBar: const AppBottomNavBar(currentItem: AppNavItem.more),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: AdaptiveBody(
            maxWidth: 700,
            child: SingleChildScrollView(
            controller: _scrollController,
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
                      _showFilter = false;
                      _filterOfferMonth = '';
                      _filterAskMonth = '';
                      _selectedPublishedTripId = null;
                    });
                    _load();
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (_myVacation) ...[
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showComposer = !_showComposer),
                        child: CircleAvatar(
                          radius: 12.5,
                          backgroundColor: const Color(0xFF3B78E7),
                          child: const Icon(Icons.add, size: 21, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: _SearchField(
                        controller: _searchController,
                        isFilterApplied: _isFilterApplied,
                        onFilterTap: () =>
                            setState(() => _showFilter = !_showFilter),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_showFilter) ...[
                  _VacationFilterSection(
                    filterOfferMonth: _filterOfferMonth,
                    filterAskMonth: _filterAskMonth,
                    onPickOfferMonth: () async {
                      final picked = await _pickFilterMonth(_filterOfferMonth);
                      if (picked != null) {
                        setState(() => _filterOfferMonth = picked);
                      }
                    },
                    onPickAskMonth: () async {
                      final picked = await _pickFilterMonth(_filterAskMonth);
                      if (picked != null) {
                        setState(() => _filterAskMonth = picked);
                      }
                    },
                    onSubmit: () {
                      setState(() => _showFilter = false);
                      _applyFilter();
                    },
                    onClear: _clearVacationFilter,
                  ),
                  const SizedBox(height: 14),
                ],
                if (showComposerSection) ...[
                  _VacationComposer(
                    offerController: _offerController,
                    askController: _askController,
                    submitting: _submitting,
                    onOfferTap: () => _pickMonth(offer: true),
                    onAskTap: () => _pickMonth(offer: false),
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
                else if (hasTrips)
                  ..._filtered.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _VacationCard(
                        item: item,
                        requestable: !_myVacation && !item.closed,
                        hideExpandIcon: _myVacation,
                        expanded:
                            !_myVacation &&
                            _selectedPublishedTripId != null &&
                            _publishedTripIdOf(item) ==
                                _selectedPublishedTripId,
                        onSelect: () => _selectVacationItem(item),
                        onExpand: () => _selectVacationItem(item),
                        onClose:
                            !_myVacation &&
                                _selectedPublishedTripId != null &&
                                _publishedTripIdOf(item) ==
                                    _selectedPublishedTripId
                            ? _closeVacationItem
                            : null,
                        onMessage: () => _messagePublisher(item),
                      ),
                    ),
                  )
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MoreUi.text(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else if (showComposerSection)
                  const SizedBox.shrink()
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Text(
                      context.tr('noVacationSwapsFound'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MoreUi.text(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (_loadingMore)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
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
        color: MoreUi.isDark(context)
            ? const Color(0xFF0F172A).withValues(alpha: 0.4)
            : const Color(0xFFE4E7EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              title: context.tr('myVacation'),
              selected: myVacation,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _TabButton(
              title: context.tr('browse'),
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
    final isDark = MoreUi.isDark(context);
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
            color: selected
                ? Colors.white
                : (isDark ? Colors.white70 : const Color(0xFF2F6FD8)),
            fontWeight: FontWeight.w700,
            fontSize: AppFonts.s14,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    this.onFilterTap,
    this.isFilterApplied = false,
  });
  final TextEditingController controller;
  final VoidCallback? onFilterTap;
  final bool isFilterApplied;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31,
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: MoreUi.isDark(context)
              ? Colors.white
              : const Color(0xFF434343),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: MoreUi.isDark(context)
              ? const Color(0xFF0F172A).withValues(alpha: 0.4)
              : const Color(0xFFE8EBF1),
          hintText: context.tr('flightNumber'),
          hintStyle: const TextStyle(color: Color(0xFF8C8F99), fontSize: AppFonts.s15),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 36,
            maxWidth: 36,
            minHeight: 31,
            maxHeight: 31,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 0, right: 0),
            child: Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: 24,
                height: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFF3B78E7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.search, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            maxWidth: 36,
            minHeight: 31,
            maxHeight: 31,
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(left: 0, right: 0),
            child: Align(
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Material(
                      color: const Color(0xFF3B78E7),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onFilterTap,
                        child: const Icon(Icons.tune, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                  if (isFilterApplied)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF3B45),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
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
            borderSide: const BorderSide(color: Color(0xFF9AA7BE)),
          ),
          disabledBorder: OutlineInputBorder(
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
          children: [
            _BluePill(label: context.tr('offer')),
            _BluePill(label: context.tr('ask')),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DatePill(
                label: offerController.text.isEmpty
                    ? context.tr('date')
                    : offerController.text,
                onTap: onOfferTap,
                alignment: Alignment.centerLeft,
                isRequired: offerController.text.isEmpty,
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  context.tr('forLabel'),
                  style: TextStyle(
                    color: Color(0xFFF78A1D),
                    fontSize: AppFonts.s17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: _DatePill(
                label: askController.text.isEmpty
                    ? context.tr('date')
                    : askController.text,
                onTap: onAskTap,
                alignment: Alignment.centerRight,
                isRequired: askController.text.isEmpty,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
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
                  : Text(
                      context.tr('publish'),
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
              child: Text(
                context.tr('cancel'),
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
    this.expanded = false,
    this.onSelect,
    this.onClose,
    this.onMessage,
    this.hideExpandIcon = false,
  });
  final _VacationItem item;
  final VoidCallback onExpand;
  final bool requestable;
  final bool expanded;
  final VoidCallback? onSelect;
  final VoidCallback? onClose;
  final VoidCallback? onMessage;
  final bool hideExpandIcon;

  @override
  Widget build(BuildContext context) {
    final showActions = (item.closed || expanded) && !hideExpandIcon;
    final showExpandIcon = !showActions && !hideExpandIcon;
    final cardHeight = hideExpandIcon
        ? 64.0
        : (showActions ? 85.0 : 78.0);
    return GestureDetector(
      onTap: requestable ? (onSelect ?? onExpand) : null,
      child: Container(
        height: cardHeight,
        decoration: BoxDecoration(
          border: Border.all(
            color: expanded ? const Color(0xFF1E63D4) : const Color(0xFF2F6FD8),
            width: expanded ? 2 : 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
          color: Colors.transparent,
        ),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
        child: Column(
          children: [
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 96, child: _MonthText(item.offerMonth)),
                  SizedBox(
                    width: 42,
                    child: Text(
                      context.tr('forLabel'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFF78A1D),
                        fontSize: AppFonts.s17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 96, child: _MonthText(item.askMonth)),
                ],
              ),
            ),
            const Spacer(),
            if (hideExpandIcon)
              const SizedBox.shrink()
            else if (showExpandIcon)
              GestureDetector(
                onTap: onExpand,
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: const Color(0xFF2F6FD8),
                  size: 26,
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: item.closed ? null : onClose,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4040),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        context.tr('close').toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: AppFonts.s12,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onMessage,
                    child: Container(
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
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthText extends StatelessWidget {
  const _MonthText(this.value);
  final String value;

  @override
  Widget build(BuildContext context) {
    final monthLabel = _localizedMonthLabel(context, value);
    return Text(
      monthLabel,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xFF2F6FD8),
        fontSize: AppFonts.s26,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _VacationFilterSection extends StatelessWidget {
  const _VacationFilterSection({
    required this.filterOfferMonth,
    required this.filterAskMonth,
    required this.onPickOfferMonth,
    required this.onPickAskMonth,
    required this.onSubmit,
    required this.onClear,
  });

  final String filterOfferMonth;
  final String filterAskMonth;
  final VoidCallback onPickOfferMonth;
  final VoidCallback onPickAskMonth;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final isDark = MoreUi.isDark(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _BluePill(label: context.tr('offer')),
            _BluePill(label: context.tr('ask')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _DatePill(
              label: filterOfferMonth.isEmpty
                  ? context.tr('date')
                  : _localizedMonthLabel(context, filterOfferMonth),
              onTap: onPickOfferMonth,
            ),
            _DatePill(
              label: filterAskMonth.isEmpty
                  ? context.tr('date')
                  : _localizedMonthLabel(context, filterAskMonth),
              onTap: onPickAskMonth,
              alignment: Alignment.centerRight,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3B78E7),
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: isDark ? Colors.white : const Color(0xFF3B78E7),
                  width: 1.2,
                ),
              ),
              child: Text(
                context.tr('submit'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFonts.s14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onClear,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B45),
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: isDark ? Colors.white : const Color(0xFFFF3B45),
                  width: 1.2,
                ),
              ),
              child: Text(
                context.tr('clear'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFonts.s14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({
    required this.label,
    required this.onTap,
    this.alignment = Alignment.centerLeft,
    this.isRequired = false,
  });
  final String label;
  final VoidCallback onTap;
  final Alignment alignment;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.calendar_month_outlined, size: 18),
        label: Text.rich(
          TextSpan(
            text: label,
            children: isRequired
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: Color(0xFFFF3B45),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ]
                : null,
          ),
        ),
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
          fontSize: AppFonts.s16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({required this.initialValue});
  final String initialValue;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  static const months = _monthCodes;
  late String selected;

  @override
  void initState() {
    super.initState();
    selected = _normalizeMonthCode(widget.initialValue, fallback: 'SEP');
  }

  @override
  Widget build(BuildContext context) {
    return _VacationPopupOverlay(
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 42, vertical: 24),
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 292),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2F6FD8), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: months.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisExtent: 38,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                ),
                itemBuilder: (context, index) {
                  final month = months[index];
                  final active = month == selected;
                  return GestureDetector(
                    onTap: () => setState(() => selected = month),
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF3B78E7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _localizedMonthLabel(context, month),
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : const Color(0xFF2F6FD8),
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s14,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, selected),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B78E7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    context.tr('select'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF4040),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    context.tr('cancel'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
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

Color _vacationPopupScrimColor(bool isDark) {
  return isDark
      ? Colors.black.withValues(alpha: 0.34)
      : Colors.white.withValues(alpha: 0.62);
}

ImageFilter _vacationPopupBlur() {
  return ImageFilter.blur(sigmaX: 100, sigmaY: 100);

}

class _VacationPopupOverlay extends StatelessWidget {
  const _VacationPopupOverlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _vacationPopupBlur(),
              child: Container(color: _vacationPopupScrimColor(isDark)),
            ),
          ),
          Center(child: child),
        ],
      ),
    );
  }
}

class _VacationItem {
  const _VacationItem({
    required this.id,
    required this.publishedTripId,
    required this.flightNumber,
    required this.offerMonth,
    required this.askMonth,
    this.offerDateText = '',
    this.askDateText = '',
    required this.userId,
    required this.userName,
    this.closed = false,
  });

  final int id;
  final int publishedTripId;
  final String flightNumber;
  final String offerMonth;
  final String askMonth;
  final String offerDateText;
  final String askDateText;
  final int userId;
  final String userName;
  final bool closed;

  factory _VacationItem.fromJson(Map<String, dynamic> json) {
    final trip = _readTrip(json);
    final user = _readUser(json, trip);
    final rowId = _toInt(
      json['id'] ?? json['swap_id'] ?? json['request_id'] ?? json['favorite_id'],
    );
    final publishedTripId = _toInt(
      trip['id'] ??
          trip['trip_id'] ??
          trip['published_trip_id'] ??
          json['published_trip_id'] ??
          json['trip_id'] ??
          rowId,
    );
    return _VacationItem(
      id: rowId == 0 ? publishedTripId : rowId,
      publishedTripId: publishedTripId,
      flightNumber:
          (trip['flight_number'] ?? json['employee_id'] ?? json['id'] ?? '--')
              .toString(),
      offerMonth: _monthLabel(
        json['departure_month'] ??
            trip['date'] ??
            json['offer_month'] ??
            json['published_month'] ??
            json['from_month'],
        fallback: 'MAR',
      ),
      offerDateText: _dateText(
        json['published_at'] ??
            trip['date'] ??
            json['offer_date'] ??
            json['from_date'] ??
            json['published_date'],
      ),
      askMonth: _monthLabel(
        json['arrival_month'] ??
            json['requested_date'] ??
            json['ask_month'] ??
            json['requested_month'] ??
            json['to_month'],
        fallback: 'APR',
      ),
      askDateText: _dateText(
        json['expires_at'] ??
            json['requested_date'] ??
            json['ask_date'] ??
            json['to_date'] ??
            json['requested_trip_date'],
      ),
      userId: _toInt(
        user['id'] ??
            trip['user_id'] ??
            json['user_id'] ??
            json['publisher_id'] ??
            json['owner_id'],
      ),
      userName:
          (user['full_name'] ??
                  user['name'] ??
                  json['user_name'] ??
                  json['publisher_name'] ??
                  json['owner_name'] ??
                  '')
              .toString(),
      closed: _toBool(
        json['closed'] ?? json['is_closed'] ?? json['status'] == 'closed',
      ),
    );
  }

  static Map<String, dynamic> _readTrip(Map<String, dynamic> json) {
    var current = Map<String, dynamic>.from(json);
    for (var depth = 0; depth < 6; depth++) {
      for (final key in [
        'published_trip',
        'trip',
        'flight',
        'requester_trip',
        'publishedTrip',
        'trip_data',
      ]) {
        final mapValue = _asMap(current[key]);
        if (mapValue != null && mapValue.isNotEmpty) {
          current = mapValue;
          break;
        }
      }
      if (_looksLikeTrip(current)) return current;
    }
    return current;
  }

  static Map<String, dynamic> _readUser(
    Map<String, dynamic> json,
    Map<String, dynamic> trip,
  ) {
    for (final key in const [
      'user',
      'owner',
      'publisher',
      'creator',
      'created_by',
      'trip_user',
    ]) {
      final direct = _asMap(json[key]);
      if (direct != null && direct.isNotEmpty) return direct;
    }

    for (final source in [
      json,
      trip,
      _asMap(json['published_trip']),
      _asMap(json['trip']),
      _asMap(json['requester_trip']),
      _asMap(json['flight']),
      _asMap(json['trip_data']),
    ]) {
      final map = source is Map<String, dynamic> ? source : null;
      if (map == null || map.isEmpty) continue;

      for (final key in const [
        'user',
        'owner',
        'publisher',
        'creator',
        'created_by',
        'trip_user',
      ]) {
        final nested = _asMap(map[key]);
        if (nested != null && nested.isNotEmpty) return nested;
      }
    }

    return const <String, dynamic>{};
  }

  static bool _looksLikeTrip(Map<String, dynamic> value) {
    const tripKeys = <String>{
      'id',
      'trip_id',
      'published_trip_id',
      'flight_number',
      'date',
      'offer_month',
      'ask_month',
      'from_month',
      'to_month',
      'requested_month',
    };
    for (final key in tripKeys) {
      if (value.containsKey(key)) return true;
    }
    return false;
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String) {
      final raw = value.trim();
      if (raw.startsWith('{')) {
        try {
          final parsed = ResponseParser.asMap(raw);
          if (parsed.isNotEmpty) return parsed;
        } catch (_) {}
      }
    }
    return null;
  }

  static int _toInt(dynamic value) =>
      int.tryParse(value?.toString() ?? '') ?? 0;
  static String _monthLabel(dynamic value, {required String fallback}) {
    final raw = value?.toString();
    if (raw == null || raw.trim().isEmpty) return fallback;
    return _normalizeMonthCode(raw, fallback: fallback);
  }

  static String _dateText(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return '';

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;

    final month = DateFormat('MMM', 'en').format(parsed).toUpperCase();
    return '${parsed.day}.$month';
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    final norm = value?.toString().toLowerCase();
    return norm == 'true' || norm == '1';
  }
}
