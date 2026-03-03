import 'package:flutter/material.dart';
import 'report_screen.dart';

class UserProfileScreen extends StatelessWidget {
  final String userName;
  final VoidCallback onGoFlights;

  const UserProfileScreen({
    super.key,
    required this.userName,
    required this.onGoFlights,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3C5A86);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0.6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          children: [
            const CircleAvatar(radius: 46, backgroundColor: blue),
            const SizedBox(height: 14),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1B2A41),
              ),
            ),
            const SizedBox(height: 18),
            _infoRow("Name", userName),
            _infoRow("Phone", "+966538149384"),
            _infoRow("Gender", "Male"),
            _infoRow("Email", "info@gmail.com"),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _pillButton(
                    text: "Veiw Flights",
                    color: const Color(0xFF007BFF),
                    icon: Icons.flight,
                    onTap: () {
                      onGoFlights();
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _pillButton(
                    text: "Block User",
                    color: Colors.red,
                    icon: Icons.block,
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _pillButton(
                    text: "Report",
                    color: const Color(0xFFFF8C1A),
                    icon: Icons.report,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReportScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String k, String v) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              "$k : ",
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            Expanded(
              child: Text(
                v,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Divider(height: 1),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _pillButton({
    required String text,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: FittedBox(
          child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}