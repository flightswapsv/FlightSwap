import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../chat/data/models/conversation_model.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../data/models/flight_model.dart';
import '../../data/models/trip_details_model.dart';
import '../../data/repositories/flight_repository.dart';
import '../../cubit/flight_cubit.dart';
import '../../cubit/flight_state.dart';
import 'flight_dialogs.dart';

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

// ─── From-flight variant ──────────────────────────────────────────────────────

class _FlightTripDetailsDialog extends StatelessWidget {
  const _FlightTripDetailsDialog({required this.flight, this.showMessageButton = false});

  final FlightModel flight;
  final bool showMessageButton;

  String _v(String? value, {String fallback = '--'}) {
    final t = value?.trim() ?? '';
    return t.isEmpty ? fallback : t;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final none = context.tr('none');
    final maxDialogHeight = (MediaQuery.sizeOf(context).height * 0.72).clamp(320.0, 560.0).toDouble();

    return FlightPopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 72),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: BoxConstraints(maxWidth: 340, maxHeight: maxDialogHeight),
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
                      _TripInfoRow(label: context.tr('name'), value: _v(flight.userName)),
                      _TripInfoRow(label: context.tr('employeeId'), value: _v(flight.userEmployeeId)),
                      // _TripInfoRow(label: context.tr('flightNumber'), value: _v(flight.flightNumber)),
                      _TripInfoRow(
                        label: context.tr('destination'),
                        value: '${_v(flight.departureCode)}  ${context.tr('forLabel')}  ${_v(flight.arrivalCode)}',
                      ),
                      // _TripInfoRow(label: context.tr('departureDate'), value: _v(flight.departureDate ?? flight.date)),
                      // _TripInfoRow(label: context.tr('arrivalDate'), value: _v(flight.arrivalDate ?? flight.date)),
                      _TripInfoRow(label: context.tr('reportTime'), value: _v(flight.displayReportTime)),
                      _TripInfoRow(
                        label: context.tr('legs'),
                        value: flight.legs != null ? '${flight.legs}' : '--',
                      ),
                      _TripInfoRow(label: context.tr('flyType'), value: _v(flight.displayFlyType)),
                      _TripLoRow(label: context.tr('offerLo'), items: flight.offerLoItems, fallback: none),
                      _TripLoRow(label: context.tr('askLo'), items: flight.askLoItems, fallback: none),
                      // _TripInfoRow(label: context.tr('airline'), value: _v(flight.airline)),
                      // _TripInfoRow(label: context.tr('planeType'), value: _v(flight.planeType)),
                      _TripInfoRow(label: context.tr('details'), value: _v(flight.details)),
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
                            errorBuilder: (ctx, e, stack) => Container(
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
                              child: const Icon(Icons.chat_bubble, color: Color(0xFF2F6FD8), size: 18),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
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

// ─── Browse/API variant ───────────────────────────────────────────────────────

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
  State<_BrowseTripDetailsDialog> createState() => _BrowseTripDetailsDialogState();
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
        _error = errorMessageFrom(e, fallback: screenContext.tr('couldNotLoadTripDetails'));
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
      final chatRepository = ChatRepository(screenContext.read<AuthRepository>());
      await chatRepository.sendMessage(recipientId: recipientId, message: message);
      final convPage = await chatRepository.getConversations();
      final conversation = _findConversationForUser(convPage.items, recipientId, details.userName);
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
      if (item.peerId == userId || item.peer?.id == userId) return item;
    }
    final normalizedName = userName.trim().toLowerCase();
    if (normalizedName.isEmpty) return null;
    for (final item in conversations) {
      if (item.displayName.trim().toLowerCase() == normalizedName) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputFill = isDark
        ? const Color(0x1AFFFFFF)
        : const Color.fromARGB(210, 225, 232, 243);
    final maxDialogHeight = (MediaQuery.sizeOf(context).height * 0.72).clamp(320.0, 560.0).toDouble();

    return FlightPopupOverlay(
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 72),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                constraints: BoxConstraints(maxWidth: 340, maxHeight: maxDialogHeight),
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
                                    color: isDark ? Colors.white : AppColors.primary,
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
            ),
            Positioned(
              top: 0,
              left: 0,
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
            Positioned(
              top: 0,
              right: 0,
              child: BlocBuilder<FlightCubit, FlightState>(
                builder: (context, state) {
                  final isFavorite = state.savedFlights.any((f) => f.effectiveTripId == widget.tripId);
                  return GestureDetector(
                    onTap: () {
                      context.read<FlightCubit>().toggleFavorite(widget.tripId, isFavorite);
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  );
                }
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

  String _dv(String value, {String fallback = '--'}) {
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
          _TripInfoRow(label: context.tr('name'), value: _dv(details.userName)),
          _TripInfoRow(label: context.tr('employeeId'), value: _dv(details.userEmployeeId)),
          // _TripInfoRow(label: context.tr('flightNumber'), value: _dv(details.flightNumber)),
          _TripInfoRow(
            label: context.tr('destination'),
            value: '${_dv(details.departure)}  ${context.tr('forLabel')}  ${_dv(details.arrival)}',
          ),
          // _TripInfoRow(label: context.tr('departureDate'), value: _dv(details.departureDate)),
          // _TripInfoRow(label: context.tr('arrivalDate'), value: _dv(details.arrivalDate)),
          _TripInfoRow(label: context.tr('reportTime'), value: _dv(details.reportTime)),
          _TripInfoRow(
            label: context.tr('legs'),
            value: details.legs != null ? '${details.legs}' : '--',
          ),
          _TripInfoRow(label: context.tr('flyType'), value: _dv(details.flyType)),
          _TripLoRow(label: context.tr('offerLo'), items: details.offerLo, fallback: none),
          _TripLoRow(label: context.tr('askLo'), items: details.askLo, fallback: none),
          // _TripInfoRow(label: context.tr('airline'), value: _dv(details.airline)),
          // _TripInfoRow(label: context.tr('planeType'), value: _dv(details.planeType)),
          _TripInfoRow(label: context.tr('details'), value: _dv(details.details)),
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
                errorBuilder: (ctx, e, stack) => Container(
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
                  child: const Icon(Icons.chat_bubble, color: Color(0xFF2F6FD8), size: 18),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Shared row widgets ───────────────────────────────────────────────────────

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
