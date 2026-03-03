import 'package:flutter/material.dart';

class ReportChips extends StatelessWidget {
  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;

  const ReportChips({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const deep = Color(0xFF1B2A41);
    const line = Color(0xFF2B4EA1);

    return Row(
      children: values.map((v) {
        final isSel = v == selected;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: ChoiceChip(
            label: Text(
              v,
              style: TextStyle(
                color: isSel ? Colors.white : deep,
                fontWeight: FontWeight.w700,
              ),
            ),
            selected: isSel,
            selectedColor: deep,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            side: const BorderSide(color: line),
            onSelected: (_) => onChanged(v),
          ),
        );
      }).toList(),
    );
  }
}