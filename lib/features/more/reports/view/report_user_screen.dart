import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../data/repositories/reports_repository.dart';

class ReportUserScreen extends StatefulWidget {
  const ReportUserScreen({super.key, this.user});

  final UserModel? user;

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  final TextEditingController _controller = TextEditingController();
  String _selectedReason = 'spam';
  bool _submitting = false;

  late final ReportsRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = ReportsRepository(context.read<AuthRepository>());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = widget.user;
    if (user == null || user.id == 0 || _submitting) return;

    setState(() => _submitting = true);

    try {
      await _repository.submitReport(
        reportedUserId: user.id,
        reason: _selectedReason,
        details: _controller.text.trim(),
      );
      if (!mounted) return;

      showAppSuccessSnackBar(context, context.tr('reportWasSent'));
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showAppErrorSnackBar(
        context,
        errorMessageFrom(e, fallback: context.tr('couldNotSendReport')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : AppColors.primary;
    final fieldColor = isDark
        ? const Color(0xFF1B3C74)
        : const Color(0xFF5F91D8);

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF111111)
            : const Color(0xFFF3F3F3),
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_ios_new, color: titleColor, size: 18),
        ),
        centerTitle: true,
        title: Text(context.tr('report'), style: TextStyle(color: titleColor)),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(28, 120, 28, 20),
        child: Column(
          children: [
            if (widget.user != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  context.tr('reportingUser', {'name': widget.user!.fullName}),
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Container(
              height: 168,
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF4A5A83)
                      : const Color(0xFF4D596C),
                ),
              ),
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                style: const TextStyle(color: Colors.white, fontSize: AppFonts.s16),
                decoration: InputDecoration(
                  hintText: context.tr('writeDetails'),
                  hintStyle: const TextStyle(
                    color: Color(0xFFD4D9E2),
                    fontWeight: FontWeight.w600,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ReasonChip(
                    label: context.tr('spam'),
                    selected: _selectedReason == 'spam',
                    onTap: () => setState(() => _selectedReason = 'spam'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ReasonChip(
                    label: context.tr('badLanguage'),
                    selected: _selectedReason == 'bad_language',
                    onTap: () =>
                        setState(() => _selectedReason = 'bad_language'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ReasonChip(
                    label: context.tr('disrespect'),
                    selected: _selectedReason == 'dis_respect',
                    onTap: () =>
                        setState(() => _selectedReason = 'dis_respect'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _PrimaryButton(
              text: _submitting
                  ? context.tr('sending')
                  : context.tr('sendReport'),
              onTap: _submitting ? () {} : _submit,
            ),
            const SizedBox(height: 14),
            _PrimaryButton(
              text: context.tr('cancel'),
              onTap: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppColors.primary : Colors.white,
        foregroundColor: selected ? Colors.white : const Color(0xFF42464E),
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      ),
      child: FittedBox(
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 30,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
