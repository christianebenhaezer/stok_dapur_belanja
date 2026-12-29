class FormatHelper {
  FormatHelper._();

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Memformat angka agar bilangan bulat tampil tanpa .0 (mis. 17, 1,5).
  static String formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final formatted = value
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return formatted.replaceAll('.', ',');
  }

  /// Memformat tanggal dalam format Indonesia ringkas (mis. 4 Des 2026).
  static String formatDate(DateTime date) {
    final month = _monthNames[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  /// Label status kedaluwarsa yang mudah dibaca.
  static String expiryStatusLabel(int daysLeft) {
    if (daysLeft < 0) {
      return 'Kedaluwarsa ${daysLeft.abs()} hari lalu';
    }
    if (daysLeft == 0) {
      return 'Kedaluwarsa hari ini';
    }
    if (daysLeft == 1) {
      return 'Kedaluwarsa besok';
    }
    return 'Sisa $daysLeft hari';
  }
}
