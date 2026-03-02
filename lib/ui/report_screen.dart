import 'package:flutter/material.dart';
import '../widgets/primary_button.dart';
import '../widgets/report_chips.dart';
import '../widgets/outlined_text_area.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _ctrl = TextEditingController();
  String _reason = "Spam";

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const deep = Color(0xFF1B2A41);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deep),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          children: [
            OutlinedTextArea(
              controller: _ctrl,
              hint: "Write Text",
              height: 160,
            ),
            const SizedBox(height: 14),
            ReportChips(
              values: const ["Spam", "Bad language", "Dis respect"],
              selected: _reason,
              onChanged: (v) => setState(() => _reason = v),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              text: "Send report",
              onTap: () {
                // TODO: integrate API
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Report sent: $_reason")),
                );
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              text: "Cancel",
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}