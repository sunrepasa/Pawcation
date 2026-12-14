import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/models/pet.dart';
import 'package:pet_hotel/services/pricing_service.dart';

void main() {
  group('PricingService - contoh uji dari soal', () {
    test('Kucing 3 malam = Rp150.000', () {
      final invoice = PricingService.calculate(
        species: Species.cat,
        weightKg: 4,
        checkIn: DateTime(2026, 12, 1, 14, 0),
        checkOut: DateTime(2026, 12, 4, 10, 0),
      );
      expect(invoice.nights, 3);
      expect(invoice.total, 150000);
    });

    test('Anjing 12 kg, 2 malam, mandi 1 kali = Rp280.000', () {
      final invoice = PricingService.calculate(
        species: Species.dog,
        weightKg: 12,
        checkIn: DateTime(2026, 12, 1, 14, 0),
        checkOut: DateTime(2026, 12, 3, 10, 0),
        bathCount: 1,
      );
      expect(invoice.total, 280000);
    });

    test('Kucing 2 malam, check-out pukul 14.00 = Rp150.000 (tambah 1 malam)',
        () {
      final invoice = PricingService.calculate(
        species: Species.cat,
        weightKg: 4,
        checkIn: DateTime(2026, 12, 1, 14, 0),
        checkOut: DateTime(2026, 12, 3, 14, 0),
      );
      expect(invoice.lateCheckoutNights, 1);
      expect(invoice.billableNights, 3);
      expect(invoice.total, 150000);
    });
  });

  group('PricingService - tarif', () {
    test('tarif kucing selalu Rp50.000', () {
      expect(PricingService.nightlyRate(Species.cat, 2), 50000);
      expect(PricingService.nightlyRate(Species.cat, 15), 50000);
    });

    test('anjing di bawah 10 kg Rp75.000, 10 kg atau lebih Rp120.000', () {
      expect(PricingService.nightlyRate(Species.dog, 9.9), 75000);
      expect(PricingService.nightlyRate(Species.dog, 10), 120000);
      expect(PricingService.nightlyRate(Species.dog, 25), 120000);
    });
  });

  group('PricingService - check-out terlambat', () {
    test('tepat pukul 12.00 belum terlambat', () {
      expect(
          PricingService.isLateCheckout(DateTime(2026, 12, 3, 12, 0)), false);
    });

    test('pukul 12.01 sudah terlambat', () {
      expect(PricingService.isLateCheckout(DateTime(2026, 12, 3, 12, 1)), true);
    });

    test('pukul 11.59 belum terlambat', () {
      expect(
          PricingService.isLateCheckout(DateTime(2026, 12, 3, 11, 59)), false);
    });
  });

  group('PricingService - jumlah malam', () {
    test('dihitung dari selisih tanggal, jam diabaikan', () {
      expect(
        PricingService.nights(
            DateTime(2026, 12, 1, 23, 0), DateTime(2026, 12, 2, 1, 0)),
        1,
      );
    });

    test('tidak pernah negatif', () {
      expect(
        PricingService.nights(DateTime(2026, 12, 5), DateTime(2026, 12, 1)),
        0,
      );
    });
  });
}
