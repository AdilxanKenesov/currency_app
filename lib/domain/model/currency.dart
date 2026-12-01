class Currency {
  const Currency({
    required this.code,
    required this.nameUz,
    required this.nameEn,
    required this.nominal,
    required this.rate,
    required this.diff,
    required this.date,
  });

  final String code;
  final String nameUz;
  final String nameEn;
  final int nominal;
  final double rate;
  final double diff;
  final DateTime date;

  double get diffPercent {
    final previous = rate - diff;
    return previous == 0 ? 0 : diff / previous * 100;
  }

  bool get isUp => diff >= 0;

  static final uzs = Currency(
    code: 'UZS',
    nameUz: 'O‘zbek so‘mi',
    nameEn: 'Uzbekistan Sum',
    nominal: 1,
    rate: 1,
    diff: 0,
    date: DateTime(2000),
  );
}
