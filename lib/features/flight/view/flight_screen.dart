import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../auth/data/repositories/auth_repository.dart';
import '../cubit/flight_cubit.dart';
import '../cubit/flight_state.dart';
import '../data/models/publish_trip_request.dart';
import '../data/repositories/flight_repository.dart';
import '../data/models/flight_model.dart';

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
  static const List<String> _positionOptions = [
    'Captain',
    'First Officer',
    'Cabin Crew',
  ];

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flightNumberController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String _legs = '';
  String _flyType = '';
  String _position = '';
  String _reportTime = '';
  String _imageLabel = '';
  String? _imagePath;
  String _offerAirport = '';
  String _askAirport = '';
  String _offerDate = '';
  String _askDate = '';
  final List<String> _offerLo = [];
  final List<String> _askLo = [];

  @override
  void initState() {
    super.initState();
    final userPosition = context
        .read<AuthRepository>()
        .currentUser
        ?.positionName;
    if (userPosition != null && userPosition.trim().isNotEmpty) {
      _position = userPosition.trim();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _flightNumberController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    showAppErrorSnackBar(context, message);
  }

  void _resetComposer() {
    final userPosition =
        context.read<AuthRepository>().currentUser?.positionName?.trim() ?? '';
    if (!mounted) return;
    setState(() {
      _flightNumberController.clear();
      _detailsController.clear();
      _legs = '';
      _flyType = '';
      _position = userPosition;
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

  String _buildPublishNotes() {
    final lines = <String>[
      if (_detailsController.text.trim().isNotEmpty)
        _detailsController.text.trim(),
      if (_reportTime.isNotEmpty) 'Report time: $_reportTime',
      if (_legs.isNotEmpty) 'Legs: $_legs',
      if (_flyType.isNotEmpty) 'Fly type: $_flyType',
      if (_offerLo.isNotEmpty) 'Offer LO: ${_offerLo.join(', ')}',
      if (_askLo.isNotEmpty) 'Ask LO: ${_askLo.join(', ')}',
    ];
    return lines.join('\n').trim();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (!mounted || image == null) return;

      final normalizedPath = image.path.replaceAll('\\', '/');
      final parts = normalizedPath.split('/');
      final fileName = parts.isEmpty ? 'Selected image' : parts.last;

      setState(() {
        _imagePath = image.path;
        _imageLabel = fileName;
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Could not pick image');
    }
  }

  void _submitFlight() {
    final flightNumber = _flightNumberController.text.trim();
    final departure = _offerAirport.trim();
    final arrival = _askAirport.trim();
    final date = _offerDate.trim();
    final userPosition =
        context.read<AuthRepository>().currentUser?.positionName?.trim() ?? '';
    final position = _position.trim().isNotEmpty
        ? _position.trim()
        : userPosition;

    if (flightNumber.isEmpty ||
        departure.isEmpty ||
        arrival.isEmpty ||
        date.isEmpty ||
        position.isEmpty) {
      _showError(
        'Please complete flight number, departure, arrival, date, and position',
      );
      return;
    }

    final notes = _buildPublishNotes();
    final request = PublishTripRequest(
      flightNumber: flightNumber,
      departure: departure,
      arrival: arrival,
      date: date,
      position: position,
      notes: notes.isEmpty ? null : notes,
      expiresAt: _askDate.trim().isEmpty ? null : _askDate.trim(),
      imagePath: _imagePath,
    );

    context.read<FlightCubit>().publishFlight(request);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : AppColors.primary;
    final hint = isDark ? AppColors.hintDark : AppColors.hintLight;
    final divider = isDark ? Colors.white24 : Colors.black26;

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
          showAppSuccessSnackBar(context, state.successMessage!);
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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    Center(
                      child: Text(
                        'Flight',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FlightTabs(
                      currentTab: state.currentTab,
                      onChanged: (tab) =>
                          context.read<FlightCubit>().selectTab(tab),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              context.read<FlightCubit>().toggleComposer(),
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
                        Expanded(
                          child: _SearchBar(
                            controller: _searchController,
                            hintText: 'Flight number',
                            onChanged: (value) =>
                                context.read<FlightCubit>().updateQuery(value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (state.showComposer) ...[
                      _ComposerSection(
                        isDark: isDark,
                        flightNumberController: _flightNumberController,
                        detailsController: _detailsController,
                        legs: _legs,
                        flyType: _flyType,
                        position: _position,
                        reportTime: _reportTime,
                        imageLabel: _imageLabel,
                        offerAirport: _offerAirport,
                        askAirport: _askAirport,
                        offerDate: _offerDate,
                        askDate: _askDate,
                        offerLo: _offerLo,
                        askLo: _askLo,
                        onPickFlightNumber: () async {
                          final value = await _showTextDialog(
                            context,
                            title: 'Flight number',
                            initial: _flightNumberController.text,
                          );
                          if (value != null) {
                            setState(
                              () => _flightNumberController.text = value,
                            );
                          }
                        },
                        onPickLegs: () async {
                          final value = await _showChoiceDialog(
                            context,
                            title: 'Legs',
                            options: const ['4 legs', '8 legs', '10 legs'],
                            multi: false,
                          );
                          if (value != null) {
                            setState(() => _legs = value.first);
                          }
                        },
                        onPickFlyType: () async {
                          final value = await _showChoiceDialog(
                            context,
                            title: 'Fly type',
                            options: const ['TVL', 'CO', 'RR'],
                            multi: false,
                          );
                          if (value != null) {
                            setState(() => _flyType = value.join(', '));
                          }
                        },
                        onPickPosition: () async {
                          final value = await _showChoiceDialog(
                            context,
                            title: 'Position',
                            options: _positionOptions,
                            multi: false,
                          );
                          if (value != null) {
                            setState(() => _position = value.first);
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
                        onPickImage: _pickImage,
                        onPickDetails: () async {
                          final value = await _showTextDialog(
                            context,
                            title: 'Details',
                            initial: _detailsController.text,
                          );
                          if (value != null) {
                            setState(() => _detailsController.text = value);
                          }
                        },
                        onPickOfferAirport: () async {
                          final value = await _showChoiceDialog(
                            context,
                            title: 'Offer airport',
                            options: const ['JFK', 'JED', 'RUH', 'OFF'],
                            multi: false,
                          );
                          if (value != null) {
                            setState(() => _offerAirport = value.first);
                          }
                        },
                        onPickAskAirport: () async {
                          final value = await _showChoiceDialog(
                            context,
                            title: 'Ask airport',
                            options: const ['OFF', 'JED', 'RUH', 'CDG'],
                            multi: false,
                          );
                          if (value != null) {
                            setState(() => _askAirport = value.first);
                          }
                        },
                        onPickOfferDate: () async {
                          final value = await _showDateDialog(context);
                          if (value != null) {
                            setState(() => _offerDate = value);
                          }
                        },
                        onPickAskDate: () async {
                          final value = await _showDateDialog(context);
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
                          child: _FlightCard(flight: flight, isDark: isDark),
                        ),
                      ),
                      if (state.visibleFlights.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: Center(
                            child: Text(
                              'No flights found',
                              style: TextStyle(color: hint, fontSize: 16),
                            ),
                          ),
                        ),
                    ],
                    if (!state.showComposer) const SizedBox(height: 16),
                    if (!state.showComposer) Divider(color: divider, height: 1),
                  ],
                ),
              );
            },
          ),
        ),
      ),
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
            label: 'My trips',
            selected: currentTab == FlightTab.mine,
            onTap: () => onChanged(FlightTab.mine),
          ),
          _TabButton(
            label: 'Browse',
            selected: currentTab == FlightTab.browse,
            onTap: () => onChanged(FlightTab.browse),
          ),
          _TabButton(
            label: 'Crew',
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
              color: selected ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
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
  });
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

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
              decoration: InputDecoration.collapsed(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: isDark ? AppColors.hintDark : AppColors.hintLight,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune, color: AppColors.primary, size: 20),
            padding: EdgeInsets.zero,
          ),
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
    required this.position,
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
    required this.onPickPosition,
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
  final String position;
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
  final VoidCallback onPickPosition;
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
                  ? 'Flight number'
                  : flightNumberController.text,
              onTap: onPickFlightNumber,
            ),
            _FieldChip(
              width: 66,
              label: legs.isEmpty ? 'Legs' : legs,
              onTap: onPickLegs,
            ),
            _FieldChip(
              width: 92,
              label: flyType.isEmpty ? 'Fly type' : flyType,
              onTap: onPickFlyType,
              withChevron: true,
            ),
            _FieldChip(
              width: 128,
              label: position.isEmpty ? 'Position' : position,
              onTap: onPickPosition,
              withChevron: true,
            ),
            _FieldChip(
              width: 138,
              label: reportTime.isEmpty ? 'Report time' : 'Report $reportTime',
              onTap: onPickReportTime,
              withChevron: true,
            ),
            _FieldChip(
              width: 128,
              label: imageLabel.isEmpty ? 'Image' : imageLabel,
              onTap: onPickImage,
              trailingPlus: imageLabel.isEmpty,
            ),
            _FieldChip(
              width: 92,
              label: detailsController.text.isEmpty ? 'Details' : 'Details',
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
          children: const [_ActionPill('OFFER'), _ActionPill('ASK')],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 108,
              label: offerAirport.isEmpty ? 'AIR PORT' : offerAirport,
              onTap: onPickOfferAirport,
              withChevron: true,
            ),
            const Text(
              'FOR',
              style: TextStyle(
                color: Color(0xFFFF8A1F),
                fontWeight: FontWeight.w700,
                fontSize: 28 / 2,
              ),
            ),
            _FieldChip(
              width: 108,
              label: askAirport.isEmpty ? 'AIR PORT' : askAirport,
              onTap: onPickAskAirport,
              withChevron: true,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 76,
              label: offerDate.isEmpty ? 'Date' : offerDate,
              onTap: onPickOfferDate,
              leading: Icons.calendar_month_outlined,
            ),
            _FieldChip(
              width: 76,
              label: askDate.isEmpty ? 'Date' : askDate,
              onTap: onPickAskDate,
              leading: Icons.calendar_month_outlined,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FieldChip(
              width: 76,
              label: offerLo.isEmpty ? 'LO' : 'LO ${offerLo.length}',
              onTap: onPickOfferLo,
              trailingPlus: offerLo.isEmpty,
              withChevron: offerLo.isNotEmpty,
            ),
            _FieldChip(
              width: 76,
              label: askLo.isEmpty ? 'LO' : 'LO ${askLo.length}',
              onTap: onPickAskLo,
              trailingPlus: askLo.isEmpty,
              withChevron: askLo.isNotEmpty,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            ElevatedButton(onPressed: onSubmit, child: const Text('Publish')),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: onCancel,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF4343),
              ),
              child: const Text('Cancel'),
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
  });
  final double width;
  final String label;
  final VoidCallback? onTap;
  final bool withChevron;
  final bool trailingPlus;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark
                      ? (label == 'OFF'
                            ? const Color(0xFFFF8A1F)
                            : Colors.white)
                      : AppColors.primary,
                  fontSize: 13,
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
          fontSize: 15,
        ),
      ),
    );
  }
}

class _FlightCard extends StatelessWidget {
  const _FlightCard({required this.flight, required this.isDark});
  final FlightModel flight;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? const Color(0xFF00C4FF) : AppColors.primary;
    final departureDate = _formatFlightDate(flight.date);
    final arrivalDate = _formatFlightDate(flight.date);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF040404) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                flight.flightNumber.isEmpty ? '--' : flight.flightNumber,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Report Time:',
                style: TextStyle(color: textColor, fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(
                flight.displayReportTime,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              _Badge(label: flight.displayLegs),
              const SizedBox(width: 6),
              _Badge(label: flight.displayFlyType),
              const SizedBox(width: 6),
              const _Badge(label: 'CO'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _AirportBlock(
                code: flight.departureCode,
                date: departureDate,
                isDark: isDark,
              ),
              const Text(
                'For',
                style: TextStyle(
                  color: Color(0xFFFF8A1F),
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              _AirportBlock(
                code: flight.arrivalCode.isEmpty ? 'OFF' : flight.arrivalCode,
                date: arrivalDate,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                'LO ${flight.displayLo} ${flight.displayLo} ${flight.displayLo}',
                style: TextStyle(
                  color: const Color(0xFFFACC15),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'LO  ${flight.arrivalCode == 'OFF' ? 'none' : flight.displayLo}',
                style: TextStyle(
                  color: flight.arrivalCode == 'OFF'
                      ? const Color(0xFFFF8A1F)
                      : Colors.redAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatFlightDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw.isEmpty ? '--' : raw;
  return DateFormat('d.MMM').format(parsed).toUpperCase();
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
            fontSize: 24,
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
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Future<List<String>?> _showChoiceDialog(
  BuildContext context, {
  required String title,
  required List<String> options,
  bool multi = false,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final selected = <String>{};
      return AlertDialog(
        backgroundColor: isDark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.primary),
        ),
        title: Text(
          title,
          style: TextStyle(color: isDark ? Colors.white : AppColors.primary),
        ),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: options
                .map(
                  (option) => CheckboxListTile(
                    value: selected.contains(option),
                    onChanged: (_) => setState(() {
                      if (multi) {
                        selected.contains(option)
                            ? selected.remove(option)
                            : selected.add(option);
                      } else {
                        selected
                          ..clear()
                          ..add(option);
                      }
                    }),
                    title: Text(
                      option,
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.primary,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selected.toList()),
            child: const Text('Submit'),
          ),
        ],
      );
    },
  );
}

Future<String?> _showTimeDialog(BuildContext context, {String initial = ''}) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      final hour = TextEditingController(
        text: initial.split(':').firstOrNull ?? '19',
      );
      final minute = TextEditingController(
        text: initial.split(':').skip(1).firstOrNull ?? '00',
      );
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return AlertDialog(
        backgroundColor: isDark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.primary),
        ),
        title: Text(
          'Report time',
          style: TextStyle(color: isDark ? Colors.white : AppColors.primary),
        ),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: hour,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Hour'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: minute,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Min'),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, '${hour.text}:${minute.text}'),
            child: const Text('Submit'),
          ),
        ],
      );
    },
  );
}

Future<String?> _showDateDialog(BuildContext context) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 2),
    initialDate: now,
  );
  if (picked == null) return null;
  return DateFormat('yyyy-MM-dd').format(picked);
}

Future<List<String>?> _showLoDialog(
  BuildContext context, {
  required List<String> initialItems,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final items = List<String>.from(
        initialItems.isEmpty ? ['19:15 Dom'] : initialItems,
      );
      return AlertDialog(
        backgroundColor: isDark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.primary),
        ),
        title: Text(
          'LO',
          style: TextStyle(color: isDark ? Colors.white : AppColors.primary),
        ),
        content: StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...items.asMap().entries.map(
                  (entry) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => items.removeAt(entry.key)),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => setState(() => items.add('19:15 Dom')),
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, items),
            child: const Text('Apply'),
          ),
        ],
      );
    },
  );
}

Future<String?> _showTextDialog(
  BuildContext context, {
  required String title,
  required String initial,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      final controller = TextEditingController(text: initial);
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return AlertDialog(
        backgroundColor: isDark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.primary),
        ),
        title: Text(
          title,
          style: TextStyle(color: isDark ? Colors.white : AppColors.primary),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(hintText: title),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Apply'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF4343),
            ),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
