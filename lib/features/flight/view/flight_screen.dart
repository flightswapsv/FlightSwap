import 'dart:io';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../../chat/data/models/conversation_model.dart';
import '../../chat/data/repositories/chat_repository.dart';
import '../cubit/flight_cubit.dart';
import '../cubit/flight_state.dart';
import '../data/models/publish_trip_request.dart';
import '../data/models/flight_model.dart';
import '../data/models/trip_details_model.dart';
import '../data/repositories/flight_repository.dart';

class FlightScreen extends StatelessWidget {
  const FlightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          FlightCubit(FlightRepository(context.read<AuthRepository>()))
            ..initialize(),
      child: const _FlightView(),
    );
  }
}

class _FlightView extends StatefulWidget {
  const _FlightView();

  @override
  State<_FlightView> createState() => _FlightViewState();
}

class _FlightViewState extends State<_FlightView> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flightNumberController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.offset;
    if (current >= max - 200) {
      context.read<FlightCubit>().loadMore();
    }
  }
  String _legs = '';
  String _flyType = '';
  String _reportTime = '';
  String _imageLabel = '';
  String? _imagePath;
  String _offerAirport = '';
  String _askAirport = '';
  String _offerDate = '';
  String _askDate = '';
  final List<String> _offerLo = [];
  final List<String> _askLo = [];

  bool _showFilter = false;
  List<String> _filterFlyTypes = [];
  List<String> _filterLegs = [];
  String _filterOfferAirport = '';
  String _filterAskAirport = '';
  String _filterFromDate = '';
  String _filterToDate = '';

  bool get _isFilterApplied =>
      _filterFlyTypes.isNotEmpty ||
      _filterLegs.isNotEmpty ||
      _filterOfferAirport.isNotEmpty ||
      _filterAskAirport.isNotEmpty ||
      _filterFromDate.isNotEmpty ||
      _filterToDate.isNotEmpty;

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _flightNumberController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    showAppErrorSnackBar(context, message);
  }

  void _resetComposer() {
    if (!mounted) return;
    setState(() {
      _flightNumberController.clear();
      _detailsController.clear();
      _legs = '';
      _flyType = '';
      _reportTime = '';
      _imageLabel = '';
      _imagePath = null;
      _offerAirport = '';
      _askAirport = '';
      _offerDate = '';
      _askDate = '';
      _offerLo.clear();
      _askLo.clear();
    });
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 72,
        maxWidth: 1280,
        maxHeight: 1280,
      );
      if (!mounted || image == null) return;

      final normalizedPath = image.path.replaceAll('\\', '/');
      final parts = normalizedPath.split('/');
      final fileName = parts.isEmpty ? context.tr('selectedImage') : parts.last;

      setState(() {
        _imagePath = image.path;
        _imageLabel = fileName;
      });

      final action = await _showImagePreviewDialog(image.path);
      if (!mounted) return;
      if (action == _ImagePreviewAction.delete) {
        _clearPickedImage();
      }
    } catch (e) {
      if (!mounted) return;
      _showError(context.tr('couldNotPickImage'));
    }
  }

  Future<void> _onImageFieldTap() async {
    final currentPath = _imagePath;
    if (currentPath == null || currentPath.trim().isEmpty) {
      await _pickImage();
      return;
    }

    final action = await _showImagePreviewDialog(currentPath);
    if (!mounted) return;
    if (action == _ImagePreviewAction.delete) {
      _clearPickedImage();
    }
  }

  void _clearPickedImage() {
    setState(() {
      _imagePath = null;
      _imageLabel = '';
    });
  }

  Future<_ImagePreviewAction?> _showImagePreviewDialog(String imagePath) {
    final file = File(imagePath);
    final exists = file.existsSync();

    return showDialog<_ImagePreviewAction>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      builder: (context) {
        return _FlightPopupOverlay(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 44,
              vertical: 72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    color: const Color(0xFF151A22),
                    constraints: const BoxConstraints(maxHeight: 365),
                    width: double.infinity,
                    child: exists
                        ? Image.file(file, fit: BoxFit.contain)
                        : SizedBox(
                            height: 220,
                            child: Center(
                              child: Text(
                                context.tr('couldNotPickImage'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 38,
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.pop(context, _ImagePreviewAction.close),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: AppFonts.s22 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pop(context, _ImagePreviewAction.delete),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF4343),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _resolveLocalizedMessage(BuildContext context, String message) {
    final translated = context.tr(message);
    return translated == message ? message : translated;
  }

  void _submitFlight() {
    final flightNumber = _flightNumberController.text.trim();
    final departure = _offerAirport.trim();
    final arrival = _askAirport.trim();
    final date = _offerDate.trim();
    final reportTime = _reportTime.trim();
    final user = context.read<AuthRepository>().currentUser;
    final position = (user?.positionName ?? 'Captain').trim();

    String missing(String fieldKey) => context.tr(
          'pleaseEnterField',
          {'field': context.tr(fieldKey)},
        );

    if (reportTime.isEmpty) {
      _showError(missing('reportTime'));
      return;
    }
    if (departure.isEmpty) {
      _showError(missing('offerAirport'));
      return;
    }
    if (arrival.isEmpty) {
      _showError(missing('askAirport'));
      return;
    }
    if (date.isEmpty) {
      _showError(missing('date'));
      return;
    }
    if (position.isEmpty) {
      _showError(missing('position'));
      return;
    }

    final request = PublishTripRequest(
      flightNumber: flightNumber,
      departure: departure,
      arrival: arrival,
      date: date,
      position: position,
      details: _detailsController.text.trim().isEmpty
          ? null
          : _detailsController.text.trim(),
      departureDate: _offerDate.trim().isEmpty ? null : _offerDate.trim(),
      arrivalDate: _askDate.trim().isEmpty ? null : _askDate.trim(),
      imagePath: _imagePath,
      reportTime: _reportTime.trim().isEmpty ? null : _reportTime.trim(),
      legs: _legs.trim().isEmpty ? null : _legs.trim(),
      flyType: _flyType.trim().isEmpty ? null : _flyType.trim(),
      offerLo: _offerLo,
      askLo: _askLo,
    );

    context.read<FlightCubit>().publishFlight(request);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : AppColors.primary;
    final hint = isDark ? AppColors.hintDark : AppColors.hintLight;

    return BlocListener<FlightCubit, FlightState>(
      listenWhen: (previous, current) =>
          previous.error != current.error ||
          previous.successMessage != current.successMessage,
      listener: (context, state) {
        if (state.error != null) {
          showAppErrorSnackBar(context, state.error!);
          context.read<FlightCubit>().clearMessages();
        } else if (state.successMessage != null) {
          _resetComposer();
          showAppSuccessSnackBar(
            context,
            _resolveLocalizedMessage(context, state.successMessage!),
          );
          context.read<FlightCubit>().clearMessages();
        }
      },
      child: Scaffold(
        bottomNavigationBar: const AppBottomNavBar(
          currentItem: AppNavItem.flight,
        ),
        body: SafeArea(
          child: BlocBuilder<FlightCubit, FlightState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () => context.read<FlightCubit>().initialize(),
                child: AdaptiveBody(
                  maxWidth: 860,
                  child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    Center(
                      child: Text(
                        context.tr('flight'),
                        style: TextStyle(
                          fontSize: AppFonts.s18,
                          fontWeight: FontWeight.w500,
                          color: primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FlightTabs(
                      currentTab: state.currentTab,
                      onChanged: (tab) {
                        _searchController.clear();
                        FocusScope.of(context).unfocus();
                        context.read<FlightCubit>().selectTab(tab);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (state.currentTab == FlightTab.mine) ...[
                          GestureDetector(
                            onTap: () {
                              context.read<FlightCubit>().toggleComposer();
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: _SearchBar(
                            controller: _searchController,
                            hintText: context.tr('flightNumber'),
                            onChanged: (value) =>
                                context.read<FlightCubit>().updateQuery(value),
                            onFilterTap: () {
                              setState(() => _showFilter = !_showFilter);
                            },
                            isFilterApplied: _isFilterApplied,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (_showFilter) ...[
                      _BrowseFilterSection(
                        isDark: isDark,
                        airports: state.airports,
                        filterFlyTypes: _filterFlyTypes,
                        filterLegs: _filterLegs,
                        filterOfferAirport: _filterOfferAirport,
                        filterAskAirport: _filterAskAirport,
                        filterFromDate: _filterFromDate,
                        filterToDate: _filterToDate,
                        onFlyTypesChanged: (val) => setState(() => _filterFlyTypes = val),
                        onLegsChanged: (val) => setState(() => _filterLegs = val),
                        onOfferAirportChanged: (val) => setState(() => _filterOfferAirport = val),
                        onAskAirportChanged: (val) => setState(() => _filterAskAirport = val),
                        onFromDateChanged: (val) => setState(() => _filterFromDate = val),
                        onToDateChanged: (val) => setState(() => _filterToDate = val),
                        onSubmit: () {
                          setState(() => _showFilter = false);
                          context.read<FlightCubit>().updateFilters(
                            filterFlyTypes: _filterFlyTypes,
                            filterLegs: _filterLegs,
                            filterOfferAirport: _filterOfferAirport,
                            filterAskAirport: _filterAskAirport,
                            filterFromDate: _filterFromDate,
                            filterToDate: _filterToDate,
                          );
                        },
                        onClear: () {
                          setState(() {
                            _filterFlyTypes.clear();
                            _filterLegs.clear();
                            _filterOfferAirport = '';
                            _filterAskAirport = '';
                            _filterFromDate = '';
                            _filterToDate = '';
                          });
                          context.read<FlightCubit>().clearFilters();
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (state.showComposer) ...[
                      _ComposerSection(
                        isDark: isDark,
                        flightNumberController: _flightNumberController,
                        detailsController: _detailsController,
                        legs: _legs,
                        flyType: _flyType,
                        reportTime: _reportTime,
                        imageLabel: _imageLabel,
                        offerAirport: _offerAirport,
                        askAirport: _askAirport,
                        offerDate: _offerDate,
                        askDate: _askDate,
                        offerLo: _offerLo,
                        askLo: _askLo,
                        onPickFlightNumber: () async {
                          final value = await _showFlightNumberDialog(
                            context,
                            initial: _flightNumberController.text,
                          );
                          if (value != null) {
                            setState(
                              () => _flightNumberController.text = value,
                            );
                          }
                        },
                        onPickLegs: () async {
                          final value = await _showLegsDialog(
                            context,
                            initial: _legs,
                          );
                          if (value != null) {
                            setState(() => _legs = value);
                          }
                        },
                        onPickFlyType: () async {
                          final value = await _showFlyTypeDialog(
                            context,
                            initial: _flyType,
                          );
                          if (value != null) {
                            setState(() => _flyType = value);
                          }
                        },
                        onPickReportTime: () async {
                          final value = await _showTimeDialog(
                            context,
                            initial: _reportTime,
                          );
                          if (value != null) {
                            setState(() => _reportTime = value);
                          }
                        },
                        onPickImage: _onImageFieldTap,
                        onPickDetails: () async {
                          final value = await _showDetailsDialog(
                            context,
                            initial: _detailsController.text,
                          );
                          if (value != null) {
                            setState(() => _detailsController.text = value);
                          }
                        },
                        onPickOfferAirport: () async {
                          final baseAirports = state.airports.isEmpty
                              ? const ['JED', 'RUH', 'CDG']
                              : state.airports;
                          final offerOptions = _buildOfferAirportOptions(baseAirports);
                          final value = await _showAirportDialog(
                            context,
                            title: context.tr('offerAirport'),
                            options: offerOptions,
                            initial: _offerAirport,
                            alignment: const Alignment(-0.56, 0.06),
                          );
                          if (value != null) {
                            setState(() => _offerAirport = value);
                          }
                        },
                        onPickAskAirport: () async {
                          final baseAirports = state.airports.isEmpty
                              ? const ['JED', 'RUH', 'CDG']
                              : state.airports;
                          final askOptions = _buildAskAirportOptions(baseAirports);
                          final value = await _showAirportDialog(
                            context,
                            title: context.tr('askAirport'),
                            options: askOptions,
                            initial: _askAirport,
                            alignment: const Alignment(0.56, 0.06),
                          );
                          if (value != null) {
                            setState(() => _askAirport = value);
                          }
                        },
                        onPickOfferDate: () async {
                          final value = await _showDateDialog(
                            context,
                            initial: _offerDate,
                          );
                          if (value != null) {
                            setState(() => _offerDate = value);
                          }
                        },
                        onPickAskDate: () async {
                          final value = await _showDateDialog(
                            context,
                            initial: _askDate,
                          );
                          if (value != null) {
                            setState(() => _askDate = value);
                          }
                        },
                        onPickOfferLo: () async {
                          final value = await _showLoDialog(
                            context,
                            initialItems: _offerLo,
                          );
                          if (value != null) {
                            setState(() {
                              _offerLo
                                ..clear()
                                ..addAll(value);
                            });
                          }
                        },
                        onPickAskLo: () async {
                          final value = await _showLoDialog(
                            context,
                            initialItems: _askLo,
                          );
                          if (value != null) {
                            setState(() {
                              _askLo
                                ..clear()
                                ..addAll(value);
                            });
                          }
                        },
                        onCancel: () =>
                            context.read<FlightCubit>().toggleComposer(),
                        onSubmit: state.publishing ? null : _submitFlight,
                      ),
                    ] else if (state.loading) ...[
                      const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ] else ...[
                      ...state.visibleFlights.map(
                        (flight) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _FlightCard(
                            flight: flight,
                            isDark: isDark,
                            onTap: () => _openTripDialog(
                              flight,
                              showMessageButton:
                                  state.currentTab == FlightTab.browse,
                            ),
                          ),
                        ),
                      ),
                      if (state.visibleFlights.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: Center(
                            child: Text(
                              context.tr('noFlightsFound'),
                              style: TextStyle(color: hint, fontSize: AppFonts.s16),
                            ),
                          ),
                        ),
                      if (state.loadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
                  ],
                ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openTripDialog(
    FlightModel flight, {
    bool showMessageButton = true,
  }) async {
    await showTripDetailsDialogFromFlight(
      context,
      flight,
      showMessageButton: showMessageButton,
    );
  }
}

class _FlightTabs extends StatelessWidget {
  const _FlightTabs({required this.currentTab, required this.onChanged});

  final FlightTab currentTab;
  final ValueChanged<FlightTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF555555)
        : const Color(0xFFD9DCE3);
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          _TabButton(
            label: context.tr('myTrips'),
            selected: currentTab == FlightTab.mine,
            onTap: () => onChanged(FlightTab.mine),
          ),
          _TabButton(
            label: context.tr('browse'),
            selected: currentTab == FlightTab.browse,
            onTap: () => onChanged(FlightTab.browse),
          ),
          _TabButton(
            label: context.tr('crew'),
            selected: currentTab == FlightTab.crew,
            onTap: () => onChanged(FlightTab.crew),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : isDark ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: AppFonts.s15,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onFilterTap,
    this.isFilterApplied = false,
  });
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;
  final bool isFilterApplied;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF20232C) : const Color(0xFFE4E7EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.primary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: isDark ? AppColors.hintDark : AppColors.hintLight,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (onFilterTap != null) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: onFilterTap!,
                    icon: const Icon(Icons.tune, color: Colors.white, size: 16),
                    padding: EdgeInsets.zero,
                  ),
                ),
                if (isFilterApplied)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8A1F),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? const Color(0xFF20232C) : const Color(0xFFE4E7EE),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class _ComposerSection extends StatelessWidget {
  const _ComposerSection({
    required this.isDark,
    required this.flightNumberController,
    required this.detailsController,
    required this.legs,
    required this.flyType,
    required this.reportTime,
    required this.imageLabel,
    required this.offerAirport,
    required this.askAirport,
    required this.offerDate,
    required this.askDate,
    required this.offerLo,
    required this.askLo,
    required this.onPickFlightNumber,
    required this.onPickLegs,
    required this.onPickFlyType,
    required this.onPickReportTime,
    required this.onPickImage,
    required this.onPickDetails,
    required this.onPickOfferAirport,
    required this.onPickAskAirport,
    required this.onPickOfferDate,
    required this.onPickAskDate,
    required this.onPickOfferLo,
    required this.onPickAskLo,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool isDark;
  final TextEditingController flightNumberController;
  final TextEditingController detailsController;
  final String legs;
  final String flyType;
  final String reportTime;
  final String imageLabel;
  final String offerAirport;
  final String askAirport;
  final String offerDate;
  final String askDate;
  final List<String> offerLo;
  final List<String> askLo;
  final VoidCallback onPickFlightNumber;
  final VoidCallback onPickLegs;
  final VoidCallback onPickFlyType;
  final VoidCallback onPickReportTime;
  final VoidCallback onPickImage;
  final VoidCallback onPickDetails;
  final VoidCallback onPickOfferAirport;
  final VoidCallback onPickAskAirport;
  final VoidCallback onPickOfferDate;
  final VoidCallback onPickAskDate;
  final VoidCallback onPickOfferLo;
  final VoidCallback onPickAskLo;
  final VoidCallback onCancel;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final divider = isDark ? Colors.white24 : Colors.black26;
    return Column(
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _FieldChip(
              width: 156,
              label: flightNumberController.text.isEmpty
                  ? context.tr('flightNumber')
                  : flightNumberController.text,
              onTap: onPickFlightNumber,
              trailingPlus: flightNumberController.text.isEmpty,
            ),
            _FieldChip(
              width: 66,
              label: legs.isEmpty ? context.tr('legs') : legs,
              onTap: onPickLegs,
            ),
            _FieldChip(
              width: 92,
              label: flyType.isEmpty ? context.tr('flyType') : flyType,
              onTap: onPickFlyType,
              withChevron: true,
            ),
            _FieldChip(
              width: 138,
              label: reportTime.isEmpty
                  ? context.tr('reportTime')
                  : context.tr('reportTimeValue', {'time': reportTime}),
              onTap: onPickReportTime,
              withChevron: true,
              isRequired: reportTime.isEmpty,
            ),
            _FieldChip(
              width: 104,
              label: imageLabel.isEmpty ? context.tr('image') : imageLabel,
              onTap: onPickImage,
              trailingPlus: imageLabel.isEmpty,
            ),
            _FieldChip(
              width: 92,
              label: context.tr('details'),
              onTap: onPickDetails,
              trailingPlus: detailsController.text.isEmpty,
            ),
          ],
        ),
        const SizedBox(height: 22),
        Divider(color: divider),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ActionPill(context.tr('offer')),
            _ActionPill(context.tr('ask')),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 108,
              label: offerAirport.isEmpty
                  ? context.tr('airport')
                  : offerAirport,
              onTap: onPickOfferAirport,
              withChevron: true,
              isRequired: offerAirport.isEmpty,
            ),
            Text(
              context.tr('forLabel'),
              style: TextStyle(
                color: Color(0xFFFF8A1F),
                fontWeight: FontWeight.w700,
                fontSize: AppFonts.s28 / 2,
              ),
            ),
            _FieldChip(
              width: 108,
              label: askAirport.isEmpty ? context.tr('airport') : askAirport,
              onTap: onPickAskAirport,
              withChevron: true,
              isRequired: askAirport.isEmpty,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 100,
              label: offerDate.isEmpty ? context.tr('date') : offerDate,
              onTap: onPickOfferDate,
              leading: Icons.calendar_month_outlined,
              isRequired: offerDate.isEmpty,
            ),
            _FieldChip(
              width: 100,
              label: askDate.isEmpty ? context.tr('date') : askDate,
              onTap: onPickAskDate,
              leading: Icons.calendar_month_outlined,
              isRequired: askDate.isEmpty,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 76,
              label: offerLo.isEmpty
                  ? context.tr('lo')
                  : '${context.tr('lo')} ${offerLo.length}',
              onTap: onPickOfferLo,
              trailingPlus: offerLo.isEmpty,
              withChevron: offerLo.isNotEmpty,
            ),
            _FieldChip(
              width: 76,
              label: askLo.isEmpty
                  ? context.tr('lo')
                  : '${context.tr('lo')} ${askLo.length}',
              onTap: onPickAskLo,
              trailingPlus: askLo.isEmpty,
              withChevron: askLo.isNotEmpty,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
              ),
              child: Text(
                context.tr('publish'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppFonts.s14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onCancel,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B45),
                shape: const StadiumBorder(),
              ),
              child: Text(
                context.tr('cancel'),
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

class _FieldChip extends StatelessWidget {
  const _FieldChip({
    this.width = 96,
    required this.label,
    this.onTap,
    this.withChevron = false,
    this.trailingPlus = false,
    this.leading,
    this.isRequired = false,
  });
  final double width;
  final String label;
  final VoidCallback? onTap;
  final bool withChevron;
  final bool trailingPlus;
  final IconData? leading;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? (label == 'OFF' ? const Color(0xFFFF8A1F) : Colors.white)
        : AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDark ? Colors.white : AppColors.primary),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              Icon(
                leading,
                size: 18,
                color: isDark ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text.rich(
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
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: labelColor,
                  fontSize: AppFonts.s13,
                ),
              ),
            ),
            if (trailingPlus)
              Icon(
                Icons.add,
                size: 18,
                color: isDark ? Colors.white : AppColors.primary,
              ),
            if (withChevron)
              Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: isDark ? Colors.white : AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: AppFonts.s15,
        ),
      ),
    );
  }
}

class _FlightCard extends StatelessWidget {
  const _FlightCard({required this.flight, required this.isDark, this.onTap});
  final FlightModel flight;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    final flightNumberColor = const Color(0xFF8A8F9E);
    final mutedColor = isDark ? Colors.white60 : const Color(0xFF8A8F9E);
    final localeCode = Localizations.localeOf(context).languageCode;

    final depDate = _formatFlightDate(
      flight.departureDate ?? flight.date,
      localeCode,
    );
    final arrDate = _formatFlightDate(
      flight.arrivalDate ?? flight.date,
      localeCode,
    );

    final child = Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF040404) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      flight.flightNumber.isEmpty
                          ? '--'
                          : flight.flightNumber,
                      style: TextStyle(
                        color: flightNumberColor,
                        fontWeight: FontWeight.w800,
                        fontSize: AppFonts.s16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (flight.displayReportTime.isNotEmpty) ...[
                      Text(
                        context.tr('reportTimeLabel'),
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: AppFonts.s12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        flight.displayReportTime,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: AppFonts.s12,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (flight.displayLegs.isNotEmpty) ...[
                      _Badge(label: flight.displayLegs),
                      const SizedBox(width: 6),
                    ],
                    if (flight.displayFlyType.isNotEmpty)
                      _Badge(label: flight.displayFlyType),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _AirportBlock(
                      code: flight.departureCode,
                      date: depDate,
                      isDark: isDark,
                    ),
                    Text(
                      context.tr('forLabel'),
                      style: const TextStyle(
                        color: Color(0xFFFF8A1F),
                        fontWeight: FontWeight.w800,
                        fontSize: AppFonts.s18,
                      ),
                    ),
                    _AirportBlock(
                      code: flight.arrivalCode,
                      date: arrDate,
                      isDark: isDark,
                    ),
                  ],
                ),

                if (flight.offerLoList.isNotEmpty ||
                    flight.askLoList.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: _LoSummary(
                            values: flight.offerLoList.isNotEmpty
                                ? flight.offerLoList
                                : [context.tr('none')],
                            valueColor: const Color(0xFFFACC15),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _LoSummary(
                            values: flight.arrivalCode == 'OFF'
                                ? [context.tr('none')]
                                : flight.askLoList.isNotEmpty
                                    ? flight.askLoList
                                    : [context.tr('none')],
                            valueColor: flight.arrivalCode == 'OFF'
                                ? const Color(0xFFFF8A1F)
                                : Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}

Future<void> showTripDetailsDialog(
  BuildContext context,
  int tripId, {
  bool showMessageButton = true,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _BrowseTripDetailsDialog(
      screenContext: context,
      tripId: tripId,
      showMessageButton: showMessageButton,
    ),
  );
}

/// Shows trip details using an already-loaded [FlightModel] without making
/// any API call. Use this when the list endpoint already returns the full
/// trip details (e.g. crew/history list responses with nested `trip_details`).
Future<void> showTripDetailsDialogFromFlight(
  BuildContext context,
  FlightModel flight, {
  bool showMessageButton = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _FlightTripDetailsDialog(
      flight: flight,
      showMessageButton: showMessageButton,
    ),
  );
}

class _FlightTripDetailsDialog extends StatelessWidget {
  const _FlightTripDetailsDialog({
    required this.flight,
    this.showMessageButton = false,
  });

  final FlightModel flight;
  final bool showMessageButton;

  String _v(String? value, {String fallback = '--'}) {
    final t = value?.trim() ?? '';
    return t.isEmpty ? fallback : t;
  }

  @override
  Widget build(BuildContext context) {
    final none = context.tr('none');
    final maxDialogHeight = (MediaQuery.sizeOf(context).height * 0.72)
        .clamp(320.0, 560.0)
        .toDouble();

    return _FlightPopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 72),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: 340,
                maxHeight: maxDialogHeight,
              ),
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 1.2),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Text(
                        context.tr('tripDetails'),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppFonts.s17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _TripInfoRow(
                      label: context.tr('name'),
                      value: _v(flight.userName),
                    ),
                    _TripInfoRow(
                      label: context.tr('employeeId'),
                      value: _v(flight.userEmployeeId),
                    ),

                    _TripInfoRow(
                      label: context.tr('flightNumber'),
                      value: _v(flight.flightNumber),
                    ),
                    _TripInfoRow(
                      label: context.tr('airport'),
                      value:
                          '${_v(flight.departureCode)}  ${context.tr('forLabel')}  ${_v(flight.arrivalCode)}',
                    ),
                    _TripInfoRow(
                      label: context.tr('departureDate'),
                      value: _v(flight.departureDate ?? flight.date),
                    ),
                    _TripInfoRow(
                      label: context.tr('arrivalDate'),
                      value: _v(flight.arrivalDate ?? flight.date),
                    ),

                    _TripInfoRow(
                      label: context.tr('reportTime'),
                      value: _v(flight.displayReportTime),
                    ),
                    _TripInfoRow(
                      label: context.tr('legs'),
                      value: flight.legs != null ? '${flight.legs}' : '--',
                    ),
                    _TripInfoRow(
                      label: context.tr('flyType'),
                      value: _v(flight.displayFlyType),
                    ),
                    _TripLoRow(
                      label: context.tr('offerLo'),
                      items: flight.offerLoItems,
                      fallback: none,
                    ),
                    _TripLoRow(
                      label: context.tr('askLo'),
                      items: flight.askLoItems,
                      fallback: none,
                    ),

                    _TripInfoRow(
                      label: context.tr('airline'),
                      value: _v(flight.airline),
                    ),
                    _TripInfoRow(
                      label: context.tr('planeType'),
                      value: _v(flight.planeType),
                    ),

                    _TripInfoRow(
                      label: context.tr('details'),
                      value: _v(flight.details),
                    ),
                    if ((flight.imagePath ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr('image'),
                        style: const TextStyle(
                          color: Color(0xFF2F6FD8),
                          fontSize: AppFonts.s13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          AppConstants.resolveAssetUrl(flight.imagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 120,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0x14000000),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.broken_image, size: 32),
                          ),
                        ),
                      ),
                    ],

                    if (showMessageButton && (flight.userId ?? 0) > 0) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            final target = ConversationModel(
                              id: 0,
                              peerId: flight.userId!,
                              name: flight.userName ?? '',
                              lastMessage: '',
                              unreadCount: 0,
                            );
                            context.push(RouteNames.chat, extra: target);
                          },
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
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(
              top: -16,
              left: -16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrowseTripDetailsDialog extends StatefulWidget {
  const _BrowseTripDetailsDialog({
    required this.screenContext,
    required this.tripId,
    this.showMessageButton = true,
  });

  final BuildContext screenContext;
  final int tripId;
  final bool showMessageButton;

  @override
  State<_BrowseTripDetailsDialog> createState() =>
      _BrowseTripDetailsDialogState();
}

class _BrowseTripDetailsDialogState extends State<_BrowseTripDetailsDialog> {
  final TextEditingController _messageController = TextEditingController();
  TripDetailsModel? _details;
  String? _error;
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final screenContext = widget.screenContext;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = FlightRepository(screenContext.read<AuthRepository>());
      final details = await repo.getTripDetails(widget.tripId);
      if (!mounted) return;
      setState(() {
        _details = details;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || !screenContext.mounted) return;
      setState(() {
        _error = errorMessageFrom(
          e,
          fallback: screenContext.tr('couldNotLoadTripDetails'),
        );
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final screenContext = widget.screenContext;
    final details = _details;
    if (details == null || _submitting) return;

    final recipientId = details.userId;
    if (recipientId <= 0) {
      showAppErrorSnackBar(screenContext, context.tr('unknownUser'));
      return;
    }

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      showAppErrorSnackBar(screenContext, context.tr('pleaseEnterMessage'));
      return;
    }

    setState(() => _submitting = true);
    try {
      final chatRepository = ChatRepository(
        screenContext.read<AuthRepository>(),
      );
      await chatRepository.sendMessage(
        recipientId: recipientId,
        message: message,
      );
      final convPage = await chatRepository.getConversations();
      final conversation = _findConversationForUser(
        convPage.items,
        recipientId,
        details.userName,
      );
      if (!mounted || !screenContext.mounted) return;
      Navigator.pop(context);
      if (conversation != null && conversation.id > 0) {
        screenContext.push(RouteNames.chat, extra: conversation);
      } else {
        screenContext.go(RouteNames.chatConversation);
      }
    } catch (e) {
      if (!mounted || !screenContext.mounted) return;
      setState(() => _submitting = false);
      showAppErrorSnackBar(
        screenContext,
        errorMessageFrom(e, fallback: screenContext.tr('couldNotSendMessage')),
      );
    }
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputFill = isDark
        ? const Color(0x1AFFFFFF)
        : const Color.fromARGB(210, 225, 232, 243);
    final maxDialogHeight = (MediaQuery.sizeOf(context).height * 0.72)
        .clamp(320.0, 560.0)
        .toDouble();

    return _FlightPopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 72),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: 340,
                maxHeight: maxDialogHeight,
              ),
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 1.2),
              ),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.primary,
                                fontSize: AppFonts.s14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 34,
                              child: ElevatedButton(
                                onPressed: _load,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  context.tr('retry'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _BrowseTripDetailsContent(
                        details: _details!,
                        submitting: _submitting,
                        inputFill: inputFill,
                        messageController: _messageController,
                        onSubmit: _submit,
                        showMessageButton: widget.showMessageButton,
                      ),
            ),
            Positioned(
              top: -16,
              left: -16,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrowseTripDetailsContent extends StatelessWidget {
  const _BrowseTripDetailsContent({
    required this.details,
    required this.submitting,
    required this.inputFill,
    required this.messageController,
    required this.onSubmit,
    this.showMessageButton = true,
  });

  final TripDetailsModel details;
  final bool submitting;
  final Color inputFill;
  final TextEditingController messageController;
  final VoidCallback onSubmit;
  final bool showMessageButton;

  String _displayValue(String value, {String fallback = '--'}) {
    final normalized = value.trim();
    return normalized.isEmpty ? fallback : normalized;
  }

  @override
  Widget build(BuildContext context) {
    final none = context.tr('none');
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Text(
              context.tr('tripDetails'),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppFonts.s17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),

          _TripInfoRow(
            label: context.tr('name'),
            value: _displayValue(details.userName),
          ),
          _TripInfoRow(
            label: context.tr('employeeId'),
            value: _displayValue(details.userEmployeeId),
          ),


          _TripInfoRow(
            label: context.tr('flightNumber'),
            value: _displayValue(details.flightNumber),
          ),
          _TripInfoRow(
            label: context.tr('airport'),
            value:
                '${_displayValue(details.departure)}  ${context.tr('forLabel')}  ${_displayValue(details.arrival)}',
          ),
          _TripInfoRow(
            label: context.tr('departureDate'),
            value: _displayValue(details.departureDate),
          ),
          _TripInfoRow(
            label: context.tr('arrivalDate'),
            value: _displayValue(details.arrivalDate),
          ),


          _TripInfoRow(
            label: context.tr('reportTime'),
            value: _displayValue(details.reportTime),
          ),
          _TripInfoRow(
            label: context.tr('legs'),
            value: details.legs != null ? '${details.legs}' : '--',
          ),
          _TripInfoRow(
            label: context.tr('flyType'),
            value: _displayValue(details.flyType),
          ),
          _TripLoRow(
            label: context.tr('offerLo'),
            items: details.offerLo,
            fallback: none,
          ),
          _TripLoRow(
            label: context.tr('askLo'),
            items: details.askLo,
            fallback: none,
          ),


          _TripInfoRow(
            label: context.tr('airline'),
            value: _displayValue(details.airline),
          ),
          _TripInfoRow(
            label: context.tr('planeType'),
            value: _displayValue(details.planeType),
          ),


          _TripInfoRow(
            label: context.tr('details'),
            value: _displayValue(details.details),
          ),
          if (details.imageUrl.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              context.tr('image'),
              style: const TextStyle(
                color: Color(0xFF2F6FD8),
                fontSize: AppFonts.s13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                AppConstants.resolveAssetUrl(details.imageUrl),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x14000000),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.broken_image, size: 32),
                ),
              ),
            ),
          ],

          if (showMessageButton) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  final target = ConversationModel(
                    id: 0,
                    peerId: details.userId,
                    name: details.userName,
                    lastMessage: '',
                    unreadCount: 0,
                  );
                  context.push(RouteNames.chat, extra: target);
                },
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
            ),
          ],
        ],
      ),
    );
  }
}

class _TripLoRow extends StatelessWidget {
  const _TripLoRow({required this.label, required this.items, required this.fallback});

  final String label;
  final List<Map<String, dynamic>> items;
  final String fallback;

  static const _domColor = Color(0xFFFACC15);
  static const _interColor = Colors.redAccent;
  static const _noneColor = Color(0xFFFF8A1F);

  Color _colorFor(String type) {
    final t = type.toLowerCase().trim();
    if (t.contains('inter') || t.contains('دولي')) return _interColor;
    if (t.contains('dom') || t.contains('محلي')) return _domColor;
    return _noneColor;
  }

  @override
  Widget build(BuildContext context) {
    final entries = items
        .map((e) => (
              time: (e['time'] ?? '').toString().trim(),
              type: (e['type'] ?? '').toString().trim(),
            ))
        .where((e) => e.time.isNotEmpty || e.type.isNotEmpty)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppFonts.s13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? Text(
                    fallback,
                    style: const TextStyle(
                      color: _noneColor,
                      fontSize: AppFonts.s13,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: entries.map((e) {
                      final c = _colorFor(e.type);
                      final text = e.time.isEmpty ? e.type : e.time;
                      return Text(
                        text,
                        style: TextStyle(
                          color: c,
                          fontSize: AppFonts.s13,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TripInfoRow extends StatelessWidget {
  const _TripInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppFonts.s13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF4C5B73),
                fontSize: AppFonts.s13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoSummary extends StatelessWidget {
  const _LoSummary({required this.values, required this.valueColor});

  final List<String> values;
  final Color valueColor;

  static const _domColor = Color(0xFFFACC15);
  static const _interColor = Colors.redAccent;
  static const _noneColor = Color(0xFFFF8A1F);

  Color _colorForChunk(String chunk) {
    final lower = chunk.toLowerCase();
    if (lower == 'none' || chunk == 'لا يوجد') return _noneColor;
    if (lower.contains('inter') || lower.contains('دولي')) return _interColor;
    if (lower.contains('dom') || lower.contains('محلي')) return _domColor;
    return valueColor;
  }



  String _displayText(String chunk) {
    var s = chunk.trim();
    final lower = s.toLowerCase();
    for (final kw in const ['dom', 'inter', 'محلي', 'دولي']) {
      final idx = kw == 'محلي' || kw == 'دولي'
          ? s.indexOf(kw)
          : lower.indexOf(kw);
      if (idx == -1) continue;

      final tail = s.substring(idx + kw.length).trim();
      if (tail.isEmpty) {
        s = s.substring(0, idx).trim();
        break;
      }
    }
    return s;
  }

  Widget _buildChunk(String chunk) {
    final trimmed = chunk.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();
    final display = _displayText(trimmed);
    if (display.isEmpty) return const SizedBox.shrink();
    return Text(
      display,
      style: TextStyle(
        color: _colorForChunk(trimmed),
        fontSize: AppFonts.s12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildValue(String value) {
    final chunks = value.split(',');
    if (chunks.length > 1) {
      return Wrap(
        spacing: 6,
        runSpacing: 2,
        children: chunks.map(_buildChunk).toList(),
      );
    }
    return _buildChunk(value);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Text(
          context.tr('lo'),
          style: const TextStyle(
            color: Color(0xFF2F6FD8),
            fontSize: AppFonts.s12,
            fontWeight: FontWeight.w500,
          ),
        ),
        ...values.map(_buildValue),
      ],
    );
  }
}

String _formatFlightDate(String raw, String localeCode) {
  final normalized = raw.trim();
  final parsed = _tryParseFlightDate(normalized);
  if (parsed == null) {
    if (normalized.isNotEmpty) {
      return normalized.toUpperCase();
    }
    return '--';
  }
  return DateFormat('d.MMM', localeCode).format(parsed).toUpperCase();
}

DateTime? _tryParseFlightDate(String raw) {
  if (raw.isEmpty) return null;

  final direct = DateTime.tryParse(raw);
  if (direct != null) return direct;

  const patterns = <String>[
    'd/M/yyyy',
    'dd/MM/yyyy',
    'd-M-yyyy',
    'dd-MM-yyyy',
    'd.M.yyyy',
    'dd.MM.yyyy',
    'yyyy/M/d',
    'yyyy/MM/dd',
    'yyyy-M-d',
    'yyyy-MM-dd',
  ];

  for (final pattern in patterns) {
    try {
      return DateFormat(pattern).parseStrict(raw);
    } catch (_) {}
  }

  return null;
}

class _AirportBlock extends StatelessWidget {
  const _AirportBlock({
    required this.code,
    required this.date,
    required this.isDark,
  });
  final String code;
  final String date;
  final bool isDark;
  @override
  Widget build(BuildContext context) {
    final color = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    final offColor = const Color(0xFFFF8A1F);
    return Row(
      children: [
        Text(
          code,
          style: TextStyle(
            color: code == 'OFF' ? offColor : color,
            fontSize: AppFonts.s24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          date,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF3B2D00),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFACC15)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFFACC15),
          fontSize: AppFonts.s11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Future<String?> _showFlyTypeDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final normalized = initial.trim().toUpperCase();
  const allowed = <String>{'TVL', 'CO'};
  final initialType = allowed.contains(normalized) ? normalized : 'TVL';

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _FlyTypePickerDialog(initialType: initialType),
  );
}

Future<String?> _showLegsDialog(
  BuildContext context, {
  String initial = '',
}) async {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(
        text: initial.replaceAll(RegExp(r'[^0-9]'), ''),
      );
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return _FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 220,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.primary, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 1,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: TextStyle(
                      color: isDark ? Colors.white : AppColors.primary,
                      fontSize: AppFonts.s16,
                    ),
                    decoration: InputDecoration(
                      hintText: context.tr('legs'),
                      hintStyle: TextStyle(
                        color: isDark
                            ? const Color(0xFFB9C1D4)
                            : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onSubmitted: (_) =>
                        Navigator.pop(context, controller.text.trim()),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, controller.text.trim()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

List<String> _buildOfferAirportOptions(List<String> base) {
  const fixed = ['JED', 'RUH', 'RT', 'RR', 'OFF'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

List<String> _buildAskAirportOptions(List<String> base) {
  const fixed = ['OFF', 'RT', 'RR', 'JED', 'RUH'];
  final remaining = base.where((a) => !fixed.contains(a)).toList();
  return [...fixed, ...remaining];
}

Future<String?> _showAirportDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  String initial = '',
  Alignment alignment = const Alignment(0, -0.08),
}) async {
  final initialAirport = _resolveInitialAirportOption(options, initial);

  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _AirportPickerDialog(
      title: title,
      options: options,
      initialAirport: initialAirport,
      alignment: alignment,
    ),
  );
}

String _resolveInitialAirportOption(List<String> options, String initial) {
  final text = initial.trim().toUpperCase();
  if (text.isEmpty) return options.first;

  final matched = options.firstWhere(
    (option) => option.toUpperCase() == text,
    orElse: () => '',
  );
  if (matched.isNotEmpty) return matched;

  return options.first;
}

Color _flightPopupScrimColor(bool isDark) {
  return isDark
      ? Colors.black.withValues(alpha: 0.34)
      : Colors.white.withValues(alpha: 0.62);
}

ImageFilter _flightPopupBlur() {
  return ImageFilter.blur(sigmaX: 100, sigmaY: 100);

}

class _FlightPopupOverlay extends StatelessWidget {
  const _FlightPopupOverlay({required this.child});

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
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Center(child: child),
        ],
      ),
    );
  }
}

class _FlyTypePickerDialog extends StatefulWidget {
  const _FlyTypePickerDialog({required this.initialType});

  final String initialType;

  @override
  State<_FlyTypePickerDialog> createState() => _FlyTypePickerDialogState();
}

class _FlyTypePickerDialogState extends State<_FlyTypePickerDialog> {
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final panelColor = Colors.transparent;
    final optionsPanel = isDark
        ? const Color(0xFF2B65C9)
        : const Color(0xFF2F6FD8);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: const Alignment(0.72, -0.08),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 110,
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: primaryOrWhite,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('flyType'),
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s33 / 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: optionsPanel,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Column(
                          children: ['TVL', 'CO']
                              .map(
                                (option) => InkWell(
                                  onTap: () =>
                                      setState(() => _selectedType = option),
                                  child: SizedBox(
                                    height: 34,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: AppFonts.s30 / 2,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 16,
                                          height: 16,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                            color: Colors.transparent,
                                          ),
                                          child: _selectedType == option
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 12,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 33,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, _selectedType),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            context.tr('submit'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppFonts.s31 / 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -17,
                  left: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AirportPickerDialog extends StatefulWidget {
  const _AirportPickerDialog({
    required this.title,
    required this.options,
    required this.initialAirport,
    required this.alignment,
  });

  final String title;
  final List<String> options;
  final String initialAirport;
  final Alignment alignment;

  @override
  State<_AirportPickerDialog> createState() => _AirportPickerDialogState();
}

class _AirportPickerDialogState extends State<_AirportPickerDialog> {
  late String _selectedAirport;
  late TextEditingController _searchController;
  late List<String> _filteredOptions;

  @override
  void initState() {
    super.initState();
    _selectedAirport = widget.initialAirport;
    _searchController = TextEditingController();
    _updateFilteredOptions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilteredOptions() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {

      _filteredOptions = widget.options.take(5).toList();
    } else {

      _filteredOptions = widget.options
          .where((option) => option.toLowerCase().contains(query))
          .take(5)
          .toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final panelColor = Colors.transparent;
    final optionsPanel = isDark
        ? const Color(0xFF2B65C9)
        : const Color(0xFF2F6FD8);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 140,
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: primaryOrWhite,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s33 / 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 128,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkBackground : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => _updateFilteredOptions(),
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            border: InputBorder.none,
                            hintText: context.tr('findMoreResults'),
                            hintStyle: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.white : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: optionsPanel,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Column(
                          children: _filteredOptions
                              .map(
                                (option) => InkWell(
                                  onTap: () =>
                                      setState(() => _selectedAirport = option),
                                  child: SizedBox(
                                    height: 34,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: AppFonts.s13,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          width: 16,
                                          height: 16,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                            color: Colors.transparent,
                                          ),
                                          child: _selectedAirport == option
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 12,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 33,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, _selectedAirport),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            context.tr('submit'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppFonts.s31 / 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -17,
                  left: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<String?> _showTimeDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final parts = initial.split(':');
  final initialHour = _parseTimePart(
    parts.isEmpty ? '' : parts.first,
    max: 23,
    fallback: 19,
  );
  final initialMinute = _parseTimePart(
    parts.length < 2 ? '' : parts[1],
    max: 59,
    fallback: 0,
  );

  final result = await showDialog<_ReportTimeValue>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _ReportTimePickerDialog(
      initialHour: initialHour,
      initialMinute: initialMinute,
    ),
  );

  if (result == null) return null;
  final hh = result.hour.toString().padLeft(2, '0');
  final mm = result.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

class _ReportTimeValue {
  const _ReportTimeValue({required this.hour, required this.minute});

  final int hour;
  final int minute;
}

class _ReportTimePickerDialog extends StatefulWidget {
  const _ReportTimePickerDialog({
    required this.initialHour,
    required this.initialMinute,
  });

  final int initialHour;
  final int initialMinute;

  @override
  State<_ReportTimePickerDialog> createState() =>
      _ReportTimePickerDialogState();
}

class _ReportTimePickerDialogState extends State<_ReportTimePickerDialog> {
  late int _hour;
  late int _minute;
  late final TextEditingController _hourController;
  late final TextEditingController _minuteController;

  @override
  void initState() {
    super.initState();
    _hour = widget.initialHour;
    _minute = widget.initialMinute;
    _hourController = TextEditingController(text: _formatTimePart(_hour));
    _minuteController = TextEditingController(text: _formatTimePart(_minute));
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  String _formatTimePart(int value) => value.toString().padLeft(2, '0');

  void _syncControllers() {
    final hourText = _formatTimePart(_hour);
    if (_hourController.text != hourText) {
      _hourController.value = TextEditingValue(
        text: hourText,
        selection: TextSelection.collapsed(offset: hourText.length),
      );
    }

    final minuteText = _formatTimePart(_minute);
    if (_minuteController.text != minuteText) {
      _minuteController.value = TextEditingValue(
        text: minuteText,
        selection: TextSelection.collapsed(offset: minuteText.length),
      );
    }
  }

  void _updateHourFromText(String raw) {
    setState(() {
      final parsed = int.tryParse(raw);
      _hour = (parsed ?? 0).clamp(0, 23);
    });
  }

  void _updateMinuteFromText(String raw) {
    setState(() {
      final parsed = int.tryParse(raw);
      _minute = (parsed ?? 0).clamp(0, 59);
    });
  }

  void _changeHour(int delta) {
    setState(() => _hour = (_hour + delta).clamp(0, 23));
    _syncControllers();
  }

  void _changeMinute(int delta) {
    setState(() => _minute = (_minute + delta).clamp(0, 59));
    _syncControllers();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.04),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 132,
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: primaryOrWhite, width: 1.2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('reportTime'),
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s33 / 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _TimeStepper(
                            controller: _hourController,
                            onChanged: _updateHourFromText,
                            onIncrement: () => _changeHour(1),
                            onDecrement: () => _changeHour(-1),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            ':',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFFFF8A1F),
                              fontSize: AppFonts.s16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _TimeStepper(
                            controller: _minuteController,
                            onChanged: _updateMinuteFromText,
                            onIncrement: () => _changeMinute(1),
                            onDecrement: () => _changeMinute(-1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 31,
                        width: 108,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(
                            context,
                            _ReportTimeValue(hour: _hour, minute: _minute),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                context.tr('submit'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: AppFonts.s15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -17,
                  left: -17,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeStepper extends StatelessWidget {
  const _TimeStepper({
    required this.controller,
    required this.onChanged,
    required this.onIncrement,
    required this.onDecrement,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

    return Container(
      width: 32,
      height: 72,
      decoration: BoxDecoration(
        border: Border.all(color: primaryOrWhite),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        children: [
          _StepperButton(icon: Icons.add, onTap: onIncrement, topRounded: true),
          Expanded(
            child: Center(
              child: SizedBox(
                width: double.infinity,
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  onChanged: onChanged,
                  style: TextStyle(
                    color: primaryOrWhite,
                    fontSize: AppFonts.s16,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.remove,
            onTap: onDecrement,
            bottomRounded: true,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    this.topRounded = false,
    this.bottomRounded = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool topRounded;
  final bool bottomRounded;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 20,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(topRounded ? 6 : 0),
            topRight: Radius.circular(topRounded ? 6 : 0),
            bottomLeft: Radius.circular(bottomRounded ? 6 : 0),
            bottomRight: Radius.circular(bottomRounded ? 6 : 0),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

int _parseTimePart(String raw, {required int max, required int fallback}) {
  final match = RegExp(r'\d+').firstMatch(raw.trim());
  final parsed = int.tryParse(match?.group(0) ?? '');
  if (parsed == null) return fallback;
  if (parsed < 0) return 0;
  if (parsed > max) return max;
  return parsed;
}

/// Public wrapper around the flight date picker dialog so other screens
/// (e.g. history) can reuse the same look & feel.
Future<String?> showFlightDateDialog(
  BuildContext context, {
  String initial = '',
}) =>
    _showDateDialog(context, initial: initial);

Future<String?> _showDateDialog(
  BuildContext context, {
  String initial = '',
}) async {
  final now = DateTime.now();
  final parsedInitial = DateTime.tryParse(initial);
  final firstDate = DateTime(now.year - 1, 1, 1);
  final lastDate = DateTime(now.year + 2, 12, 31);

  final initialDate =
      parsedInitial != null &&
          !parsedInitial.isBefore(firstDate) &&
          !parsedInitial.isAfter(lastDate)
      ? parsedInitial
      : now;

  final picked = await showDialog<DateTime>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _FlightDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );

  if (picked == null) return null;
  return DateFormat('yyyy-MM-dd').format(picked);
}

class _FlightDatePickerDialog extends StatefulWidget {
  const _FlightDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_FlightDatePickerDialog> createState() =>
      _FlightDatePickerDialogState();
}

class _FlightDatePickerDialogState extends State<_FlightDatePickerDialog> {
  late DateTime _visibleMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _visibleMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  int get _daysInMonth =>
      DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;

  int get _leadingEmptyCells {
    final firstWeekday = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    ).weekday;
    return firstWeekday % 7;
  }

  bool get _canGoPrevious {
    final previousMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    final firstOfVisible = DateTime(previousMonth.year, previousMonth.month, 1);
    return !firstOfVisible.isBefore(
      DateTime(widget.firstDate.year, widget.firstDate.month, 1),
    );
  }

  bool get _canGoNext {
    final nextMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    final firstOfVisible = DateTime(nextMonth.year, nextMonth.month, 1);
    return !firstOfVisible.isAfter(
      DateTime(widget.lastDate.year, widget.lastDate.month, 1),
    );
  }

  void _goPreviousMonth() {
    if (!_canGoPrevious) return;
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _goNextMonth() {
    if (!_canGoNext) return;
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  bool _isSelectable(DateTime value) {
    final dateOnly = DateTime(value.year, value.month, value.day);
    final first = DateTime(
      widget.firstDate.year,
      widget.firstDate.month,
      widget.firstDate.day,
    );
    final last = DateTime(
      widget.lastDate.year,
      widget.lastDate.month,
      widget.lastDate.day,
    );
    return !dateOnly.isBefore(first) && !dateOnly.isAfter(last);
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final localeCode = Localizations.localeOf(context).toString();
    final monthLabel = DateFormat('MMMM', localeCode).format(_visibleMonth);
    final dayCount = _leadingEmptyCells + _daysInMonth;

    return _FlightPopupOverlay(
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: primaryOrWhite,
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _DateNavButton(
                    icon: Icons.chevron_left,
                    enabled: _canGoPrevious,
                    onTap: _goPreviousMonth,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        monthLabel,
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  _DateNavButton(
                    icon: Icons.chevron_right,
                    enabled: _canGoNext,
                    onTap: _goNextMonth,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                children: List.generate(dayCount, (index) {
                  if (index < _leadingEmptyCells) {
                    return const SizedBox(width: 28, height: 28);
                  }

                  final day = index - _leadingEmptyCells + 1;
                  final date = DateTime(
                    _visibleMonth.year,
                    _visibleMonth.month,
                    day,
                  );
                  final selectable = _isSelectable(date);
                  final selected =
                      _selectedDate != null &&
                      _isSameDate(_selectedDate!, date);

                  return GestureDetector(
                    onTap: selectable
                        ? () => setState(() => _selectedDate = date)
                        : null,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: selected
                          ? const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: !selectable
                              ? const Color(0xFFB8C2D9)
                              : selected
                              ? Colors.white
                              : primaryOrWhite,
                          fontSize: AppFonts.s15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: ElevatedButton(
                  onPressed: _selectedDate == null
                      ? null
                      : () => Navigator.of(context).pop(_selectedDate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    context.tr('apply'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: AppFonts.s14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B45),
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
                      fontSize: AppFonts.s14,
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

class _DateNavButton extends StatelessWidget {
  const _DateNavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : const Color(0xFF9FB8EA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

Future<List<String>?> _showLoDialog(
  BuildContext context, {
  required List<String> initialItems,
}) {
  return showDialog<List<String>>(
    context: context,
    barrierColor: Colors.transparent,
    builder: (context) {
      final rows = _parseLoRows(initialItems);
      var nextId = 1;
      for (final row in rows) {
        if (row.id >= nextId) nextId = row.id + 1;
      }

      return StatefulBuilder(
        builder: (context, setState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

          return _FlightPopupOverlay(
            child: Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 18),
              backgroundColor: Colors.transparent,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    constraints: const BoxConstraints(maxWidth: 344),
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: primaryOrWhite,
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 240),
                          child: SingleChildScrollView(
                            child: Column(
                              children: rows.asMap().entries.map((entry) {
                                final index = entry.key;
                                final row = entry.value;
                                final canDelete = index > 0;

                                return Padding(
                                  key: ValueKey(row.id),
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        child: Text(
                                          'LO',
                                          style: TextStyle(
                                            color: primaryOrWhite,
                                            fontSize: AppFonts.s29 / 2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _LoNumberInput(
                                        value: row.hours,
                                        hint: context.tr('loHours'),
                                        onChanged: (value) => row.hours = value,
                                        textColor: primaryOrWhite,
                                        borderColor: primaryOrWhite,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        ':',
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFFFF8A1F),
                                          fontWeight: FontWeight.w700,
                                          fontSize: AppFonts.s17,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      _LoNumberInput(
                                        value: row.minutes,
                                        hint: context.tr('loMinutes'),
                                        onChanged: (value) =>
                                            row.minutes = value,
                                        textColor: primaryOrWhite,
                                        borderColor: primaryOrWhite,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: _LoTypeInput(
                                          type: row.type,
                                          onChanged: (value) =>
                                              setState(() => row.type = value),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      canDelete
                                          ? InkWell(
                                              onTap: () => setState(
                                                () => rows.remove(row),
                                              ),
                                              child: const Icon(
                                                Icons.delete_outline,
                                                size: 22,
                                                color: Color(0xFFFF2E2E),
                                              ),
                                            )
                                          : const SizedBox(width: 22),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              rows.add(
                                _LoRowData(
                                  id: nextId++,
                                  hours: '19',
                                  minutes: '15',
                                  type: 'Dom',
                                ),
                              );
                            }),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                border: Border.all(color: primaryOrWhite),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Icon(
                                Icons.add,
                                color: primaryOrWhite,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 162,
                          height: 30,
                          child: ElevatedButton(
                            onPressed: () {
                              final values = rows
                                  .map(_formatLoRow)
                                  .whereType<String>()
                                  .toList();
                              Navigator.pop(context, values);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              context.tr('apply'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: -14,
                    left: -14,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D121F),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _LoRowData {
  _LoRowData({
    required this.id,
    required this.hours,
    required this.minutes,
    required this.type,
  });

  final int id;
  String hours;
  String minutes;
  String type;
}

class _LoNumberInput extends StatelessWidget {
  const _LoNumberInput({
    required this.value,
    required this.hint,
    required this.onChanged,
    this.textColor,
    this.borderColor,
  });

  final String value;
  final String hint;
  final ValueChanged<String> onChanged;
  final Color? textColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 36,
      child: TextFormField(
        initialValue: value,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: TextStyle(
          color: textColor ?? AppColors.primary,
          fontSize: AppFonts.s14,
          fontWeight: FontWeight.w600,
        ),
        onChanged: (value) =>
            onChanged(value.replaceAll(RegExp(r'[^0-9]'), '')),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF7A8597), fontSize: AppFonts.s13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: BorderSide(color: borderColor ?? AppColors.primary),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 6,
          ),
          isDense: true,
        ),
      ),
    );
  }
}

class _LoTypeInput extends StatelessWidget {
  const _LoTypeInput({required this.type, required this.onChanged});

  final String type;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = type == 'Inter' ? 'Inter' : 'Dom';
    final shortDomestic = context.tr('loTypeDom');
    final shortInternational = context.tr('loTypeInter');
    final selectedColor = selected == 'Inter'
        ? const Color(0xFFFF2E2E)
        : const Color(0xFFFF8A1F);
    return Container(
      height: 36,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isDark ? Colors.white : AppColors.primary,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: isDark ? Colors.white : AppColors.primary,
            size: 22,
          ),
          style: TextStyle(
            color: selectedColor,
            fontSize: AppFonts.s14,
            fontWeight: FontWeight.w700,
          ),
          dropdownColor: isDark ? const Color(0xFF040404) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          selectedItemBuilder: (context) => [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                shortDomestic,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFF8A1F),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                shortInternational,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFF2E2E),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          items: [
            DropdownMenuItem(
              value: 'Dom',
              child: Text(
                context.tr('loTypeDomestic'),
                style: const TextStyle(
                  color: Color(0xFFFF8A1F),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            DropdownMenuItem(
              value: 'Inter',
              child: Text(
                context.tr('loTypeInternational'),
                style: const TextStyle(
                  color: Color(0xFFFF2E2E),
                  fontSize: AppFonts.s14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

enum _ImagePreviewAction { close, delete }

List<_LoRowData> _parseLoRows(List<String> initialItems) {
  final source = initialItems.isEmpty ? const ['19:15 Dom'] : initialItems;
  final rows = <_LoRowData>[];
  var id = 1;

  for (final value in source) {
    final text = value.trim();
    final match = RegExp(r'(\d{1,2})\s*[:.]\s*(\d{1,2})').firstMatch(text);
    final hours = match?.group(1) ?? '19';
    final minutes = match?.group(2) ?? '15';
    final remaining = match == null ? text : text.substring(match.end).trim();
    final type = _normalizeLoType(remaining);

    rows.add(_LoRowData(id: id++, hours: hours, minutes: minutes, type: type));
  }

  return rows.isEmpty
      ? <_LoRowData>[_LoRowData(id: 1, hours: '19', minutes: '15', type: 'Dom')]
      : rows;
}

String _normalizeLoType(String value) {
  final text = value.toLowerCase();
  if (text.contains('inter') || text.contains('دول')) return 'Inter';
  return 'Dom';
}

String? _formatLoRow(_LoRowData row) {
  final hour = _normalizeLoNumber(row.hours, max: 23);
  final minute = _normalizeLoNumber(row.minutes, max: 59);
  if (hour == null && minute == null) return null;

  final hh = (hour ?? 0).toString().padLeft(2, '0');
  final mm = (minute ?? 0).toString().padLeft(2, '0');
  final type = row.type == 'Inter' ? 'Inter' : 'Dom';
  return '$hh:$mm $type';
}

int? _normalizeLoNumber(String value, {required int max}) {
  final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
  if (parsed == null) return null;
  if (parsed < 0) return 0;
  if (parsed > max) return max;
  return parsed;
}

Future<String?> _showDetailsDialog(
  BuildContext context, {
  required String initial,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(text: initial);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

      return _FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 180,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: primaryOrWhite,
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 84,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: null,
                    expands: true,
                    style: TextStyle(
                      color: primaryOrWhite,
                      fontSize: AppFonts.s16,
                    ),
                    decoration: InputDecoration(
                      hintText: '${context.tr('details')} :',
                      hintStyle: TextStyle(
                        color: isDark
                            ? const Color(0xFFB9C1D4)
                            : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, controller.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<String?> _showFlightNumberDialog(
  BuildContext context, {
  required String initial,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (context) {
      final controller = TextEditingController(text: initial);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

      return _FlightPopupOverlay(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 220,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0x10000000) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: primaryOrWhite, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.transparent
                        : const Color.fromARGB(255, 202, 211, 225),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white : const Color(0xFFCAD3E1),
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    maxLines: 1,
                    style: TextStyle(
                      color: primaryOrWhite,
                      fontSize: AppFonts.s16,
                    ),
                    decoration: InputDecoration(
                      hintText: context.tr('flightNumber'),
                      hintStyle: TextStyle(
                        color: isDark
                            ? const Color(0xFFB9C1D4)
                            : const Color(0xFF7F8897),
                        fontSize: AppFonts.s16,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onSubmitted: (_) => Navigator.pop(context, controller.text),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, controller.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('apply'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFF4343),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: Text(
                          context.tr('close').toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: AppFonts.s23 / 2,
                          ),
                        ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _BrowseFilterSection extends StatelessWidget {
  const _BrowseFilterSection({
    required this.isDark,
    required this.airports,
    required this.filterFlyTypes,
    required this.filterLegs,
    required this.filterOfferAirport,
    required this.filterAskAirport,
    required this.filterFromDate,
    required this.filterToDate,
    required this.onFlyTypesChanged,
    required this.onLegsChanged,
    required this.onOfferAirportChanged,
    required this.onAskAirportChanged,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onSubmit,
    required this.onClear,
  });

  final bool isDark;
  final List<String> airports;
  final List<String> filterFlyTypes;
  final List<String> filterLegs;
  final String filterOfferAirport;
  final String filterAskAirport;
  final String filterFromDate;
  final String filterToDate;
  final ValueChanged<List<String>> onFlyTypesChanged;
  final ValueChanged<List<String>> onLegsChanged;
  final ValueChanged<String> onOfferAirportChanged;
  final ValueChanged<String> onAskAirportChanged;
  final ValueChanged<String> onFromDateChanged;
  final ValueChanged<String> onToDateChanged;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final divider = isDark ? Colors.white24 : Colors.black26;
    return Column(
      children: [
        Row(
           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
           children: [
             _FieldChip(
                width: 120,
                label: filterFlyTypes.isEmpty ? context.tr('flyType') : filterFlyTypes.join(','),
                withChevron: true,
                onTap: () async {
                   final res = await _showMultiSelectDialog(
                     context,
                     title: context.tr('flyType'),
                     options: const ['TVL', 'CO'],
                     initialSelected: filterFlyTypes,
                     alignment: const AlignmentDirectional(-0.56, -0.4),
                   );
                   if (res != null) onFlyTypesChanged(res);
                },
             ),
             _FieldChip(
                width: 120,
                label: filterLegs.isEmpty ? context.tr('legs') : filterLegs.first,
                withChevron: true,
                onTap: () async {
                   final initial = filterLegs.isEmpty ? 6 : (int.tryParse(filterLegs.first) ?? 6);
                   final res = await _showLegsSliderDialog(
                     context,
                     title: context.tr('legs'),
                     initialValue: initial,
                     alignment: const AlignmentDirectional(0.56, -0.4),
                   );
                   if (res != null) onLegsChanged([res.toString()]);
                },
             ),
           ],
        ),
        const SizedBox(height: 12),
        Divider(color: divider),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ActionPill(context.tr('offer')),
            _ActionPill(context.tr('ask')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 108,
              label: filterOfferAirport.isEmpty ? context.tr('airport') : filterOfferAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final offerOptions = _buildOfferAirportOptions(baseAirports);
                 final res = await _showAirportDialog(
                   context,
                   title: context.tr('airport'),
                   options: offerOptions,
                   initial: filterOfferAirport,
                   alignment: const Alignment(-0.56, 0.06),
                 );
                 if (res != null) onOfferAirportChanged(res);
              },
            ),
            _FieldChip(
              width: 108,
              label: filterAskAirport.isEmpty ? context.tr('airport') : filterAskAirport,
              withChevron: true,
              onTap: () async {
                 final baseAirports = airports.isEmpty ? const ['JED', 'RUH', 'CDG'] : airports;
                 final askOptions = _buildAskAirportOptions(baseAirports);
                 final res = await _showAirportDialog(
                   context,
                   title: context.tr('airport'),
                   options: askOptions,
                   initial: filterAskAirport,
                   alignment: const Alignment(0.56, 0.06),
                 );
                 if (res != null) onAskAirportChanged(res);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(color: divider),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(context.tr('from'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
                  width: 90,
                  label: filterFromDate.isEmpty ? context.tr('date') : filterFromDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                     final val = await _showDateDialog(context, initial: filterFromDate);
                     if (val != null) onFromDateChanged(val);
                  },
                ),
              ],
            ),
            Row(
              children: [
                Text(context.tr('to'), style: const TextStyle(color: Color(0xFFFF8A1F), fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                _FieldChip(
                  width: 90,
                  label: filterToDate.isEmpty ? context.tr('date') : filterToDate,
                  leading: Icons.calendar_month_outlined,
                  onTap: () async {
                     final val = await _showDateDialog(context, initial: filterToDate);
                     if (val != null) onToDateChanged(val);
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                side: BorderSide(color: isDark ? Colors.white : AppColors.primary, width: 1.2),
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
                side: BorderSide(color: isDark ? Colors.white : const Color(0xFFFF3B45), width: 1.2),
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

Future<List<String>?> _showMultiSelectDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  required List<String> initialSelected,
  AlignmentGeometry alignment = const AlignmentDirectional(0, 0),
}) async {
  return showDialog<List<String>>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _MultiSelectDialogContent(
      title: title,
      options: options,
      initialSelected: initialSelected,
      alignment: alignment,
    ),
  );
}

class _MultiSelectDialogContent extends StatefulWidget {
  const _MultiSelectDialogContent({
    required this.title,
    required this.options,
    required this.initialSelected,
    required this.alignment,
  });

  final String title;
  final List<String> options;
  final List<String> initialSelected;
  final AlignmentGeometry alignment;

  @override
  State<_MultiSelectDialogContent> createState() => _MultiSelectDialogContentState();
}

class _MultiSelectDialogContentState extends State<_MultiSelectDialogContent> {
  late List<String> _selectedOptions;

  @override
  void initState() {
    super.initState();
    _selectedOptions = List.from(widget.initialSelected);
  }

  void _toggleOption(String option) {
    setState(() {
      if (_selectedOptions.contains(option)) {
        _selectedOptions.remove(option);
      } else {
        _selectedOptions.add(option);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final optionsPanel = isDark ? const Color(0xFF2B65C9) : AppColors.primary;
    final headerPanel = isDark ? Colors.transparent : const Color(0xFFE9F0FD);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 120,
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.transparent : Colors.white,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: primaryOrWhite, width: 1.2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: headerPanel,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            color: primaryOrWhite,
                            fontSize: AppFonts.s30 / 2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: optionsPanel,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Column(
                          children: widget.options.map((option) {
                            final isSelected = _selectedOptions.contains(option);
                            return InkWell(
                              onTap: () => _toggleOption(option),
                              child: SizedBox(
                                height: 34,
                                child: Row(
                                  children: [
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        option,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: AppFonts.s13,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      width: 16,
                                      height: 16,
                                      margin: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.white),
                                        borderRadius: BorderRadius.circular(2),
                                        color: isSelected ? Colors.white : Colors.transparent,
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check, size: 12, color: AppColors.primary)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 33,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _selectedOptions),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            context.tr('submit'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppFonts.s31 / 2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -17,
                  left: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D121F),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
Future<int?> _showLegsSliderDialog(
  BuildContext context, {
  required String title,
  required int initialValue,
  AlignmentGeometry alignment = const AlignmentDirectional(0, 0),
}) async {
  return showDialog<int>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.transparent,
    builder: (_) => _LegsSliderDialogContent(
      title: title,
      initialValue: initialValue,
      alignment: alignment,
    ),
  );
}

class _LegsSliderDialogContent extends StatefulWidget {
  const _LegsSliderDialogContent({
    required this.title,
    required this.initialValue,
    required this.alignment,
  });

  final String title;
  final int initialValue;
  final AlignmentGeometry alignment;

  @override
  State<_LegsSliderDialogContent> createState() => _LegsSliderDialogContentState();
}

class _LegsSliderDialogContentState extends State<_LegsSliderDialogContent> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;
    final orange = const Color(0xFFFF8A1F);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: _flightPopupBlur(),
              child: Container(color: _flightPopupScrimColor(isDark)),
            ),
          ),
          Align(
            alignment: widget.alignment,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 280,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF151A22) : Colors.white,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: primaryOrWhite, width: 1.2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: primaryOrWhite,
                          fontSize: AppFonts.s30 / 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('0', style: TextStyle(color: orange, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Text('10', style: TextStyle(color: orange, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: orange,
                          inactiveTrackColor: orange.withValues(alpha: 0.3),
                          thumbColor: orange,
                          overlayColor: orange.withValues(alpha: 0.2),
                          valueIndicatorColor: orange,
                          valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                          showValueIndicator: ShowValueIndicator.onDrag,
                          thumbShape: _CustomSliderThumb(_value.toInt().toString(), orange),
                          trackHeight: 2,
                        ),
                        child: Slider(
                          value: _value,
                          min: 0,
                          max: 10,
                          divisions: 10,
                          onChanged: (val) => setState(() => _value = val),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _value.toInt()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            context.tr('submit'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: AppFonts.s16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -17,
                  left: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F6FD8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomSliderThumb extends SliderComponentShape {
  final String value;
  final Color color;
  const _CustomSliderThumb(this.value, this.color);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection? textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 14, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: this.value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: textDirection,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }
}

