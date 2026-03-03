import 'package:flutter/material.dart';

class MyRecordDetailsScreen extends StatelessWidget {
  const MyRecordDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Color(0xFF2B4EA1);
    const deep = Color(0xFF1B2A41);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0.6,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deep),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Swap date : 2025-11-10",
              style: TextStyle(color: deep, fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 10),

            _flightHeader(
              flightNo: "SV1001",
              route: "DXB → JFK",
              date: "29.Mar",
              showCo: true,
              night: true,
            ),
            const SizedBox(height: 8),
            _metaRow(),
            const SizedBox(height: 10),
            Container(height: 1, color: line),

            const SizedBox(height: 18),
            const Center(child: Icon(Icons.swap_vert, size: 34, color: Colors.grey)),
            const SizedBox(height: 18),

            const Text("Khaled Mohammed", style: TextStyle(color: deep, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 8),

            _flightHeader(
              flightNo: "SV1001",
              route: "DXB → JFK",
              date: "29.Mar",
              showCo: false,
              night: true,
            ),
            const SizedBox(height: 8),
            _metaRow(showChat: true),

            const SizedBox(height: 10),
            Container(height: 1, color: line),
          ],
        ),
      ),
    );
  }

  Widget _flightHeader({
    required String flightNo,
    required String route,
    required String date,
    required bool showCo,
    required bool night,
  }) {
    const line = Color(0xFF2B4EA1);

    return Row(
      children: [
        Text(flightNo, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
        const SizedBox(width: 10),
        Text(route, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
        const SizedBox(width: 10),
        Text(date, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
        const Spacer(),
        if (showCo) const Text("CO", style: TextStyle(color: line, fontWeight: FontWeight.w800)),
        const SizedBox(width: 8),
        Icon(night ? Icons.nightlight_round : Icons.wb_sunny, color: Colors.grey),
      ],
    );
  }

  Widget _metaRow({bool showChat = false}) {
    const deep = Color(0xFF1B2A41);
    const line = Color(0xFF2B4EA1);

    Widget box(Widget child) => Container(
      width: 40,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );

    return Row(
      children: [
        const Icon(Icons.flight_takeoff, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        const Text("19:50 PM", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w700)),
        const SizedBox(width: 12),
        const Icon(Icons.access_time, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        const Text("Re : 3d 5h", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w700)),
        const SizedBox(width: 12),
        const Text("International", style: TextStyle(color: deep, fontWeight: FontWeight.w800)),
        const Spacer(),
        box(const Icon(Icons.access_time, size: 18, color: line)),
        const SizedBox(width: 8),
        box(const Text("3", style: TextStyle(color: line, fontWeight: FontWeight.w900))),
        if (showChat) ...[
          const SizedBox(width: 8),
          box(const Icon(Icons.chat_bubble_outline, size: 18, color: line)),
        ],
      ],
    );
  }
}