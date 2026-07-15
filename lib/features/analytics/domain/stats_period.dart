enum StatsPeriod {
  week,
  month;

  int get days => this == StatsPeriod.week ? 7 : 30;

  String get label => this == StatsPeriod.week ? 'Неделя' : 'Месяц';
}
