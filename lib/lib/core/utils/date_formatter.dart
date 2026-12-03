import 'package:flutter/material.dart' show TimeOfDay;
import 'package:intl/intl.dart';

/// Pastikan `initializeDateFormatting('id_ID')` dipanggil di main().
class AppDateFormat {
  AppDateFormat._();
  static final DateFormat _full = DateFormat('d MMM yyyy', 'id_ID');
  static final DateFormat _short = DateFormat('d MMM', 'id_ID');

  static String date(DateTime d) => _full.format(d);
  static String shortDate(DateTime d) => _short.format(d);

  /// "HH:mm" (24 jam) untuk disimpan di Firestore.
  static String time(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static String timeRange(String start, String end) {
    if (start.isEmpty) return '-';
    return end.isEmpty ? '$start WIB' : '$start - $end WIB';
  }
}
