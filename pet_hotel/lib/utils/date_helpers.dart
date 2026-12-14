/// Mengambil bagian tanggal saja (jam diset 00.00).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Selisih hari kalender antara dua tanggal (jam diabaikan).
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}
