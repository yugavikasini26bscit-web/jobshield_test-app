import 'package:intl/intl.dart';

/// Human-friendly date and time formatting helpers.
abstract final class DateFormatter {
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

  static String formatShort(DateTime value) => _shortDate.format(value);

  static String formatDateTime(DateTime value) => _dateTime.format(value);

  static String formatRelative(DateTime value) {
    final diff = DateTime.now().difference(value);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatShort(value);
  }
}
