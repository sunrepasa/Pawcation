import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/models/booking.dart';
import 'package:pet_hotel/models/pet.dart';
import 'package:pet_hotel/services/booking_rules.dart';

Booking _booking({
  int id = 1,
  int cageId = 1,
  required DateTime checkIn,
  required DateTime checkOut,
  BookingStatus status = BookingStatus.booked,
}) {
  return Booking(
    id: id,
    petId: 1,
    cageId: cageId,
    checkIn: checkIn,
    checkOut: checkOut,
    status: status,
  );
}

void main() {
  group('BookingRules - vaksin', () {
    test('hewan belum vaksin ditolak', () {
      const pet = Pet(
        id: 1,
        ownerId: 1,
        name: 'Mimi',
        species: Species.cat,
        weightKg: 4,
        vaccinated: false,
      );
      expect(BookingRules.validatePetEligible(pet), isNotNull);
    });

    test('hewan sudah vaksin diterima', () {
      const pet = Pet(
        id: 1,
        ownerId: 1,
        name: 'Rex',
        species: Species.dog,
        weightKg: 12,
        vaccinated: true,
      );
      expect(BookingRules.validatePetEligible(pet), isNull);
    });
  });

  group('BookingRules - tanggal', () {
    test('check-out di hari yang sama ditolak', () {
      expect(
        BookingRules.validateDates(
            DateTime(2026, 12, 1, 9), DateTime(2026, 12, 1, 18)),
        isNotNull,
      );
    });

    test('check-out setelah check-in diterima', () {
      expect(
        BookingRules.validateDates(
            DateTime(2026, 12, 1, 14), DateTime(2026, 12, 2, 10)),
        isNull,
      );
    });
  });

  group('BookingRules - ketersediaan kandang', () {
    final existing = [
      _booking(
        checkIn: DateTime(2026, 12, 10, 14),
        checkOut: DateTime(2026, 12, 13, 10),
      ),
    ];

    test('kandang yang sama pada tanggal yang tumpang tindih ditolak', () {
      expect(
        BookingRules.isCageAvailable(
          cageId: 1,
          checkIn: DateTime(2026, 12, 12, 14),
          checkOut: DateTime(2026, 12, 15, 10),
          bookings: existing,
        ),
        false,
      );
    });

    test('kandang lain pada tanggal yang sama tersedia', () {
      expect(
        BookingRules.isCageAvailable(
          cageId: 2,
          checkIn: DateTime(2026, 12, 12, 14),
          checkOut: DateTime(2026, 12, 15, 10),
          bookings: existing,
        ),
        true,
      );
    });

    test('check-in tepat di hari check-out booking lain diperbolehkan', () {
      expect(
        BookingRules.isCageAvailable(
          cageId: 1,
          checkIn: DateTime(2026, 12, 13, 14),
          checkOut: DateTime(2026, 12, 14, 10),
          bookings: existing,
        ),
        true,
      );
    });

    test('booking dibatalkan tidak memblokir kandang', () {
      final cancelled = [
        _booking(
          checkIn: DateTime(2026, 12, 10, 14),
          checkOut: DateTime(2026, 12, 13, 10),
          status: BookingStatus.cancelled,
        ),
      ];
      expect(
        BookingRules.isCageAvailable(
          cageId: 1,
          checkIn: DateTime(2026, 12, 11, 14),
          checkOut: DateTime(2026, 12, 12, 10),
          bookings: cancelled,
        ),
        true,
      );
    });

    test('saat mengubah booking, booking itu sendiri diabaikan', () {
      expect(
        BookingRules.isCageAvailable(
          cageId: 1,
          checkIn: DateTime(2026, 12, 10, 14),
          checkOut: DateTime(2026, 12, 14, 10),
          bookings: existing,
          ignoreBookingId: 1,
        ),
        true,
      );
    });
  });
}
