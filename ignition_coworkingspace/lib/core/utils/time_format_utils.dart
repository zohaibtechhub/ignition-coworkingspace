/// Display helpers: API keeps 24h (`HH:mm`); UI shows 12h (`h:mm AM/PM`).
abstract final class TimeFormatUtils {
  TimeFormatUtils._();

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// `2026-12-02` → `Wed, 2 Dec`
  static String prettyDate(String? raw) {
    if (raw == null) return '';
    final match = RegExp(r'(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
    if (match == null) return raw.trim();
    final date = DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    return '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';
  }

  /// `09:00` / `09:00:00` → `9:00 AM`
  static String to12Hour(String? raw) {
    if (raw == null) return '—';
    final s = raw.trim();
    if (s.isEmpty || s == '—') return '—';

    final hm = s.length >= 5 ? s.substring(0, 5) : s;
    final parts = hm.split(':');
    if (parts.length < 2) return s;

    final hour24 = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour24 == null || minute == null) return s;
    if (hour24 < 0 || hour24 > 23 || minute < 0 || minute > 59) return s;

    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$hour12:$mm $period';
  }

  /// Slot chip / dialog label from start & end (24h) → `9:00 AM – 10:00 AM`
  static String slotRangeLabel({
    String? startTime,
    String? endTime,
    String? fallbackLabel,
  }) {
    final start = (startTime ?? '').trim();
    final end = (endTime ?? '').trim();
    if (start.isNotEmpty && end.isNotEmpty) {
      return '${to12Hour(start)} – ${to12Hour(end)}';
    }
    if (fallbackLabel != null && fallbackLabel.trim().isNotEmpty) {
      return rangeFromLabel(fallbackLabel);
    }
    if (start.isNotEmpty) return to12Hour(start);
    return '—';
  }

  /// From a slot map (`startTime`, `endTime`, optional `label`).
  static String fromSlot(Map<String, dynamic> slot) {
    return slotRangeLabel(
      startTime: slot['startTime']?.toString(),
      endTime: slot['endTime']?.toString(),
      fallbackLabel: slot['label']?.toString(),
    );
  }

  /// Converts `[09:00-10:00]` or `09:00-10:00` style labels to 12h.
  static String rangeFromLabel(String label) {
    final cleaned = label.trim().replaceAll('[', '').replaceAll(']', '');
    final parts = cleaned.split(RegExp(r'\s*[-–—]\s*'));
    if (parts.length >= 2) {
      return '${to12Hour(parts[0])} – ${to12Hour(parts[1])}';
    }
    return to12Hour(cleaned);
  }

  /// API `timeRange`: `2026-09-08 · 09:00-10:00` → `2026-09-08 · 9:00 AM – 10:00 AM`
  static String formatBookingTimeRange(String? timeRange) {
    if (timeRange == null || timeRange.trim().isEmpty) return '—';
    final raw = timeRange.trim();
    final sep = raw.indexOf('·');
    if (sep < 0) return rangeFromLabel(raw);

    final datePart = raw.substring(0, sep).trim();
    final timePart = raw.substring(sep + 1).trim();
    return '$datePart · ${rangeFromLabel(timePart)}';
  }

  /// Build display range from booking fields when `timeRange` is missing.
  static String fromBooking(Map<String, dynamic> booking) {
    final range = booking['timeRange']?.toString();
    if (range != null && range.trim().isNotEmpty) {
      return formatBookingTimeRange(range);
    }
    final date = booking['bookingDate']?.toString().trim() ?? '';
    final start = booking['startTime']?.toString();
    final end = booking['endTime']?.toString();
    final times = slotRangeLabel(startTime: start, endTime: end);
    if (date.isEmpty) return times;
    return '$date · $times';
  }
}
