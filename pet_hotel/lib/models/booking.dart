enum BookingStatus {
  booked('Dipesan'),
  checkedIn('Menginap'),
  checkedOut('Selesai'),
  cancelled('Dibatalkan');

  const BookingStatus(this.label);
  final String label;

  /// Status yang masih memakai kandang.
  bool get isActive => this == booked || this == checkedIn;

  static BookingStatus fromName(String name) => BookingStatus.values
      .firstWhere((s) => s.name == name, orElse: () => BookingStatus.booked);
}

class Booking {
  const Booking({
    this.id,
    required this.petId,
    required this.cageId,
    required this.checkIn,
    required this.checkOut,
    this.bathCount = 0,
    this.status = BookingStatus.booked,
    this.notes = '',
    this.nightlyRate,
    this.actualCheckOut,
  });

  final int? id;
  final int petId;
  final int cageId;
  final DateTime checkIn;

  /// Rencana check-out saat booking dibuat.
  final DateTime checkOut;
  final int bathCount;
  final BookingStatus status;
  final String notes;

  /// Tarif per malam yang dikunci saat booking disimpan. Mengubah berat hewan
  /// setelahnya tidak mengubah tagihan booking ini. Null = data lama.
  final int? nightlyRate;

  /// Waktu check-out sebenarnya, diisi saat tombol Check-out ditekan.
  final DateTime? actualCheckOut;

  /// Check-out yang dipakai untuk tagihan: aktual bila ada, selain itu rencana.
  DateTime get effectiveCheckOut => actualCheckOut ?? checkOut;

  Booking copyWith({
    BookingStatus? status,
    int? nightlyRate,
    DateTime? actualCheckOut,
  }) =>
      Booking(
        id: id,
        petId: petId,
        cageId: cageId,
        checkIn: checkIn,
        checkOut: checkOut,
        bathCount: bathCount,
        status: status ?? this.status,
        notes: notes,
        nightlyRate: nightlyRate ?? this.nightlyRate,
        actualCheckOut: actualCheckOut ?? this.actualCheckOut,
      );

  factory Booking.fromMap(Map<String, Object?> map) => Booking(
        id: map['id'] as int?,
        petId: map['pet_id'] as int,
        cageId: map['cage_id'] as int,
        checkIn: DateTime.parse(map['check_in'] as String),
        checkOut: DateTime.parse(map['check_out'] as String),
        bathCount: (map['bath_count'] as int?) ?? 0,
        status: BookingStatus.fromName(map['status'] as String),
        notes: (map['notes'] as String?) ?? '',
        nightlyRate: map['nightly_rate'] as int?,
        actualCheckOut: map['actual_check_out'] == null
            ? null
            : DateTime.parse(map['actual_check_out'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'pet_id': petId,
        'cage_id': cageId,
        'check_in': checkIn.toIso8601String(),
        'check_out': checkOut.toIso8601String(),
        'bath_count': bathCount,
        'status': status.name,
        'notes': notes,
        'nightly_rate': nightlyRate,
        'actual_check_out': actualCheckOut?.toIso8601String(),
      };
}
