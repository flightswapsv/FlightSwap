import 'dart:async';
import 'package:flight_swap/core/theme/app_fonts.dart';

import 'package:flutter/material.dart';

enum AppSnackBarType { success, error }

OverlayEntry? _activeEntry;
Timer? _dismissTimer;

void showAppSnackBar(
  BuildContext context,
  String message, {
  AppSnackBarType type = AppSnackBarType.error,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  if (message.trim().isEmpty) return;

  _dismissTimer?.cancel();
  _activeEntry?.remove();
  _activeEntry = null;

  final entry = OverlayEntry(
    builder: (context) => _AppSnackBarOverlay(message: message, type: type),
  );

  _activeEntry = entry;
  overlay.insert(entry);

  _dismissTimer = Timer(const Duration(seconds: 3), () {
    if (_activeEntry == entry) {
      entry.remove();
      _activeEntry = null;
    }
  });
}

void showAppErrorSnackBar(BuildContext context, String message) {
  showAppSnackBar(context, message, type: AppSnackBarType.error);
}

void showAppSuccessSnackBar(BuildContext context, String message) {
  showAppSnackBar(context, message, type: AppSnackBarType.success);
}

class _AppSnackBarOverlay extends StatelessWidget {
  const _AppSnackBarOverlay({required this.message, required this.type});

  final String message;
  final AppSnackBarType type;

  @override
  Widget build(BuildContext context) {
    final isSuccess = type == AppSnackBarType.success;
    final backgroundColor = isSuccess
        ? const Color(0xFF33C95B)
        : const Color(0xFFFF4343);
    final iconData = isSuccess ? Icons.check_rounded : Icons.close_rounded;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: IgnorePointer(
          ignoring: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: Material(
                  color: Colors.transparent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child: Text(
                              message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: AppFonts.s16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              iconData,
                              color: backgroundColor,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
