import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_fonts.dart';

class ComposerSection extends StatefulWidget {
  const ComposerSection({
    super.key,
    required this.isDark,
    required this.flightNumberController,
    required this.detailsController,
    required this.legs,
    required this.flyType,
    required this.reportTime,
    required this.imageLabel,
    required this.offerAirport,
    required this.askAirport,
    required this.offerDate,
    required this.askDate,
    required this.offerLo,
    required this.askLo,
    required this.onPickFlightNumber,
    required this.onPickLegs,
    required this.onPickFlyType,
    required this.onPickReportTime,
    required this.onPickImage,
    required this.onPickDetails,
    required this.onPickOfferAirport,
    required this.onPickAskAirport,
    required this.onPickOfferDate,
    required this.onPickAskDate,
    required this.onPickOfferLo,
    required this.onPickAskLo,
    required this.onCancel,
    required this.onSubmit,
    this.isEditing = false,
  });

  final bool isDark;
  final bool isEditing;
  final TextEditingController flightNumberController;
  final TextEditingController detailsController;
  final String legs;
  final String flyType;
  final String reportTime;
  final String imageLabel;
  final String offerAirport;
  final String askAirport;
  final String offerDate;
  final String askDate;
  final List<String> offerLo;
  final List<String> askLo;

  final VoidCallback onPickFlightNumber;
  final ValueChanged<String> onPickLegs;
  final ValueChanged<String> onPickFlyType;
  final ValueChanged<String> onPickReportTime;
  final VoidCallback onPickImage;
  final VoidCallback onPickDetails;
  final ValueChanged<String> onPickOfferAirport;
  final ValueChanged<String> onPickAskAirport;
  final ValueChanged<String> onPickOfferDate;
  final ValueChanged<String> onPickAskDate;
  final ValueChanged<List<String>> onPickOfferLo;
  final ValueChanged<List<String>> onPickAskLo;
  final VoidCallback onCancel;
  final VoidCallback? onSubmit;

  @override
  State<ComposerSection> createState() => _ComposerSectionState();
}

class _ComposerSectionState extends State<ComposerSection> {
  bool _offerExpanded = false;
  bool _askExpanded = false;

  // Track selected types: 'Flight', 'Day off', 'Standby', 'Vacation'
  late String _offerType;
  late String _askType;

  @override
  void initState() {
    super.initState();
    _offerType = _determineType(widget.offerAirport, widget.flyType);
    _askType = _determineType(widget.askAirport, '');
  }

  String _determineType(String airport, String flyType) {
    if (airport.toLowerCase().contains('day') || flyType.toLowerCase().contains('day')) {
      return 'Day off';
    }
    if (airport.toLowerCase().contains('standby') || airport.toLowerCase().contains('sb')) {
      return 'Standby';
    }
    if (airport.toLowerCase().contains('vacation') || airport.toLowerCase().contains('september') || airport.toLowerCase().contains('october')) {
      return 'Vacation';
    }
    return 'Flight';
  }

  void _changeOfferType(String type) {
    setState(() {
      _offerType = type;
    });
    if (type == 'Day off') {
      widget.onPickOfferAirport('Dayoff');
      widget.onPickFlyType('Dayoff');
      widget.onPickLegs('0');
      widget.onPickReportTime('00:00');
    } else if (type == 'Standby') {
      widget.onPickOfferAirport('Standby');
      widget.onPickFlyType('Standby');
      widget.onPickLegs('0');
      widget.onPickReportTime('00:00');
    } else if (type == 'Vacation') {
      widget.onPickOfferAirport('Vacation');
      widget.onPickFlyType('Vacation');
      widget.onPickLegs('0');
      widget.onPickReportTime('00:00');
    } else {
      widget.onPickOfferAirport('');
      widget.onPickFlyType('');
      widget.onPickLegs('');
      widget.onPickReportTime('');
    }
  }

  void _changeAskType(String type) {
    setState(() {
      _askType = type;
    });
    if (type == 'Day off') {
      widget.onPickAskAirport('Dayoff');
    } else if (type == 'Standby') {
      widget.onPickAskAirport('Standby');
    } else if (type == 'Vacation') {
      widget.onPickAskAirport('Vacation');
    } else {
      widget.onPickAskAirport('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF050B18).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1D3557), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TypeSelectorButton(
                label: 'Offer: $_offerType',
                onTap: () => _showTypePicker(context, true),
              ),
              const Text(
                'FOR',
                style: TextStyle(
                  color: Color(0xFFFF8A1F), 
                  fontWeight: FontWeight.w900,
                  fontSize: AppFonts.s16,
                ),
              ),
              _TypeSelectorButton(
                label: 'Ask: $_askType',
                onTap: () => _showTypePicker(context, false),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Offer Column
              Expanded(
                child: Column(
                  children: _buildOfferFields(),
                ),
              ),

              const SizedBox(width: 14),

              // Ask Column
              Expanded(
                child: Column(
                  children: _buildAskFields(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Action Chips Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _OutlineActionChip(
                  label: widget.imageLabel.isEmpty ? 'Image +' : widget.imageLabel,
                  onTap: widget.onPickImage,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OutlineActionChip(
                  label: widget.detailsController.text.isEmpty ? 'Detail +' : 'Detail (added)',
                  onTap: widget.onPickDetails,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OutlineActionChip(
                  label: 'Willing to fly +',
                  onTap: () => _showWillingToFlyPicker(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Submit / Cancel
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6FD8), 
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.isEditing ? context.tr('edit') : context.tr('publish'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B30), 
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    context.tr('cancel'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildOfferFields() {
    if (_offerType == 'Day off') {
      return [
        _DropdownField(
          label: widget.offerDate.isEmpty ? 'Select days' : widget.offerDate,
          icon: Icons.calendar_today_outlined,
          onTap: () => _showSelectDaysPicker(context, true),
        ),
      ];
    }
    if (_offerType == 'Standby') {
      return [
        _DropdownField(
          label: widget.offerDate.isEmpty ? 'Select months' : widget.offerDate,
          onTap: () => _showSelectMonthsPicker(context, true),
        ),
      ];
    }
    if (_offerType == 'Vacation') {
      return [
        _DropdownField(
          label: widget.offerDate.isEmpty ? 'Choose months' : widget.offerDate,
          onTap: () => _showChooseMonthsPicker(context, true),
        ),
      ];
    }

    // Default: Flight
    return [
      _DropdownField(
        label: widget.offerAirport.isEmpty || widget.offerAirport == 'Flight' ? 'Destination' : widget.offerAirport,
        onTap: () => _showDestinationPicker(context, true),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.offerLo.isEmpty ? 'Route' : widget.offerLo.first,
        onTap: () => _showRoutePicker(context, true),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.offerDate.isEmpty ? 'Date' : widget.offerDate,
        icon: Icons.calendar_today_outlined,
        onTap: () => _showDatePicker(context, true),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.offerLo.isEmpty ? 'Layover' : 'Layover (${widget.offerLo.length})',
        onTap: () => _showLayoverPicker(context, true),
      ),
      const SizedBox(height: 14),
      _ExpandButton(
        expanded: _offerExpanded,
        onTap: () => setState(() => _offerExpanded = !_offerExpanded),
      ),
      if (_offerExpanded) ...[
        const SizedBox(height: 10),
        _DropdownField(
          label: widget.reportTime.isEmpty ? 'Report time' : widget.reportTime,
          onTap: () => _showTimePicker(context, 'Report time', (val) => widget.onPickReportTime(val)),
        ),
        const SizedBox(height: 10),
        _DropdownField(
          label: widget.flyType.isEmpty ? 'Flight type' : widget.flyType,
          onTap: () => _showListPicker(context, 'Flight type', ['CO', 'PE', 'DOM'], (val) => widget.onPickFlyType(val)),
        ),
        const SizedBox(height: 10),
        _DropdownField(
          label: widget.legs.isEmpty ? 'Legs' : widget.legs,
          onTap: () => _showListPicker(context, 'Legs', ['1', '2', '3', '4'], (val) => widget.onPickLegs(val)),
        ),
      ],
    ];
  }

  List<Widget> _buildAskFields() {
    if (_askType == 'Day off') {
      return [
        _DropdownField(
          label: widget.askDate.isEmpty ? 'Select days' : widget.askDate,
          icon: Icons.calendar_today_outlined,
          onTap: () => _showSelectDaysPicker(context, false),
        ),
      ];
    }
    if (_askType == 'Standby') {
      return [
        _DropdownField(
          label: widget.askDate.isEmpty ? 'Select months' : widget.askDate,
          onTap: () => _showSelectMonthsPicker(context, false),
        ),
      ];
    }
    if (_askType == 'Vacation') {
      return [
        _DropdownField(
          label: widget.askDate.isEmpty ? 'Choose months' : widget.askDate,
          onTap: () => _showChooseMonthsPicker(context, false),
        ),
      ];
    }

    // Default: Flight
    return [
      _DropdownField(
        label: widget.askAirport.isEmpty || widget.askAirport == 'Flight' ? 'Destination' : widget.askAirport,
        onTap: () => _showDestinationPicker(context, false),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.askLo.isEmpty ? 'Route' : widget.askLo.first,
        onTap: () => _showRoutePicker(context, false),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.askDate.isEmpty ? 'Date' : widget.askDate,
        icon: Icons.calendar_today_outlined,
        onTap: () => _showDatePicker(context, false),
      ),
      const SizedBox(height: 10),
      _DropdownField(
        label: widget.askLo.isEmpty ? 'Layover' : 'Layover (${widget.askLo.length})',
        onTap: () => _showLayoverPicker(context, false),
      ),
      const SizedBox(height: 14),
      _ExpandButton(
        expanded: _askExpanded,
        onTap: () => setState(() => _askExpanded = !_askExpanded),
      ),
      if (_askExpanded) ...[
        const SizedBox(height: 10),
        _DropdownField(
          label: widget.askDate.isEmpty ? 'Date' : widget.askDate,
          icon: Icons.calendar_today_outlined,
          onTap: () => _showDatePicker(context, false),
        ),
        const SizedBox(height: 10),
        _DropdownField(
          label: 'Report time',
          onTap: () => _showTimePicker(context, 'Report time', (val) => {}),
        ),
        const SizedBox(height: 10),
        _DropdownField(
          label: 'Flight type',
          onTap: () => _showListPicker(context, 'Flight type', ['CO', 'PE', 'DOM'], (val) => {}),
        ),
        const SizedBox(height: 10),
        _DropdownField(
          label: 'Legs',
          onTap: () => _showListPicker(context, 'Legs', ['1', '2', '3', '4'], (val) => {}),
        ),
      ],
    ];
  }

  // Pickers Bottom Sheets
  void _showTypePicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _RadioListSheet(
        title: 'Select type',
        options: const ['Flight', 'Day off', 'Standby', 'Vacation'],
        initialSelection: isOffer ? _offerType : _askType,
        onSelected: (val) {
          Navigator.pop(context);
          if (isOffer) {
            _changeOfferType(val);
          } else {
            _changeAskType(val);
          }
        },
      ),
    );
  }

  void _showRoutePicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _RadioListSheet(
        title: 'Route',
        showSearch: true,
        options: const ['RT - round trip', 'LO - layover', 'Anything', 'DXB'],
        initialSelection: isOffer
            ? (widget.offerLo.isEmpty ? '' : widget.offerLo.first)
            : (widget.askLo.isEmpty ? '' : widget.askLo.first),
        onSelected: (val) {
          Navigator.pop(context);
          if (isOffer) {
            widget.onPickOfferLo([val]);
          } else {
            widget.onPickAskLo([val]);
          }
        },
      ),
    );
  }

  void _showDestinationPicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _RadioListSheet(
        title: 'Route',
        showSearch: true,
        options: const ['JFK', 'JED', 'DXB', 'RUH'],
        initialSelection: isOffer ? widget.offerAirport : widget.askAirport,
        onSelected: (val) {
          Navigator.pop(context);
          if (isOffer) {
            widget.onPickOfferAirport(val);
          } else {
            widget.onPickAskAirport(val);
          }
        },
      ),
    );
  }

  void _showDatePicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _CalendarGridSheet(
        title: 'Date',
        isMultiSelect: false,
        onSubmitted: (dates) {
          Navigator.pop(context);
          if (dates.isNotEmpty) {
            final formatted = '${dates.first}.Mar';
            if (isOffer) {
              widget.onPickOfferDate(formatted);
            } else {
              widget.onPickAskDate(formatted);
            }
          }
        },
      ),
    );
  }

  void _showSelectDaysPicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _CalendarGridSheet(
        title: 'Select days',
        isMultiSelect: true,
        onSubmitted: (dates) {
          Navigator.pop(context);
          final formatted = dates.join(' / ');
          if (isOffer) {
            widget.onPickOfferDate(formatted);
          } else {
            widget.onPickAskDate(formatted);
          }
        },
      ),
    );
  }

  void _showChooseMonthsPicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _MonthsGridSheet(
        title: 'Choose months',
        showTabs: true,
        onSubmitted: (months) {
          Navigator.pop(context);
          final formatted = months.join(' / ');
          if (isOffer) {
            widget.onPickOfferDate(formatted);
          } else {
            widget.onPickAskDate(formatted);
          }
        },
      ),
    );
  }

  void _showSelectMonthsPicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _MonthsGridSheet(
        title: 'Select month / months',
        showSbButton: true,
        onSubmitted: (months) {
          Navigator.pop(context);
          final formatted = months.join(' / ');
          if (isOffer) {
            widget.onPickOfferDate(formatted);
          } else {
            widget.onPickAskDate(formatted);
          }
        },
      ),
    );
  }

  void _showTimePicker(BuildContext context, String title, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _HourMinInputSheet(
        title: title,
        onSubmitted: (val) {
          Navigator.pop(context);
          onSelected(val);
        },
      ),
    );
  }

  void _showLayoverPicker(BuildContext context, bool isOffer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _HourMinInputSheet(
        title: 'Layover',
        onSubmitted: (val) {
          Navigator.pop(context);
          if (isOffer) {
            widget.onPickOfferLo([val]);
          } else {
            widget.onPickAskLo([val]);
          }
        },
      ),
    );
  }

  void _showWillingToFlyPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _CalendarGridSheet(
        title: 'Willing to fly',
        isMultiSelect: true,
        onSubmitted: (dates) {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showListPicker(BuildContext context, String title, List<String> items, Function(String) onSelected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _RadioListSheet(
        title: title,
        options: items,
        initialSelection: '',
        onSelected: (val) {
          Navigator.pop(context);
          onSelected(val);
        },
      ),
    );
  }
}

class _TypeSelectorButton extends StatelessWidget {
  const _TypeSelectorButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2F6FD8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155), width: 1.2),
          color: const Color(0xFF0F172A).withValues(alpha: 0.4),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              icon ?? Icons.keyboard_arrow_down,
              color: Colors.white70,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({
    required this.expanded,
    required this.onTap,
  });

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              expanded ? 'Less' : 'More',
              style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            Icon(
              expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineActionChip extends StatelessWidget {
  const _OutlineActionChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white70,
        side: const BorderSide(color: Color(0xFF334155), width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// -------------------------------------------------------------
// Custom Sheet: Radio Selector (with optional Search)
// -------------------------------------------------------------
class _RadioListSheet extends StatefulWidget {
  const _RadioListSheet({
    required this.title,
    this.showSearch = false,
    required this.options,
    required this.initialSelection,
    required this.onSelected,
  });

  final String title;
  final bool showSearch;
  final List<String> options;
  final String initialSelection;
  final ValueChanged<String> onSelected;

  @override
  State<_RadioListSheet> createState() => _RadioListSheetState();
}

class _MicroDebouncer {
  _MicroDebouncer();
}

class _RadioListSheetState extends State<_RadioListSheet> {
  final TextEditingController _queryController = TextEditingController();
  List<String> _filteredOptions = [];

  @override
  void initState() {
    super.initState();
    _filteredOptions = widget.options;
  }

  void _filter(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filteredOptions = widget.options;
      } else {
        _filteredOptions = widget.options
            .where((opt) => opt.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          if (widget.showSearch) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _queryController,
              onChanged: _filter,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: IconButton(
                  onPressed: () {
                    _queryController.clear();
                    _filter('');
                  },
                  icon: const Text('Clear', style: TextStyle(color: Color(0xFF2F6FD8), fontWeight: FontWeight.bold)),
                ),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 250),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredOptions.length,
              itemBuilder: (context, index) {
                final option = _filteredOptions[index];
                final isSelected = option == widget.initialSelection;

                return ListTile(
                  title: Text(option, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  trailing: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? const Color(0xFF2F6FD8) : Colors.white54, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: isSelected
                        ? Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2F6FD8)))
                        : null,
                  ),
                  onTap: () => widget.onSelected(option),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Custom Sheet: Calendar Grid (Multi or Single select)
// -------------------------------------------------------------
class _CalendarGridSheet extends StatefulWidget {
  const _CalendarGridSheet({
    required this.title,
    required this.isMultiSelect,
    required this.onSubmitted,
  });

  final String title;
  final bool isMultiSelect;
  final ValueChanged<List<int>> onSubmitted;

  @override
  State<_CalendarGridSheet> createState() => _CalendarGridSheetState();
}

class _CalendarGridSheetState extends State<_CalendarGridSheet> {
  final List<int> _selectedDays = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Month selector
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.keyboard_arrow_left, color: Colors.white54),
              SizedBox(width: 16),
              Text('Mar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(width: 16),
              Icon(Icons.keyboard_arrow_right, color: Colors.white54),
            ],
          ),
          const SizedBox(height: 16),

          // Days Grid (1 to 31)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            itemCount: 31,
            itemBuilder: (context, index) {
              final dayNum = index + 1;
              final isSelected = _selectedDays.contains(dayNum);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (widget.isMultiSelect) {
                      if (isSelected) {
                        _selectedDays.remove(dayNum);
                      } else {
                        _selectedDays.add(dayNum);
                      }
                    } else {
                      _selectedDays.clear();
                      _selectedDays.add(dayNum);
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2F6FD8).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isSelected ? const Color(0xFF2F6FD8) : Colors.transparent, width: 1.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      if (isSelected)
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: const Icon(Icons.check, color: Color(0xFF2F6FD8), size: 10),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Submit
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: () => widget.onSubmitted(_selectedDays..sort()),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FD8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Custom Sheet: Choose Months Grid (for Vacation / Standby)
// -------------------------------------------------------------
class _MonthsGridSheet extends StatefulWidget {
  const _MonthsGridSheet({
    required this.title,
    this.showTabs = false,
    this.showSbButton = false,
    required this.onSubmitted,
  });

  final String title;
  final bool showTabs;
  final bool showSbButton;
  final ValueChanged<List<String>> onSubmitted;

  @override
  State<_MonthsGridSheet> createState() => _MonthsGridSheetState();
}

class _MonthsGridSheetState extends State<_MonthsGridSheet> {
  final List<String> _selectedMonths = [];
  bool _vacationSelected = true; // active tab if showTabs is true
  bool _sbActive = false; // SB active if showSbButton is true

  final List<String> _months = const [
    'Oct', 'Jan', 'Jan', 'Jan',
    'Jan', 'Jan', 'Jan', 'Jan',
    'Jan', 'Jan', 'Jan', 'Jan',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          
          if (widget.showTabs) ...[
            const SizedBox(height: 10),
            // Custom Tab Bar: Vacation vs Standby
            Container(
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(2),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _vacationSelected = true),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _vacationSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Vacation',
                          style: TextStyle(
                            color: _vacationSelected ? const Color(0xFF2F6FD8) : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _vacationSelected = false),
                      child: Container(
                        decoration: BoxDecoration(
                          color: !_vacationSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Stand by',
                          style: TextStyle(
                            color: !_vacationSelected ? const Color(0xFF2F6FD8) : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (widget.showSbButton) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _sbActive = !_sbActive;
                    });
                  },
                  child: Container(
                    width: 60,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _sbActive ? const Color(0xFF2F6FD8).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _sbActive ? const Color(0xFF2F6FD8) : Colors.white24),
                    ),
                    alignment: Alignment.center,
                    child: const Text('SB', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // Months Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.4,
            ),
            itemCount: _months.length,
            itemBuilder: (context, index) {
              final month = _months[index];
              final monthId = '$index-$month';
              final isSelected = _selectedMonths.contains(monthId);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedMonths.remove(monthId);
                    } else {
                      _selectedMonths.add(monthId);
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2F6FD8).withValues(alpha: 0.25) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isSelected ? const Color(0xFF2F6FD8) : Colors.transparent, width: 1.5),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        month,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      if (isSelected)
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: const Icon(Icons.check, color: Color(0xFF2F6FD8), size: 10),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Submit
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: () {
                final List<String> result = [];
                if (_sbActive) result.add('SB');
                result.addAll(_selectedMonths.map((m) => m.split('-')[1]));
                widget.onSubmitted(result.isEmpty ? ['Jan'] : result);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FD8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Custom Sheet: Hour & Min Text Fields
// -------------------------------------------------------------
class _HourMinInputSheet extends StatefulWidget {
  const _HourMinInputSheet({
    required this.title,
    required this.onSubmitted,
  });

  final String title;
  final ValueChanged<String> onSubmitted;

  @override
  State<_HourMinInputSheet> createState() => _HourMinInputSheetState();
}

class _HourMinInputSheetState extends State<_HourMinInputSheet> {
  final TextEditingController _hourController = TextEditingController();
  final TextEditingController _minController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(16, 20, 16, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hour
              SizedBox(
                width: 70,
                height: 42,
                child: TextField(
                  controller: _hourController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: 'Hour',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(':', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
              ),
              // Min
              SizedBox(
                width: 70,
                height: 42,
                child: TextField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: 'Min',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Submit
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: () {
                final h = _hourController.text.trim().padLeft(2, '0');
                final m = _minController.text.trim().padLeft(2, '0');
                widget.onSubmitted('$h:$m');
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F6FD8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
