import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/models/booking.dart';
import 'package:pet_hotel/models/daily_log.dart';
import 'package:pet_hotel/models/owner.dart';
import 'package:pet_hotel/models/pet.dart';
import 'package:pet_hotel/services/booking_rules.dart';
import 'package:pet_hotel/services/daily_report_service.dart';
import 'package:pet_hotel/services/pricing_service.dart';
import 'package:pet_hotel/widgets/invoice_card.dart';

const _rex9kg = Pet(
  id: 1,
  ownerId: 1,
  name: 'Rex',
  species: Species.dog,
  weightKg: 9,
  vaccinated: true,
);

Booking _booking({
  BookingStatus status = BookingStatus.checkedIn,
  int? nightlyRate,
  DateTime? actualCheckOut,
}) =>
    Booking(
      id: 10,
      petId: 1,
      cageId: 1,
      checkIn: DateTime(2026, 12, 1, 14),
      checkOut: DateTime(2026, 12, 3, 10),
      status: status,
      nightlyRate: nightlyRate,
      actualCheckOut: actualCheckOut,
    );

void main() {
  group('Tarif dikunci saat booking disimpan', () {
    test('booking baru memakai tarif hewan saat ini', () {
      expect(PricingService.rateForBooking(pet: _rex9kg), 75000);
    });

    test('berat hewan berubah tidak mengubah tarif booking lama', () {
      final old = _booking(nightlyRate: 75000);
      final rexNow12kg = Pet(
        id: 1,
        ownerId: 1,
        name: 'Rex',
        species: Species.dog,
        weightKg: 12,
        vaccinated: true,
      );
      expect(
        PricingService.rateForBooking(existing: old, pet: rexNow12kg),
        75000,
      );
      expect(invoiceForBooking(old, rexNow12kg).total, 150000);
    });

    test('hewan pada booking diganti -> tarif dihitung ulang', () {
      final old = _booking(nightlyRate: 75000);
      const otherDog = Pet(
        id: 2,
        ownerId: 1,
        name: 'Bruno',
        species: Species.dog,
        weightKg: 20,
        vaccinated: true,
      );
      expect(
        PricingService.rateForBooking(existing: old, pet: otherDog),
        120000,
      );
    });
  });

  group('Check-out aktual', () {
    test('check-out aktual pukul 14.00 menambah 1 malam pada tagihan', () {
      final b = _booking(
        nightlyRate: 75000,
        actualCheckOut: DateTime(2026, 12, 3, 14),
      );
      final invoice = invoiceForBooking(b, _rex9kg);
      expect(invoice.lateCheckoutNights, 1);
      expect(invoice.total, 225000);
    });

    test('tanpa check-out aktual, tagihan memakai rencana check-out', () {
      expect(invoiceForBooking(_booking(), _rex9kg).total, 150000);
    });

    test('check-out aktual di hari check-in ditolak', () {
      expect(
        BookingRules.validateActualCheckOut(
            _booking(), DateTime(2026, 12, 1, 20)),
        isNotNull,
      );
      expect(
        BookingRules.validateActualCheckOut(
            _booking(), DateTime(2026, 12, 2, 9)),
        isNull,
      );
    });
  });

  group('Catatan harian', () {
    test('hanya bisa ditambah saat status Menginap', () {
      expect(BookingRules.validateCanAddLog(BookingStatus.checkedIn), isNull);
      expect(BookingRules.validateCanAddLog(BookingStatus.booked), isNotNull);
      expect(
          BookingRules.validateCanAddLog(BookingStatus.cancelled), isNotNull);
      expect(
          BookingRules.validateCanAddLog(BookingStatus.checkedOut), isNotNull);
    });

    test('tanggal harus di dalam masa menginap', () {
      final b = _booking();
      expect(
          BookingRules.validateLogDate(b, DateTime(2026, 12, 1, 18)), isNull);
      expect(BookingRules.validateLogDate(b, DateTime(2026, 12, 3, 8)), isNull);
      expect(BookingRules.validateLogDate(b, DateTime(2026, 11, 30, 8)),
          isNotNull);
      expect(
          BookingRules.validateLogDate(b, DateTime(2026, 12, 4, 8)), isNotNull);
    });

    test('batas akhir mengikuti check-out aktual bila ada', () {
      final b = _booking(actualCheckOut: DateTime(2026, 12, 4, 9));
      expect(BookingRules.validateLogDate(b, DateTime(2026, 12, 4, 8)), isNull);
    });
  });

  group('Bonus: pesan kabar harian ke pemilik', () {
    test('memuat nama pemilik, hewan, makan, kondisi, dan foto', () {
      final msg = DailyReportService.buildMessage(
        pet: _rex9kg,
        owner: const Owner(id: 1, name: 'Budi', phone: '081234567890'),
        log: DailyLog(
          bookingId: 10,
          date: DateTime(2026, 12, 2, 8, 30),
          meal: 'Makan habis',
          condition: 'Sehat dan aktif',
          notes: 'Main bola',
          photoPath: '/data/foto.jpg',
        ),
      );
      expect(msg, contains('Halo Kak Budi'));
      expect(msg, contains('Rex'));
      expect(msg, contains('02/12/2026 08.30'));
      expect(msg, contains('Makan: Makan habis'));
      expect(msg, contains('Kondisi: Sehat dan aktif'));
      expect(msg, contains('Catatan: Main bola'));
      expect(msg, contains('Foto terlampir'));
    });

    test('tanpa foto dan catatan, baris tersebut tidak muncul', () {
      final msg = DailyReportService.buildMessage(
        pet: _rex9kg,
        log: DailyLog(
          bookingId: 10,
          date: DateTime(2026, 12, 2, 8),
          meal: 'Makan sebagian',
          condition: 'Lesu',
        ),
      );
      expect(msg, startsWith('Halo,'));
      expect(msg, isNot(contains('Catatan:')));
      expect(msg, isNot(contains('Foto terlampir')));
    });
  });

  group('Model: kolom baru', () {
    test('Booking menyimpan tarif terkunci dan check-out aktual', () {
      final b = _booking(
        nightlyRate: 75000,
        actualCheckOut: DateTime(2026, 12, 3, 14, 15),
      );
      final copy = Booking.fromMap(b.toMap());
      expect(copy.nightlyRate, 75000);
      expect(copy.actualCheckOut, DateTime(2026, 12, 3, 14, 15));
      expect(copy.effectiveCheckOut, DateTime(2026, 12, 3, 14, 15));
    });

    test('data lama tanpa kolom baru tetap terbaca', () {
      final map = _booking().toMap()
        ..remove('nightly_rate')
        ..remove('actual_check_out');
      final copy = Booking.fromMap(map);
      expect(copy.nightlyRate, isNull);
      expect(copy.actualCheckOut, isNull);
    });

    test('DailyLog menyimpan lokasi foto', () {
      final log = DailyLog(
        bookingId: 1,
        date: DateTime(2026, 12, 2),
        meal: 'Makan habis',
        condition: 'Sehat dan aktif',
        photoPath: '/data/foto.jpg',
      );
      final copy = DailyLog.fromMap(log.toMap());
      expect(copy.photoPath, '/data/foto.jpg');
      expect(copy.hasPhoto, true);
    });
  });

  testWidgets('InvoiceCard menampilkan rincian dan total', (tester) async {
    final invoice = PricingService.calculate(
      species: Species.dog,
      weightKg: 12,
      checkIn: DateTime(2026, 12, 1, 14),
      checkOut: DateTime(2026, 12, 3, 10),
      bathCount: 1,
    );
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: InvoiceCard(invoice: invoice))),
    );
    expect(find.text('Rp280.000'), findsOneWidget);
    expect(find.text('Menginap (2 malam)'), findsOneWidget);
  });
}
