import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/models/booking.dart';
import 'package:pet_hotel/models/cage.dart';
import 'package:pet_hotel/models/daily_log.dart';
import 'package:pet_hotel/models/owner.dart';
import 'package:pet_hotel/models/pet.dart';

void main() {
  test('Owner: toMap lalu fromMap menghasilkan data yang sama', () {
    const owner =
        Owner(id: 1, name: 'Budi', phone: '081234567890', address: 'Denpasar');
    final copy = Owner.fromMap(owner.toMap());
    expect(copy.id, 1);
    expect(copy.name, 'Budi');
    expect(copy.phone, '081234567890');
    expect(copy.address, 'Denpasar');
  });

  test('Pet: boolean vaksin disimpan sebagai 1/0 dan jenis sebagai nama enum',
      () {
    const pet = Pet(
      id: 2,
      ownerId: 1,
      name: 'Rex',
      species: Species.dog,
      weightKg: 12.5,
      vaccinated: true,
    );
    final map = pet.toMap();
    expect(map['vaccinated'], 1);
    expect(map['species'], 'dog');

    final copy = Pet.fromMap(map);
    expect(copy.species, Species.dog);
    expect(copy.weightKg, 12.5);
    expect(copy.vaccinated, true);
  });

  test('Cage: toMap lalu fromMap', () {
    const cage = Cage(id: 3, name: 'Kandang 3', description: 'Besar');
    final copy = Cage.fromMap(cage.toMap());
    expect(copy.name, 'Kandang 3');
    expect(copy.description, 'Besar');
  });

  test('Booking: tanggal dan status tersimpan dengan benar', () {
    final booking = Booking(
      id: 4,
      petId: 2,
      cageId: 3,
      checkIn: DateTime(2026, 12, 1, 14, 0),
      checkOut: DateTime(2026, 12, 3, 10, 30),
      bathCount: 2,
      status: BookingStatus.checkedIn,
      notes: 'Alergi ayam',
    );
    final copy = Booking.fromMap(booking.toMap());
    expect(copy.checkIn, DateTime(2026, 12, 1, 14, 0));
    expect(copy.checkOut, DateTime(2026, 12, 3, 10, 30));
    expect(copy.bathCount, 2);
    expect(copy.status, BookingStatus.checkedIn);
    expect(copy.notes, 'Alergi ayam');
  });

  test('Booking: hanya status Dipesan dan Menginap yang memakai kandang', () {
    expect(BookingStatus.booked.isActive, true);
    expect(BookingStatus.checkedIn.isActive, true);
    expect(BookingStatus.checkedOut.isActive, false);
    expect(BookingStatus.cancelled.isActive, false);
  });

  test('DailyLog: toMap lalu fromMap', () {
    final log = DailyLog(
      id: 5,
      bookingId: 4,
      date: DateTime(2026, 12, 2, 8, 0),
      meal: 'Makan habis',
      condition: 'Sehat dan aktif',
      notes: 'Main bola',
    );
    final copy = DailyLog.fromMap(log.toMap());
    expect(copy.bookingId, 4);
    expect(copy.meal, 'Makan habis');
    expect(copy.date, DateTime(2026, 12, 2, 8, 0));
  });

  test('toMap tidak menyertakan id bila belum disimpan (auto increment)', () {
    const owner = Owner(name: 'Ani', phone: '081234567890');
    expect(owner.toMap().containsKey('id'), false);
  });
}
