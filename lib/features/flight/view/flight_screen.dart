import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/flight_cubit.dart';
import '../cubit/flight_state.dart';
import '../data/models/flight_model.dart';
import '../data/models/publish_trip_request.dart';
import '../data/repositories/flight_repository.dart';
import 'widgets/flight_card.dart';
import 'widgets/flight_composer.dart';
import 'widgets/flight_dialogs.dart';
import 'widgets/flight_filter.dart';
import 'widgets/flight_search_bar.dart';
import 'widgets/flight_tabs.dart';
import 'widgets/roster_calendar_view.dart';
import 'widgets/trip_details_dialog.dart';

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
  int? _editingFlightId;
  FlightModel? _originalFlight;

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

  void _showError(String message) => showAppErrorSnackBar(context, message);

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
      _editingFlightId = null;
      _originalFlight = null;
    });
  }

  void _startEditing(FlightModel flight) {
    setState(() {
      _originalFlight = flight;
      _editingFlightId = flight.effectiveTripId;
      _flightNumberController.text = flight.flightNumber;
      _detailsController.text = flight.details ?? '';
      _legs = flight.displayLegs;
      _flyType = flight.displayFlyType;
      _reportTime = flight.displayReportTime;
      _imagePath = flight.imagePath;
      
      // Update image label to show that an image exists
      if (flight.imagePath != null && flight.imagePath!.isNotEmpty) {
        _imageLabel = context.tr('image');
      } else {
        _imageLabel = '';
      }

      _offerAirport = flight.departure;
      _askAirport = flight.arrival;
      _offerDate = flight.departureDate ?? flight.date;
      _askDate = flight.arrivalDate ?? '';
      _offerLo
        ..clear()
        ..addAll(flight.offerLoList);
      _askLo
        ..clear()
        ..addAll(flight.askLoList);
    });
    final cubit = context.read<FlightCubit>();
    if (!cubit.state.showComposer) cubit.toggleComposer();
  }

  Future<void> _confirmAndDeleteFlight(FlightModel flight) async {
    final confirmed = await showDeleteTripConfirmDialog(context);
    if (!mounted || confirmed != true) return;
    context.read<FlightCubit>().deleteFlight(flight.effectiveTripId);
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
      } else if (action == _ImagePreviewAction.change) {
        await _pickImage();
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
    } else if (action == _ImagePreviewAction.change) {
      await _pickImage();
    }
  }

  void _clearPickedImage() {
    setState(() {
      _imagePath = null;
      _imageLabel = '';
    });
  }

  Future<_ImagePreviewAction?> _showImagePreviewDialog(String imagePath) {
    // Determine if the image path is network-based or local
    final bool isNetworkUrl = imagePath.startsWith('http') || imagePath.startsWith('https');
    final String resolvedPath = isNetworkUrl ? imagePath : AppConstants.resolveAssetUrl(imagePath);
    
    // Check if the original path exists locally
    final File localFile = File(imagePath);
    final bool existsLocally = !isNetworkUrl && localFile.existsSync();
    
    // During editing, if it's not local, we treat it as a network image
    final bool treatAsNetwork = isNetworkUrl || (!existsLocally && _editingFlightId != null);

    return showDialog<_ImagePreviewAction>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) {
        return FlightPopupOverlay(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 44, vertical: 72),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    color: const Color(0xFF151A22),
                    constraints: const BoxConstraints(maxHeight: 365),
                    width: double.infinity,
                    child: treatAsNetwork
                        ? Image.network(
                            resolvedPath,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Text(
                                      context.tr('couldNotPickImage'),
                                      style: const TextStyle(color: Colors.white),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                          )
                        : (existsLocally)
                            ? Image.file(localFile, fit: BoxFit.contain)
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
                          Navigator.pop(context, _ImagePreviewAction.change),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                          size: 20,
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

    String missing(String fieldKey) =>
        context.tr('pleaseEnterField', {'field': context.tr(fieldKey)});

    if (reportTime.isEmpty) { _showError(missing('reportTime')); return; }
    if (departure.isEmpty) { _showError(missing('offerAirport')); return; }
    if (arrival.isEmpty) { _showError(missing('askAirport')); return; }
    if (date.isEmpty) { _showError(missing('date')); return; }
    if (position.isEmpty) { _showError(missing('position')); return; }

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
      legs: (_editingFlightId != null && _legs.trim() == _originalFlight?.displayLegs)
          ? null
          : (_legs.trim().isEmpty ? null : _legs.trim()),
      flyType: _flyType.trim().isEmpty ? null : _flyType.trim(),
      offerLo: _offerLo,
      askLo: _askLo,
    );

    final cubit = context.read<FlightCubit>();
    if (_editingFlightId != null) {
      cubit.updateFlight(_editingFlightId!, request);
    } else {
      cubit.publishFlight(request);
    }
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
      child: BlocBuilder<FlightCubit, FlightState>(
        builder: (context, state) {
          return Scaffold(
            bottomNavigationBar: const AppBottomNavBar(
              currentItem: AppNavItem.flight,
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
            floatingActionButton: (state.currentTab == FlightTab.mine && !state.showComposer)
                ? FloatingActionButton.extended(
                    onPressed: () => context.read<FlightCubit>().toggleComposer(),
                    backgroundColor: Colors.white,
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: Color(0xFF2F6FD8), width: 1.5),
                    ),
                    label: const Row(
                      children: [
                        Icon(Icons.add, color: Color(0xFF2F6FD8), size: 18),
                        SizedBox(width: 4),
                        Text(
                          'Add swap',
                          style: TextStyle(
                            color: Color(0xFF2F6FD8),
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            body: SafeArea(
              child: RefreshIndicator(
                onRefresh: () => context.read<FlightCubit>().initialize(isRefresh: true),
                child: AdaptiveBody(
                  maxWidth: 860,
                  child: ListView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(
                                  Icons.notifications_none,
                                  color: Color(0xFF2F6FD8),
                                  size: 24,
                                ),
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Colors.orange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FlightTabs(
                        currentTab: state.currentTab,
                        onChanged: (tab) {
                          _searchController.clear();
                          FocusScope.of(context).unfocus();
                          context.read<FlightCubit>().selectTab(tab);
                        },
                      ),
                      const SizedBox(height: 14),
                      if (state.currentTab != FlightTab.roster)
                        Row(
                          children: [
                            if (state.currentTab == FlightTab.mine) ...[
                              GestureDetector(
                                onTap: () => context.read<FlightCubit>().toggleComposer(),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2F6FD8),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add, color: Colors.white, size: 24),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            GestureDetector(
                              onTap: () => setState(() => _showFilter = !_showFilter),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _showFilter ? const Color(0xFF2F6FD8) : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF2F6FD8), width: 1.5),
                                ),
                                child: Icon(
                                  Icons.tune,
                                  color: _showFilter ? Colors.white : const Color(0xFF2F6FD8),
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FlightSearchBar(
                                controller: _searchController,
                                hintText: context.tr('flightNumber'),
                                onChanged: (value) =>
                                    context.read<FlightCubit>().updateQuery(value),
                                onSearchPressed: () {
                                  FocusScope.of(context).unfocus();
                                  context.read<FlightCubit>().updateQuery(_searchController.text);
                                },
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      if (_showFilter && state.currentTab != FlightTab.roster) ...[
                        FlightFilterSection(
                          isDark: isDark,
                          airports: state.airports,
                          filterFlyTypes: _filterFlyTypes,
                          filterLegs: _filterLegs,
                          filterOfferAirport: _filterOfferAirport,
                          filterAskAirport: _filterAskAirport,
                          filterFromDate: _filterFromDate,
                          filterToDate: _filterToDate,
                          onFlyTypesChanged: (val) =>
                              setState(() => _filterFlyTypes = val),
                          onLegsChanged: (val) =>
                              setState(() => _filterLegs = val),
                          onOfferAirportChanged: (val) =>
                              setState(() => _filterOfferAirport = val),
                          onAskAirportChanged: (val) =>
                              setState(() => _filterAskAirport = val),
                          onFromDateChanged: (val) =>
                              setState(() => _filterFromDate = val),
                          onToDateChanged: (val) =>
                              setState(() => _filterToDate = val),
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
                        ComposerSection(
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
                            final value = await showFlightNumberDialog(
                              context,
                              initial: _flightNumberController.text,
                            );
                            if (value != null) {
                              setState(() => _flightNumberController.text = value);
                            }
                          },
                          onPickLegs: () async {
                            final value = await showLegsDialog(context, initial: _legs);
                            if (value != null) setState(() => _legs = value);
                          },
                          onPickFlyType: () async {
                            final value = await showFlyTypeDialog(context, initial: _flyType);
                            if (value != null) setState(() => _flyType = value);
                          },
                          onPickReportTime: () async {
                            final value = await showTimeDialog(context, initial: _reportTime);
                            if (value != null) setState(() => _reportTime = value);
                          },
                          onPickImage: _onImageFieldTap,
                          onPickDetails: () async {
                            final value = await showDetailsDialog(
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
                            final offerOptions = buildOfferAirportOptions(baseAirports);
                            final value = await showAirportDialog(
                              context,
                              title: context.tr('offerAirport'),
                              options: offerOptions,
                              initial: _offerAirport,
                              alignment: const Alignment(-0.56, 0.06),
                            );
                            if (value != null) setState(() => _offerAirport = value);
                          },
                          onPickAskAirport: () async {
                            final baseAirports = state.airports.isEmpty
                                ? const ['JED', 'RUH', 'CDG']
                                : state.airports;
                            final askOptions = buildAskAirportOptions(baseAirports);
                            final value = await showAirportDialog(
                              context,
                              title: context.tr('askAirport'),
                              options: askOptions,
                              initial: _askAirport,
                              alignment: const Alignment(0.56, 0.06),
                            );
                            if (value != null) setState(() => _askAirport = value);
                          },
                          onPickOfferDate: () async {
                            final value = await showFlightDateDialog(
                              context,
                              initial: _offerDate,
                            );
                            if (value != null) setState(() => _offerDate = value);
                          },
                          onPickAskDate: () async {
                            final value = await showFlightDateDialog(
                              context,
                              initial: _askDate,
                            );
                            if (value != null) setState(() => _askDate = value);
                          },
                          onPickOfferLo: () async {
                            final value = await showLoDialog(
                              context,
                              initialItems: _offerLo,
                            );
                            if (value != null) {
                              setState(() {
                                _offerLo..clear()..addAll(value);
                              });
                            }
                          },
                          onPickAskLo: () async {
                            final value = await showLoDialog(
                              context,
                              initialItems: _askLo,
                            );
                            if (value != null) {
                              setState(() {
                                _askLo..clear()..addAll(value);
                              });
                            }
                          },
                          onCancel: () {
                            _resetComposer();
                            context.read<FlightCubit>().toggleComposer();
                          },
                          onSubmit: state.publishing ? null : _submitFlight,
                          isEditing: _editingFlightId != null,
                        ),
                      ] else if (state.loading) ...[
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ] else if (state.currentTab == FlightTab.roster) ...[
                        const RosterCalendarView(),
                      ] else ...[
                        ...state.visibleFlights.map(
                          (flight) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: FlightCard(
                              flight: flight,
                              isDark: isDark,
                              onTap: () => _openTripDialog(
                                flight,
                                showMessageButton:
                                    state.currentTab == FlightTab.browse,
                              ),
                              onEdit: state.currentTab == FlightTab.mine
                                  ? () => _startEditing(flight)
                                  : null,
                              onDelete: state.currentTab == FlightTab.mine
                                  ? () => _confirmAndDeleteFlight(flight)
                                  : null,
                            ),
                          ),
                        ),
                        if (state.visibleFlights.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 48),
                            child: Center(
                              child: Text(
                                context.tr('noFlightsFound'),
                                style: TextStyle(
                                  color: hint,
                                  fontSize: AppFonts.s16,
                                ),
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
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openTripDialog(FlightModel flight, {bool showMessageButton = true}) async {
    await showTripDetailsDialogFromFlight(
      context,
      flight,
      showMessageButton: showMessageButton,
    );
  }
}

enum _ImagePreviewAction { close, delete, change }
