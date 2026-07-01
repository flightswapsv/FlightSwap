import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class ComposerSection extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final divider = isDark ? Colors.white24 : Colors.black26;
    return Column(
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FieldChip(
              width: 156,
              label: flightNumberController.text.isEmpty
                  ? context.tr('flightNumber')
                  : flightNumberController.text,
              onTap: onPickFlightNumber,
              trailingPlus: flightNumberController.text.isEmpty,
            ),
            FieldChip(
              width: 66,
              label: legs.isEmpty ? context.tr('legs') : legs,
              onTap: onPickLegs,
            ),
            FieldChip(
              width: 92,
              label: flyType.isEmpty ? context.tr('flyType') : flyType,
              onTap: onPickFlyType,
              withChevron: true,
            ),
            FieldChip(
              width: 138,
              label: reportTime.isEmpty
                  ? context.tr('reportTime')
                  : context.tr('reportTimeValue', {'time': reportTime}),
              onTap: onPickReportTime,
              withChevron: true,
              isRequired: reportTime.isEmpty,
            ),
            FieldChip(
              width: 104,
              label: imageLabel.isEmpty ? context.tr('image') : imageLabel,
              onTap: onPickImage,
              trailingPlus: imageLabel.isEmpty,
            ),
            FieldChip(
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
            ActionPill(context.tr('offer')),
            ActionPill(context.tr('ask')),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FieldChip(
              width: 108,
              label: offerAirport.isEmpty ? context.tr('destination') : offerAirport,
              onTap: onPickOfferAirport,
              withChevron: true,
              isRequired: offerAirport.isEmpty,
            ),
            Text(
              context.tr('forLabel'),
              style: const TextStyle(
                color: Color(0xFFFF8A1F),
                fontWeight: FontWeight.w700,
                fontSize: AppFonts.s28 / 2,
              ),
            ),
            FieldChip(
              width: 108,
              label: askAirport.isEmpty ? context.tr('destination') : askAirport,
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
            FieldChip(
              width: 100,
              label: offerDate.isEmpty ? context.tr('date') : offerDate,
              onTap: onPickOfferDate,
              leading: Icons.calendar_month_outlined,
              isRequired: offerDate.isEmpty,
            ),
            FieldChip(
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
            FieldChip(
              width: 76,
              label: offerLo.isEmpty
                  ? context.tr('lo')
                  : '${context.tr('lo')} ${offerLo.length}',
              onTap: onPickOfferLo,
              trailingPlus: offerLo.isEmpty,
              withChevron: offerLo.isNotEmpty,
            ),
            FieldChip(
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
                isEditing ? context.tr('edit') : context.tr('publish'),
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

class FieldChip extends StatelessWidget {
  const FieldChip({
    super.key,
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
              Icon(leading, size: 18, color: isDark ? Colors.white : AppColors.primary),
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
                style: TextStyle(color: labelColor, fontSize: AppFonts.s13),
              ),
            ),
            if (trailingPlus)
              Icon(Icons.add, size: 18, color: isDark ? Colors.white : AppColors.primary),
            if (withChevron)
              Icon(Icons.keyboard_arrow_down, size: 18, color: isDark ? Colors.white : AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class ActionPill extends StatelessWidget {
  const ActionPill(this.label, {super.key});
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
