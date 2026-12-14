import '../models/daily_log.dart';
import '../models/owner.dart';
import '../models/pet.dart';
import '../utils/formatters.dart';

/// Menyusun pesan kabar harian untuk dikirim ke pemilik.
/// Kelas Dart biasa, tanpa widget, sehingga mudah diuji.
class DailyReportService {
  const DailyReportService._();

  static String buildMessage({
    required Pet pet,
    Owner? owner,
    required DailyLog log,
  }) {
    final greeting = owner == null ? 'Halo' : 'Halo Kak ${owner.name}';
    final lines = <String>[
      '$greeting, berikut kabar harian ${pet.name} di Pawcation '
          '(${formatDateTime(log.date)}):',
      '- Makan: ${log.meal}',
      '- Kondisi: ${log.condition}',
      if (log.notes.isNotEmpty) '- Catatan: ${log.notes}',
      if (log.hasPhoto) 'Foto terlampir.',
      '',
      'Terima kasih sudah menitipkan ${pet.name} di Pawcation.',
    ];
    return lines.join('\n');
  }
}
