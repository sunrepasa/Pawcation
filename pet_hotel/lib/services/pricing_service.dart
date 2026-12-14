import '../models/booking.dart';
import '../models/pet.dart';
import '../utils/date_helpers.dart';

/// Rincian tagihan satu booking.
class Invoice {
  const Invoice({
    required this.nightlyRate,
    required this.nights,
    required this.lateCheckoutNights,
    required this.bathCount,
  });

  final int nightlyRate;
  final int nights;
  final int lateCheckoutNights;
  final int bathCount;

  int get billableNights => nights + lateCheckoutNights;
  int get accommodationTotal => nightlyRate * nights;
  int get lateCheckoutTotal => nightlyRate * lateCheckoutNights;
  int get bathTotal => PricingService.bathFee * bathCount;
  int get total => accommodationTotal + lateCheckoutTotal + bathTotal;
}

/// Aturan tarif Pet Hotel. Kelas Dart biasa, tanpa widget.
class PricingService {
  const PricingService._();

  static const int catRate = 50000;
  static const int smallDogRate = 75000;
  static const int largeDogRate = 120000;
  static const int bathFee = 40000;
  static const double largeDogThresholdKg = 10;
  static const int lateCheckoutHour = 12;

  /// Tarif per malam: kucing 50rb, anjing < 10 kg 75rb, anjing >= 10 kg 120rb.
  static int nightlyRate(Species species, double weightKg) {
    if (species == Species.cat) return catRate;
    return weightKg >= largeDogThresholdKg ? largeDogRate : smallDogRate;
  }

  /// Jumlah malam = tanggal check-out - tanggal check-in (jam diabaikan).
  static int nights(DateTime checkIn, DateTime checkOut) {
    final n = daysBetween(checkIn, checkOut);
    return n < 0 ? 0 : n;
  }

  /// Check-out setelah pukul 12.00 dikenakan tambahan 1 malam.
  static bool isLateCheckout(DateTime checkOut) {
    if (checkOut.hour > lateCheckoutHour) return true;
    return checkOut.hour == lateCheckoutHour &&
        (checkOut.minute > 0 || checkOut.second > 0);
  }

  /// Tarif yang dikunci untuk sebuah booking.
  /// Booking baru, atau booking yang hewannya diganti, memakai tarif hewan saat
  /// ini. Booking lama yang hewannya sama tetap memakai tarif yang sudah dikunci,
  /// sehingga mengubah berat hewan tidak mengubah tagihan lama.
  static int rateForBooking({Booking? existing, required Pet pet}) {
    final locked = existing?.nightlyRate;
    if (existing != null && existing.petId == pet.id && locked != null) {
      return locked;
    }
    return nightlyRate(pet.species, pet.weightKg);
  }

  /// Hitung tagihan. Bila [lockedRate] diisi, tarif itu yang dipakai.
  static Invoice calculate({
    required Species species,
    required double weightKg,
    required DateTime checkIn,
    required DateTime checkOut,
    int bathCount = 0,
    int? lockedRate,
  }) {
    return Invoice(
      nightlyRate: lockedRate ?? nightlyRate(species, weightKg),
      nights: nights(checkIn, checkOut),
      lateCheckoutNights: isLateCheckout(checkOut) ? 1 : 0,
      bathCount: bathCount,
    );
  }
}

/// Tagihan sebuah booking: memakai tarif yang dikunci dan waktu check-out
/// aktual (bila hewan sudah check-out).
Invoice invoiceForBooking(Booking booking, Pet pet) => PricingService.calculate(
      species: pet.species,
      weightKg: pet.weightKg,
      checkIn: booking.checkIn,
      checkOut: booking.effectiveCheckOut,
      bathCount: booking.bathCount,
      lockedRate: booking.nightlyRate,
    );
