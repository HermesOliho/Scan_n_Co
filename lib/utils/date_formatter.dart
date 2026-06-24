import 'package:intl/intl.dart';

class DateFormatter {
  static String format(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) {
      return "À l'instant";
    } else if (diff.inHours < 1) {
      return "Il y a ${diff.inMinutes} min";
    } else if (diff.inDays < 1) {
      return "Il y a ${diff.inHours}h";
    } else if (diff.inDays < 7) {
      return "Il y a ${diff.inDays}j";
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }

  static String formatDateOnly(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}
