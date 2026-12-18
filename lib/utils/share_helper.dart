import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/hostel.dart';

String _money(int v) {
  final s = v.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return 'Rs $buf';
}

String hostelShareText(Hostel h) {
  final b = StringBuffer()..writeln(h.name)..writeln(h.locationLabel);
  switch (h.gender) {
    case Gender.boys:
      b.writeln('Boys hostel');
    case Gender.girls:
      b.writeln('Girls hostel');
    case Gender.mixed:
      b.writeln('Mixed hostel');
    case null:
      break;
  }
  for (final r in h.sortedRooms) {
    b.writeln('${r.type.shortLabel}: ${_money(r.monthlyRent)}/month');
  }
  if (h.ratingAverage != null && h.reviewCount > 0) {
    b.writeln('Rating: ${h.ratingAverage!.toStringAsFixed(1)} '
        '(${h.reviewCount} reviews)');
  }
  b.write('Found on BoardersBook');
  return b.toString();
}

/// Opens the share sheet. Returns a message to show if sharing fell back to
/// copying (for example on desktop browsers), or null on success.
Future<String?> shareHostel(Hostel h) async {
  final text = hostelShareText(h);
  try {
    await SharePlus.instance.share(ShareParams(text: text, subject: h.name));
    return null;
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: text));
    return 'Hostel details copied to clipboard';
  }
}
