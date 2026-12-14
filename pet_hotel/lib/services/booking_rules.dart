import '../models/booking.dart';
import '../models/pet.dart';
import '../utils/date_helpers.dart';
import '../utils/formatters.dart';
import 'pricing_service.dart';

/// Aturan booking. Kelas Dart biasa, tanpa widget.
class BookingRules {
  const BookingRules._();

  /// Hewan yang belum vaksin ditolak.
  static String? validatePetEligible(Pet pet) {
    if (!pet.vaccinated) return 'Hewan belum vaksin: booking ditolak.';
    return null;
  }

  /// Minimal menginap 1 malam (tanggal check-out harus setelah check-in).
  static String? validateDates(DateTime checkIn, DateTime checkOut) {
    if (PricingService.nights(checkIn, checkOut) < 1) {
      return 'Tanggal check-out harus setelah tanggal check-in';
    }
    return null;
  }

  /// Dua rentang tanggal bentrok bila saling tumpang tindih.
  /// Check-out hari yang sama dengan check-in booking lain TIDAK bentrok.
  static bool datesOverlap(
    DateTime aIn,
    DateTime aOut,
    DateTime bIn,
    DateTime bOut,
  ) {
    final startA = dateOnly(aIn);
    final endA = dateOnly(aOut);
    final startB = dateOnly(bIn);
    final endB = dateOnly(bOut);
    return startA.isBefore(endB) && startB.isBefore(endA);
  }

  /// Satu kandang hanya untuk satu hewan pada tanggal yang sama.
  /// Hanya booking berstatus Dipesan/Menginap yang memakai kandang.
  static bool isCageAvailable({
    required int cageId,
    required DateTime checkIn,
    required DateTime checkOut,
    required Iterable<Booking> bookings,
    int? ignoreBookingId,
  }) {
    for (final b in bookings) {
      if (b.cageId != cageId || !b.status.isActive) continue;
      if (ignoreBookingId != null && b.id == ignoreBookingId) continue;
      if (datesOverlap(checkIn, checkOut, b.checkIn, b.checkOut)) return false;
    }
    return true;
  }

  /// Check-out aktual minimal 1 malam setelah tanggal check-in.
  static String? validateActualCheckOut(Booking booking, DateTime actual) {
    if (PricingService.nights(booking.checkIn, actual) < 1) {
      return 'Waktu check-out harus setelah tanggal check-in '
          '(minimal menginap 1 malam).';
    }
    return null;
  }

  /// Catatan harian baru hanya bisa ditambah saat hewan sedang menginap.
  static String? validateCanAddLog(BookingStatus status) {
    if (status != BookingStatus.checkedIn) {
      return 'Catatan harian hanya bisa ditambah saat hewan berstatus Menginap.';
    }
    return null;
  }

  /// Tanggal catatan harus berada di dalam masa menginap
  /// (dari tanggal check-in sampai tanggal check-out).
  static String? validateLogDate(Booking booking, DateTime date) {
    final d = dateOnly(date);
    final start = dateOnly(booking.checkIn);
    final end = dateOnly(booking.effectiveCheckOut);
    if (d.isBefore(start) || d.isAfter(end)) {
      return 'Tanggal catatan harus di dalam masa menginap '
          '(${formatDate(start)} - ${formatDate(end)}).';
    }
    return null;
  }
}
