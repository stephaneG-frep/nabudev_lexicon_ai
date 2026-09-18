/// Sélection déterministe d'un élément de liste pour une date donnée,
/// afin que le "mot du jour" reste identique toute la journée puis change
/// le lendemain, sans dépendre d'un état persistant.
int dailyIndex(DateTime date, int listLength) {
  if (listLength <= 0) return 0;
  final dayNumber =
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      (1000 * 60 * 60 * 24);
  return dayNumber % listLength;
}
