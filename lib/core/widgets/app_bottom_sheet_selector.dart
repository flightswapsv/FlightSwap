import 'package:flutter/material.dart';
import 'package:flight_swap/core/theme/app_fonts.dart';
import '../../../core/localization/app_localizations.dart';

class AppBottomSheetSelector<T> extends StatefulWidget {
  const AppBottomSheetSelector({
    super.key,
    required this.title,
    required this.items,
    required this.itemLabelBuilder,
    this.initialValue,
    this.initialValues,
    this.isMultiSelect = false,
  });

  final String title;
  final List<T> items;
  final String Function(T) itemLabelBuilder;
  final T? initialValue;
  final List<T>? initialValues;
  final bool isMultiSelect;

  static Future<T?> showSingle<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required String Function(T) itemLabelBuilder,
    T? initialValue,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151A22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: AppBottomSheetSelector<T>(
            title: title,
            items: items,
            itemLabelBuilder: itemLabelBuilder,
            initialValue: initialValue,
            isMultiSelect: false,
          ),
        ),
      ),
    );
  }

  static Future<List<T>?> showMulti<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required String Function(T) itemLabelBuilder,
    List<T>? initialValues,
  }) {
    return showModalBottomSheet<List<T>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151A22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: AppBottomSheetSelector<T>(
            title: title,
            items: items,
            itemLabelBuilder: itemLabelBuilder,
            initialValues: initialValues,
            isMultiSelect: true,
          ),
        ),
      ),
    );
  }

  @override
  State<AppBottomSheetSelector<T>> createState() => _AppBottomSheetSelectorState<T>();
}

class _AppBottomSheetSelectorState<T> extends State<AppBottomSheetSelector<T>> {
  final TextEditingController _searchController = TextEditingController();
  List<T> _filteredItems = [];
  T? _selectedValue;
  List<T> _selectedValues = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _selectedValue = widget.initialValue;
    _selectedValues = widget.initialValues != null ? List.from(widget.initialValues!) : [];
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = widget.items.where((item) {
        return widget.itemLabelBuilder(item).toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 24),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: context.tr('search') == 'search' ? 'Search' : context.tr('search'),
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              suffixIcon: _searchController.text.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: InkWell(
                        onTap: () {
                          _searchController.clear();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              color: Color(0xFF3B78E7),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF3A3D46).withValues(alpha: 0.5),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: _filteredItems.isEmpty
              ? const Center(
                  child: Text(
                    'No results found',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _filteredItems.length,
                  separatorBuilder: (context, index) => const Divider(
                    color: Colors.white10,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final item = _filteredItems[index];
                    final label = widget.itemLabelBuilder(item);

                    if (widget.isMultiSelect) {
                      final isSelected = _selectedValues.contains(item);
                      return ListTile(
                        title: Text(
                          label,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: Icon(
                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                          color: isSelected ? Colors.white : Colors.white54,
                        ),
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedValues.remove(item);
                            } else {
                              _selectedValues.add(item);
                            }
                          });
                        },
                      );
                    } else {
                      final isSelected = item == _selectedValue;
                      return ListTile(
                        title: Text(
                          label,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: isSelected ? Colors.white : Colors.white54,
                        ),
                        onTap: () {
                          setState(() {
                            _selectedValue = item;
                          });
                          Navigator.pop(context, item);
                        },
                      );
                    }
                  },
                ),
        ),
        if (widget.isMultiSelect)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedValues.clear();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF4B4B),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Clear all', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, _selectedValues);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B78E7),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Submit', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
