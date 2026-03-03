import 'package:flutter/material.dart';
import 'package:future/ui/profile_screen.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/search_field.dart';
import '../widgets/flight_list_item.dart';
import 'communications_screen.dart';
import 'home_screen.dart';
import 'more_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  const ConfirmationScreen({super.key});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  int bottomIndex = 3;

  // 0 = Sent , 1 = Recive
  int tabIndex = 1;

  final searchCtrl = TextEditingController();

  int? expandedIndex;

  int? selectedTop;
  int? selectedBottom;

  final List<FlightItemData> flights = List.generate(6, (i) {
    return FlightItemData(
      flightNo: "SV1001",
      from: "DXB",
      to: "JFK",
      dateLabel: "29.Mar",
      showCo: i.isOdd,
      isNight: true,
      takeoffTime: "19:50 PM",
      durationLabel: "3d 5h",
      typeLabel: "International",
      details: "test " * 28,
    );
  });

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  void _toggleExpand(int index) {
    setState(() => expandedIndex = expandedIndex == index ? null : index);
  }

  void _selectForSwap(int i) {
    setState(() {
      if (selectedTop == null || selectedTop == i) {
        selectedTop = (selectedTop == i) ? null : i;
        if (selectedBottom == i) selectedBottom = null;
        return;
      }

      if (selectedBottom == null || selectedBottom == i) {
        selectedBottom = (selectedBottom == i) ? null : i;
        return;
      }

      selectedBottom = i;
    });
  }

  bool get _canSwap => selectedTop != null && selectedBottom != null;

  @override
  Widget build(BuildContext context) {
    final appBarColor = Theme.of(context).colorScheme.primary;
    const line = Color(0xFF2B4EA1);
    const deep = Color(0xFF1B2A41);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        centerTitle: true,
        title: Text(
          "Confirmation",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
        child: Column(
          children: [
            SegmentedTabs(
              tabs: const ["Sent", "Recive"],
              selectedIndex: tabIndex,
              onChanged: (i) {
                setState(() {
                  tabIndex = i;
                  expandedIndex = null;
                  selectedTop = null;
                  selectedBottom = null;
                });
              },
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(child: SearchField(controller: searchCtrl, hint: "Search")),
                const SizedBox(width: 10),
                _iconBox(Icons.search, line, () {}),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: flights.length,
                    itemBuilder: (context, i) {
                      final isSelected = i == selectedTop || i == selectedBottom;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFE6E6E6) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _selectForSwap(i),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: _rowHeader(
                                  data: flights[i],
                                  rightIcon: _statusIcon(i),
                                  onToggle: () => _toggleExpand(i),
                                  expanded: expandedIndex == i,
                                ),
                              ),
                              const Divider(height: 1, color: line),

                              AnimatedCrossFade(
                                duration: const Duration(milliseconds: 200),
                                crossFadeState: expandedIndex == i
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                                firstChild: const SizedBox.shrink(),
                                secondChild: Padding(
                                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                                  child: _detailsBlock(flights[i]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  if (_canSwap)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 76,
                      child: Column(
                        children: [
                          const Icon(Icons.swap_vert, size: 32, color: Colors.grey),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: appBarColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Swap done (UI فقط)")),
                                );
                                setState(() {
                                  selectedTop = null;
                                  selectedBottom = null;
                                });
                              },
                              child: const Text("Swap", style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: AppBottomNav(
        currentIndex: bottomIndex,
        onTap: (i) {
          if (i == bottomIndex) return;

          if (i == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
            return;
          }

          if (i == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
            return;
          }

          if (i == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CommunicationsScreen()),
            );
            return;
          }

          if (i == 3) {
            // أنت بالفعل في Confirmation
            setState(() => bottomIndex = 3);
            return;
          }

          if (i == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MoreScreen()),
            );
            return;
          }
        },
      ),
    );
  }

  Widget _iconBox(IconData icon, Color border, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.grey),
      ),
    );
  }

  Widget _statusIcon(int i) {
    final mod = i % 5;
    Color c;
    if (mod == 0) c = Colors.grey;
    else if (mod == 1) c = Colors.orange;
    else if (mod == 2 || mod == 3) c = Colors.green;
    else c = Colors.red;

    return Icon(Icons.check_circle, color: c, size: 20);
  }

  Widget _rowHeader({
    required FlightItemData data,
    required Widget rightIcon,
    required VoidCallback onToggle,
    required bool expanded,
  }) {
    const line = Color(0xFF2B4EA1);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(data.flightNo, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
          const SizedBox(width: 10),
          Text("${data.from} → ${data.to}", style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
          const SizedBox(width: 10),
          Text(data.dateLabel, style: const TextStyle(color: line, fontWeight: FontWeight.w800)),
          const Spacer(),
          rightIcon,
          const SizedBox(width: 6),
          InkWell(
            onTap: onToggle,
            child: Icon(expanded ? Icons.expand_less : Icons.expand_more, color: line),
          ),
        ],
      ),
    );
  }

  Widget _detailsBlock(FlightItemData data) {
    const deep = Color(0xFF1B2A41);
    const line = Color(0xFF2B4EA1);

    Widget smallBox(Widget child) {
      return Container(
        width: 38,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: child,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.flight_takeoff, size: 18, color: Colors.grey),
            const SizedBox(width: 6),
            Text(data.takeoffTime, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            const Icon(Icons.access_time, size: 18, color: Colors.grey),
            const SizedBox(width: 6),
            Text("Re : ${data.durationLabel}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            Text(data.typeLabel, style: const TextStyle(color: deep, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        const Text("Details :", style: TextStyle(color: deep, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(data.details, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 10),
        Row(
          children: [
            smallBox(const Icon(Icons.access_time, size: 18, color: line)),
            const SizedBox(width: 8),
            smallBox(const Text("3", style: TextStyle(color: line, fontWeight: FontWeight.w900))),
            const SizedBox(width: 8),
            smallBox(const Icon(Icons.chat_bubble_outline, size: 18, color: line)),
            const Spacer(),
            const Icon(Icons.expand_less, color: line),
          ],
        )
      ],
    );
  }
}