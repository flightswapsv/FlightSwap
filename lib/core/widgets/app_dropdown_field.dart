import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crew_swap/core/theme/app_fonts.dart';
import '../theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';

class AppDropdownField extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.hintText,
    required this.items,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String hintText;
  final List<String> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: enabled
          ? () async {
              final result = await showDialog<String>(
                context: context,
                barrierDismissible: true,
                barrierColor: Colors.transparent,
                builder: (context) => _SearchableListDialog(
                  title: hintText,
                  items: items,
                  initialValue: value,
                ),
              );
              if (result != null) {
                onChanged(result);
              }
            }
          : null,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isDark 
              ? const Color(0xFF0F172A).withValues(alpha: 0.4) 
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : AppColors.lightFieldBorder,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? hintText,
                style: TextStyle(
                  color: value == null
                      ? (isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280))
                      : (isDark ? Colors.white : Colors.black),
                  fontSize: AppFonts.s15,
                ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white70 : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchableListDialog extends StatefulWidget {
  const _SearchableListDialog({
    required this.title,
    required this.items,
    this.initialValue,
  });

  final String title;
  final List<String> items;
  final String? initialValue;

  @override
  State<_SearchableListDialog> createState() => _SearchableListDialogState();
}

class _SearchableListDialogState extends State<_SearchableListDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryOrWhite = isDark ? Colors.white : AppColors.primary;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4.6, sigmaY: 4.6),
              child: Container(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.34)
                    : Colors.white.withValues(alpha: 0.62),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 300,
              height: 450,
              margin: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151A22) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryOrWhite, width: 1.5),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            color: primaryOrWhite,
                            fontSize: AppFonts.s18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: primaryOrWhite),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                      decoration: InputDecoration(
                        hintText: context.tr('search'),
                        hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                        prefixIcon: Icon(Icons.search, color: primaryOrWhite),
                        filled: true,
                        fillColor: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _filteredItems.isEmpty
                        ? Center(
                            child: Text(
                              context.tr('noResults'),
                              style: const TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _filteredItems.length,
                            separatorBuilder: (context, index) => Divider(
                              color: isDark ? Colors.white10 : Colors.black12,
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                            ),
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              final isSelected = item == widget.initialValue;
                              return ListTile(
                                title: Text(
                                  item,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                                trailing: isSelected
                                    ? Icon(Icons.check, color: AppColors.primary)
                                    : null,
                                onTap: () => Navigator.pop(context, item),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
