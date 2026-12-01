enum ChartRange {
  week('7K', 7, 1),
  month('1O', 30, 1),
  quarter('3O', 90, 3),
  year('1Y', 365, 7);

  const ChartRange(this.label, this.days, this.step);

  final String label;
  final int days;
  final int step;
}
