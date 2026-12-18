import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/hostel.dart';
import '../theme/app_colors.dart';
import 'primary_button.dart';

/// The filters chosen in the filter sheet, plus the matching logic.
class HostelFilters {
  final Gender? gender;
  final double? maxRent;
  final Set<RoomType> roomTypes;
  final Set<String> amenities;

  const HostelFilters({
    this.gender,
    this.maxRent,
    this.roomTypes = const {},
    this.amenities = const {},
  });

  bool get isActive =>
      gender != null ||
      maxRent != null ||
      roomTypes.isNotEmpty ||
      amenities.isNotEmpty;

  List<Hostel> apply(List<Hostel> hostels) =>
      hostels.where(_matches).toList();

  bool _matches(Hostel h) {
    if (gender != null && h.gender != gender) return false;

    if (roomTypes.isNotEmpty && !h.rooms.any((r) => roomTypes.contains(r.type))) {
      return false;
    }

    if (maxRent != null) {
      final rents = h.rooms
          .where((r) => roomTypes.isEmpty || roomTypes.contains(r.type))
          .map((r) => r.monthlyRent);
      if (rents.isEmpty || rents.reduce(math.min) > maxRent!) return false;
    }

    if (amenities.isNotEmpty && !amenities.every(h.amenities.contains)) {
      return false;
    }
    return true;
  }
}

Future<HostelFilters?> showFiltersSheet(
  BuildContext context, {
  required HostelFilters current,
  required List<String> amenities,
}) {
  return showModalBottomSheet<HostelFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.beige,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FiltersSheet(current: current, amenities: amenities),
  );
}

class _FiltersSheet extends StatefulWidget {
  final HostelFilters current;
  final List<String> amenities;

  const _FiltersSheet({required this.current, required this.amenities});

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  static const double _minRent = 10000;
  static const double _maxRent = 60000;

  Gender? _gender;
  late double _rent;
  late Set<RoomType> _roomTypes;
  late Set<String> _amenities;

  @override
  void initState() {
    super.initState();
    _gender = widget.current.gender;
    _rent = widget.current.maxRent ?? _maxRent;
    _roomTypes = {...widget.current.roomTypes};
    _amenities = {...widget.current.amenities};
  }

  void _reset() {
    setState(() {
      _gender = null;
      _rent = _maxRent;
      _roomTypes = {};
      _amenities = {};
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      HostelFilters(
        gender: _gender,
        maxRent: _rent >= _maxRent ? null : _rent,
        roomTypes: _roomTypes,
        amenities: _amenities,
      ),
    );
  }

  String _rs(double v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return 'Rs $buf';
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
      );

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: AppColors.white,
      selectedColor: AppColors.navy,
      side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.white : AppColors.text,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _title('Hostel type'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in Gender.values)
                            _chip(
                              label: g == Gender.boys
                                  ? 'Boys'
                                  : g == Gender.girls
                                      ? 'Girls'
                                      : 'Mixed',
                              selected: _gender == g,
                              onTap: () => setState(
                                () => _gender = _gender == g ? null : g,
                              ),
                            ),
                        ],
                      ),
                      _title(
                        _rent >= _maxRent
                            ? 'Monthly rent: any'
                            : 'Monthly rent: up to ${_rs(_rent)}',
                      ),
                      Slider(
                        value: _rent,
                        min: _minRent,
                        max: _maxRent,
                        divisions: 10,
                        activeColor: AppColors.navy,
                        onChanged: (v) => setState(() => _rent = v),
                      ),
                      _title('Room type'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in RoomType.values)
                            _chip(
                              label: t.shortLabel,
                              selected: _roomTypes.contains(t),
                              onTap: () => setState(() {
                                if (!_roomTypes.add(t)) _roomTypes.remove(t);
                              }),
                            ),
                        ],
                      ),
                      _title('Facilities'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in widget.amenities)
                            _chip(
                              label: a,
                              selected: _amenities.contains(a),
                              onTap: () => setState(() {
                                if (!_amenities.add(a)) _amenities.remove(a);
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(label: 'Apply filters', onPressed: _apply),
            ],
          ),
        ),
      ),
    );
  }
}
