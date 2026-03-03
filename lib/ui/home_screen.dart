import 'dart:async';
import 'package:flutter/material.dart';
import 'package:future/ui/confirmation_screen.dart';
import 'package:future/ui/profile_screen.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/flight_list_item.dart';
import '../widgets/banner_toast.dart';
import 'communications_screen.dart';
import 'more_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int bottomIndex = 1;
  int tabIndex = 1;

  int? expandedIndex;

  bool showAddTrip = false;

  bool bannerVisible = false;
  String bannerText = "";
  Color bannerColor = Colors.green;
  Timer? _bannerTimer;

  final searchCtrl = TextEditingController();

  final crewFlightCtrl = TextEditingController();
  final destinationCtrl = TextEditingController();
  String crewType = "International";

  final addFlightCtrl = TextEditingController();
  final addFromCtrl = TextEditingController();
  final addToCtrl = TextEditingController();
  final addDetailsCtrl = TextEditingController();
  String addType = "International";
  int addDays = 3;

  final List<FlightItemData> flights = List.generate(6, (i) {
    return FlightItemData(
      flightNo: "SV1001",
      from: "DXB",
      to: "JFK",
      dateLabel: "29.Mar",
      showCo: i != 0,
      isNight: i < 3,
      takeoffTime: "19:50 PM",
      durationLabel: "3d 5h",
      typeLabel: "International",
      details: "test " * 30,
    );
  });

  void _toggleExpand(int index) {
    setState(() {
      expandedIndex = (expandedIndex == index) ? null : index;
    });
  }

  void _showBanner(String text, Color color) {
    _bannerTimer?.cancel();
    setState(() {
      bannerText = text;
      bannerColor = color;
      bannerVisible = true;
    });
    _bannerTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => bannerVisible = false);
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    searchCtrl.dispose();
    crewFlightCtrl.dispose();
    destinationCtrl.dispose();
    addFlightCtrl.dispose();
    addFromCtrl.dispose();
    addToCtrl.dispose();
    addDetailsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBarColor = Theme.of(context).colorScheme.primary;
    const deep = Color(0xFF1B2A41);
    const line = Color(0xFF2B4EA1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        centerTitle: true,
        title: const Text("Flight Schedule", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: Column(
              children: [
                SegmentedTabs(
                  tabs: const ["My trips", "Brows", "Crew"],
                  selectedIndex: tabIndex,
                  onChanged: (i) {
                    setState(() {
                      tabIndex = i;
                      expandedIndex = null;
                      showAddTrip = false;
                    });
                  },
                ),
                const SizedBox(height: 12),

                if (tabIndex == 0) _myTripsControls(deep),
                if (tabIndex == 1) _browseControls(line),
                if (tabIndex == 2) _crewControls(deep, line),

                const SizedBox(height: 10),

                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: (tabIndex == 0 && showAddTrip)
                        ? _addTripForm(deep, line)
                        : _flightList(),
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 76,
            child: BannerToast(
              text: bannerText,
              color: bannerColor,
              visible: bannerVisible,
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: bottomIndex,
        onTap: (i) {
          if (i == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          } else if (i == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CommunicationsScreen(),
              ),
            );
          } else if (i == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ConfirmationScreen(),
              ),
            );
          } else if (i == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MoreScreen()),
            );
            return;
          } else {
            setState(() => bottomIndex = i);
          }
        },
      ),
    );
  }

  Widget _browseControls(Color line) {
    return Row(
      children: [
        _squareIcon(Icons.tune, const Color(0xFF1B2A41)),
        const SizedBox(width: 10),
        Expanded(
          child: _outlinedField(controller: searchCtrl, hint: "Flight number"),
        ),
        const SizedBox(width: 10),
        _squareIcon(Icons.search, line),
      ],
    );
  }

  Widget _myTripsControls(Color deep) {
    return Column(
      children: [
        Row(
          children: [
            _squareIcon(Icons.tune, deep),
            const SizedBox(width: 10),
            Expanded(
              child: _outlinedField(controller: searchCtrl, hint: "Flight number"),
            ),
            const SizedBox(width: 10),
            _squareIcon(Icons.search, const Color(0xFF2B4EA1)),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: deep,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: () => setState(() => showAddTrip = true),
            icon: const Icon(Icons.add),
            label: const Text("New trip", style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _crewControls(Color deep, Color line) {
    return Column(
      children: [
        Row(
          children: [
            _squareIcon(Icons.tune, deep),
            const SizedBox(width: 10),
            Expanded(child: _outlinedField(controller: crewFlightCtrl, hint: "Flight number")),
            const SizedBox(width: 10),
            Expanded(child: _outlinedButton("Date", icon: Icons.calendar_month)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _outlinedButton("Take off", icon: Icons.access_time)),
            const SizedBox(width: 10),
            Expanded(child: _outlinedField(controller: destinationCtrl, hint: "Destination")),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _outlinedDropdown(
                value: crewType,
                items: const ["International", "Domestic"],
                onChanged: (v) => setState(() => crewType = v),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: deep,
                  foregroundColor: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {},
                child: const Text("Confirm", style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            )
          ],
        ),
      ],
    );
  }

  Widget _flightList() {
    return ListView.builder(
      key: const ValueKey("list"),
      itemCount: flights.length,
      itemBuilder: (context, i) {
        final isMyTrips = tabIndex == 0;
        return FlightListItem(
          data: flights[i],
          expanded: expandedIndex == i,
          onToggle: () => _toggleExpand(i),
          showDelete: isMyTrips && expandedIndex == i,
          onDelete: () {
            setState(() {
              flights.removeAt(i);
              expandedIndex = null;
            });
            _showBanner("Your flight were Deleted", Colors.red);
          },
        );
      },
    );
  }

  Widget _addTripForm(Color deep, Color line) {
    return SingleChildScrollView(
      key: const ValueKey("addForm"),
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text("Add a new trip", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1B2A41))),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _outlinedField(controller: addFlightCtrl, hint: "Flight number")),
              const SizedBox(width: 10),
              Expanded(
                child: _outlinedDropdown(
                  value: addType,
                  items: const ["International", "Domestic"],
                  onChanged: (v) => setState(() => addType = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _outlinedButton("Date", icon: Icons.calendar_month)),
              const SizedBox(width: 10),
              Expanded(child: _outlinedButton("Take off", icon: Icons.access_time)),
              const SizedBox(width: 10),
              Expanded(
                child: _daysCounter(line),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _outlinedField(controller: addFromCtrl, hint: "From")),
              const SizedBox(width: 10),
              const Text("→", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.grey)),
              const SizedBox(width: 10),
              Expanded(child: _outlinedField(controller: addToCtrl, hint: "To")),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: addDetailsCtrl,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: "Details",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: line, width: 1.4)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: deep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                setState(() => showAddTrip = false);
                _showBanner("Your flight were published", Colors.green);
              },
              child: const Text("Publish trip", style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: deep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => setState(() => showAddTrip = false),
              child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _squareIcon(IconData icon, Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFF1B2A41),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }

  Widget _outlinedField({required TextEditingController controller, required String hint}) {
    const line = Color(0xFF2B4EA1);
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: line, width: 1.4)),
        ),
      ),
    );
  }

  Widget _outlinedButton(String text, {required IconData icon}) {
    const line = Color(0xFF2B4EA1);
    return SizedBox(
      height: 42,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {},
        icon: Icon(icon, color: Colors.grey),
        label: Text(text, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _outlinedDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    const line = Color(0xFF2B4EA1);
    return SizedBox(
      height: 42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Colors.grey))))
                  .toList(),
              onChanged: (v) => onChanged(v ?? value),
            ),
          ),
        ),
      ),
    );
  }

  Widget _daysCounter(Color line) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const Icon(Icons.timelapse, color: Colors.grey),
          IconButton(
            onPressed: () => setState(() => addDays = (addDays > 0) ? addDays - 1 : 0),
            icon: const Icon(Icons.remove, color: Colors.grey),
          ),
          Text("$addDays", style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.grey)),
          IconButton(
            onPressed: () => setState(() => addDays += 1),
            icon: const Icon(Icons.add, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}