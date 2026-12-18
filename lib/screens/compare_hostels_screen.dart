import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/review_store.dart';
import '../models/hostel.dart';
import '../theme/app_colors.dart';

/// Side-by-side comparison of two hostels: rent, ratings and facilities.
class CompareHostelsScreen extends StatefulWidget {
  final String? initialHostelId;

  const CompareHostelsScreen({super.key, this.initialHostelId});

  @override
  State<CompareHostelsScreen> createState() => _CompareHostelsScreenState();
}

class _CompareHostelsScreenState extends State<CompareHostelsScreen> {
  String? _aId;
  String? _bId;

  String _rs(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return 'Rs $buf';
  }

  String _gender(Gender? g) {
    switch (g) {
      case Gender.boys:
        return 'Boys';
      case Gender.girls:
        return 'Girls';
      case Gender.mixed:
        return 'Mixed';
      case null:
        return '-';
    }
  }

  /// Returns [aWins, bWins]. No highlight when either side is missing or tied.
  List<bool> _best(num? a, num? b, {bool lowerBetter = false}) {
    if (a == null || b == null || a == b) return [false, false];
    final aWins = lowerBetter ? a < b : a > b;
    return [aWins, !aWins];
  }

  double? _category(Hostel h, String label) {
    for (final c in h.ratingBreakdown) {
      if (c.label == label) return c.score;
    }
    return null;
  }

  int? _rent(Hostel h, RoomType t) {
    for (final r in h.rooms) {
      if (r.type == t) return r.monthlyRent;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hostels = context.watch<ReviewStore>().hostels;
    if (hostels.length < 2) {
      return Scaffold(
        backgroundColor: AppColors.beige,
        appBar: _appBar(),
        body: const Center(child: Text('Need at least two hostels to compare.')),
      );
    }

    _aId ??= widget.initialHostelId ?? hostels[0].id;
    _bId ??= hostels.firstWhere((h) => h.id != _aId).id;

    final a = hostels.firstWhere((h) => h.id == _aId, orElse: () => hostels[0]);
    final b = hostels.firstWhere((h) => h.id == _bId, orElse: () => hostels[1]);

    final roomTypes = RoomType.values
        .where((t) => _rent(a, t) != null || _rent(b, t) != null)
        .toList();

    final amenities = <String>{...a.amenities, ...b.amenities}.toList()..sort();
    final categories = ['Cleanliness', 'Food', 'Security', 'Value'];

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: _appBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _picker(hostels, _aId!, _bId!, (v) {
                    setState(() => _aId = v);
                  }),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _picker(hostels, _bId!, _aId!, (v) {
                    setState(() => _bId = v);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _section('Overview'),
            _row('Gender', _gender(a.gender), _gender(b.gender)),
            _row('Location', a.street, b.street),
            _row('Floor', a.floor?.toString() ?? '-', b.floor?.toString() ?? '-'),

            _section('Monthly rent'),
            for (final t in roomTypes)
              _row(
                t.shortLabel,
                _rent(a, t) == null ? '-' : _rs(_rent(a, t)!),
                _rent(b, t) == null ? '-' : _rs(_rent(b, t)!),
                best: _best(_rent(a, t), _rent(b, t), lowerBetter: true),
              ),

            _section('Ratings'),
            _row(
              'Overall',
              a.ratingAverage == null
                  ? 'No reviews'
                  : '${a.ratingAverage!.toStringAsFixed(1)} (${a.reviewCount})',
              b.ratingAverage == null
                  ? 'No reviews'
                  : '${b.ratingAverage!.toStringAsFixed(1)} (${b.reviewCount})',
              best: _best(a.ratingAverage, b.ratingAverage),
            ),
            for (final c in categories)
              _row(
                c,
                _category(a, c)?.toStringAsFixed(1) ?? '-',
                _category(b, c)?.toStringAsFixed(1) ?? '-',
                best: _best(_category(a, c), _category(b, c)),
              ),

            _section('Facilities'),
            for (final f in amenities)
              _facilityRow(f, a.amenities.contains(f), b.amenities.contains(f)),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _appBar() => AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.navy,
        title: const Text(
          'Compare hostels',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
        ),
      );

  Widget _picker(
    List<Hostel> hostels,
    String selected,
    String other,
    ValueChanged<String> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<String>(
        value: selected,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(14),
        items: [
          for (final h in hostels.where((h) => h.id != other))
            DropdownMenuItem(
              value: h.id,
              child: Text(
                h.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      );

  Widget _row(String label, String a, String b, {List<bool>? best}) {
    final bw = best ?? const [false, false];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSub,
                  ),
                ),
              ),
            ),
            Expanded(child: _cell(a, bw[0])),
            Expanded(child: _cell(b, bw[1])),
          ],
        ),
      ),
    );
  }

  Widget _cell(String text, bool best) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      decoration: BoxDecoration(
        color: best ? AppColors.tagBg : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          fontWeight: best ? FontWeight.w800 : FontWeight.w500,
          color: best ? AppColors.navy : AppColors.text,
        ),
      ),
    );
  }

  Widget _facilityRow(String name, bool a, bool b) {
    Widget mark(bool has) => Icon(
          has ? Icons.check_circle : Icons.remove_circle_outline,
          size: 20,
          color: has ? AppColors.teal : AppColors.border,
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              name,
              style: const TextStyle(fontSize: 13, color: AppColors.text),
            ),
          ),
          Expanded(child: Center(child: mark(a))),
          Expanded(child: Center(child: mark(b))),
        ],
      ),
    );
  }
}
