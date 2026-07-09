import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class ComposerSection extends StatefulWidget {
  const ComposerSection({
    super.key,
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
    this.isEditing = false,
  });

  final bool isDark;
  final bool isEditing;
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
  State<ComposerSection> createState() => _ComposerSectionState();
}

class _ComposerSectionState extends State<ComposerSection> {
  bool _offerExpanded = false;
  bool _askExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF050B18).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1D3557), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row: OFFER | FOR | ASK
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeaderTab(label: context.tr('offer')),
              Text(
                context.tr('forLabel').toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFFF8A1F), // Orange/yellow
                  fontWeight: FontWeight.w900,
                  fontSize: AppFonts.s18,
                ),
              ),
              _HeaderTab(label: context.tr('ask')),
            ],
          ),
          const SizedBox(height: 18),

          // Two Columns Layout
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // OFFER COLUMN
              Expanded(
                child: Column(
                  children: [
                    _DropdownField(
                      label: widget.offerAirport.isEmpty
                          ? context.tr('destination')
                          : widget.offerAirport,
                      onTap: widget.onPickOfferAirport,
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: widget.flightNumberController.text.isEmpty
                          ? 'Route'
                          : widget.flightNumberController.text,
                      isRequired: true,
                      onTap: widget.onPickFlightNumber,
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: widget.offerDate.isEmpty
                          ? context.tr('date')
                          : widget.offerDate,
                      icon: Icons.calendar_today_outlined,
                      onTap: widget.onPickOfferDate,
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: widget.offerLo.isEmpty
                          ? 'Layover'
                          : 'Layover (${widget.offerLo.length})',
                      onTap: widget.onPickOfferLo,
                    ),
                    const SizedBox(height: 14),

                    // Expand/Collapse options button
                    _ExpandButton(
                      expanded: _offerExpanded,
                      onTap: () {
                        setState(() {
                          _offerExpanded = !_offerExpanded;
                        });
                      },
                    ),

                    if (_offerExpanded) ...[
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: widget.reportTime.isEmpty
                            ? 'Report time'
                            : widget.reportTime,
                        onTap: widget.onPickReportTime,
                      ),
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: widget.flyType.isEmpty
                            ? 'Flight type'
                            : widget.flyType,
                        onTap: widget.onPickFlyType,
                      ),
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: widget.legs.isEmpty
                            ? 'Legs'
                            : widget.legs,
                        onTap: widget.onPickLegs,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 14),

              // ASK COLUMN
              Expanded(
                child: Column(
                  children: [
                    _DropdownField(
                      label: widget.askAirport.isEmpty
                          ? context.tr('destination')
                          : widget.askAirport,
                      onTap: widget.onPickAskAirport,
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: 'Route',
                      isRequired: true,
                      onTap: () {
                        // Ask Route selection
                      },
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: 'Wanted trips',
                      onTap: widget.onPickAskLo,
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: 'Excluded trips',
                      onTap: () {
                        // Excluded trips selection
                      },
                    ),
                    const SizedBox(height: 10),
                    _DropdownField(
                      label: widget.askLo.isEmpty
                          ? 'Layover'
                          : 'Layover (${widget.askLo.length})',
                      onTap: widget.onPickAskLo,
                    ),
                    const SizedBox(height: 14),

                    // Expand/Collapse options button
                    _ExpandButton(
                      expanded: _askExpanded,
                      onTap: () {
                        setState(() {
                          _askExpanded = !_askExpanded;
                        });
                      },
                    ),

                    if (_askExpanded) ...[
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: widget.askDate.isEmpty
                            ? context.tr('date')
                            : widget.askDate,
                        icon: Icons.calendar_today_outlined,
                        onTap: widget.onPickAskDate,
                      ),
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: 'Report time',
                        onTap: widget.onPickReportTime,
                      ),
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: 'Flight type',
                        onTap: widget.onPickFlyType,
                      ),
                      const SizedBox(height: 10),
                      _DropdownField(
                        label: 'Legs',
                        onTap: widget.onPickLegs,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Bottom Action Buttons: Image +, Detail +, Willing to fly +
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _OutlineActionChip(
                  label: widget.imageLabel.isEmpty ? 'Image +' : widget.imageLabel,
                  onTap: widget.onPickImage,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OutlineActionChip(
                  label: widget.detailsController.text.isEmpty ? 'Detail +' : 'Detail (added)',
                  onTap: widget.onPickDetails,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OutlineActionChip(
                  label: 'Willing to fly +',
                  onTap: () {
                    // Willing to fly selection
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Submit & Cancel buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FD8), // Blue
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.isEditing ? context.tr('edit') : context.tr('publish'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30), // Red
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    context.tr('cancel'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderTab extends StatelessWidget {
  const _HeaderTab({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF2F6FD8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.onTap,
    this.isRequired = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool isRequired;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155), width: 1.2),
          color: const Color(0xFF0F172A).withValues(alpha: 0.4),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: isRequired
                      ? const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: Color(0xFFFF3B30),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
                      : null,
                ),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              icon ?? Icons.keyboard_arrow_down,
              color: Colors.white70,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({
    required this.expanded,
    required this.onTap,
  });

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF2F6FD8), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              expanded ? Icons.remove : Icons.add,
              color: const Color(0xFF2F6FD8),
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              expanded ? 'Less option' : 'More option',
              style: const TextStyle(
                color: Color(0xFF2F6FD8),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineActionChip extends StatelessWidget {
  const _OutlineActionChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white70,
        side: const BorderSide(color: Color(0xFF334155), width: 1.2),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
