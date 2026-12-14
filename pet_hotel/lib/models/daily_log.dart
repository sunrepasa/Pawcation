class DailyLog {
  const DailyLog({
    this.id,
    required this.bookingId,
    required this.date,
    required this.meal,
    required this.condition,
    this.notes = '',
    this.photoPath,
  });

  static const mealOptions = [
    'Makan habis',
    'Makan sebagian',
    'Tidak mau makan',
  ];

  static const conditionOptions = [
    'Sehat dan aktif',
    'Lesu',
    'Sakit (perlu perhatian)',
  ];

  final int? id;
  final int bookingId;
  final DateTime date;
  final String meal;
  final String condition;
  final String notes;

  /// Lokasi file foto harian di penyimpanan aplikasi (opsional).
  final String? photoPath;

  bool get hasPhoto => photoPath != null && photoPath!.isNotEmpty;

  factory DailyLog.fromMap(Map<String, Object?> map) => DailyLog(
        id: map['id'] as int?,
        bookingId: map['booking_id'] as int,
        date: DateTime.parse(map['date'] as String),
        meal: map['meal'] as String,
        condition: map['condition'] as String,
        notes: (map['notes'] as String?) ?? '',
        photoPath: map['photo_path'] as String?,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'booking_id': bookingId,
        'date': date.toIso8601String(),
        'meal': meal,
        'condition': condition,
        'notes': notes,
        'photo_path': photoPath,
      };
}
