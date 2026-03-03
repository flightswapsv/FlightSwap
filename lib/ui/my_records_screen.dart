import 'package:flutter/material.dart';
import 'my_record_details_screen.dart';

class MyRecordsScreen extends StatelessWidget {
  const MyRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Color(0xFF2B4EA1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0.6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B2A41)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Records",
          style: TextStyle(color: Color(0xFF1B2A41), fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: ListView.separated(
          itemCount: 6,
          separatorBuilder: (_, __) => const Divider(height: 1, color: line),
          itemBuilder: (context, i) {
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyRecordDetailsScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    const SizedBox(width: 6),
                    const Text("SV1001", style: TextStyle(color: line, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    const Icon(Icons.swap_horiz, color: line),
                    const Spacer(),
                    const Text("SV1991", style: TextStyle(color: line, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 18),
                    const Icon(Icons.arrow_forward, color: line),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}