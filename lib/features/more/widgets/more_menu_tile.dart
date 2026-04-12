import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';

import '../shared/more_ui.dart';

class MoreMenuTile extends StatelessWidget {
  const MoreMenuTile({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: MoreUi.divider(context))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: MoreUi.text(context),
                  fontSize: AppFonts.s15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: MoreUi.text(context), size: 34),
          ],
        ),
      ),
    );
  }
}
