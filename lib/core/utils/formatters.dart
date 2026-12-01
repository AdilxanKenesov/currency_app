abstract final class Fmt {
  static const _nbsp = '\u00A0';

  static const months = [
    'yanvar',
    'fevral',
    'mart',
    'aprel',
    'may',
    'iyun',
    'iyul',
    'avgust',
    'sentabr',
    'oktabr',
    'noyabr',
    'dekabr',
  ];

  static const monthsTitle = [
    'Yanvar',
    'Fevral',
    'Mart',
    'Aprel',
    'May',
    'Iyun',
    'Iyul',
    'Avgust',
    'Sentabr',
    'Oktabr',
    'Noyabr',
    'Dekabr',
  ];

  static const weekdays = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

  static String number(double value, {int? decimals}) {
    final dec = decimals ?? (value.abs() >= 10 ? 2 : 4);
    final negative = value < 0;
    final fixed = value.abs().toStringAsFixed(dec);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(_nbsp);
      buf.write(intPart[i]);
    }
    final result = parts.length > 1 ? '$buf,${parts[1]}' : buf.toString();
    return negative ? '-$result' : result;
  }

  static String signed(double value, {int decimals = 2}) =>
      '${value >= 0 ? '+' : '-'}${number(value.abs(), decimals: decimals)}';

  static String percent(double value) => '${value.abs().toStringAsFixed(2)}%';

  static String longDate(DateTime d) =>
      '${d.day}-${months[d.month - 1]}, ${d.year}';

  static String dotDate(DateTime d) =>
      '${_two(d.day)}.${_two(d.month)}.${d.year}';

  static String shortDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}';

  static String apiDate(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)}';

  static DateTime? parseDotDate(String? s) {
    if (s == null) return null;
    final p = s.split('.');
    if (p.length != 3) return null;
    final day = int.tryParse(p[0]),
        month = int.tryParse(p[1]),
        year = int.tryParse(p[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
