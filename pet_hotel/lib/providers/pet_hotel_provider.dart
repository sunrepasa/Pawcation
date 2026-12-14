import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/cage.dart';
import '../models/daily_log.dart';
import '../models/owner.dart';
import '../models/pet.dart';
import '../services/booking_rules.dart';
import '../services/database_service.dart';
import '../services/photo_service.dart';
import '../services/pricing_service.dart';
import '../utils/date_helpers.dart';

enum LoadState { loading, ready, error }

/// State management (Provider). Aturan bisnis ada di services/, bukan di sini.
/// Semua method simpan/hapus mengembalikan pesan error (String) atau null bila berhasil.
class PetHotelProvider extends ChangeNotifier {
  PetHotelProvider(this._db, {PhotoService? photos})
      : photos = photos ?? PhotoService();

  final DatabaseService _db;

  /// Foto catatan harian (ambil, hapus, bagikan).
  final PhotoService photos;

  LoadState state = LoadState.loading;
  String? errorMessage;

  List<Owner> owners = const [];
  List<Pet> pets = const [];
  List<Cage> cages = const [];
  List<Booking> bookings = const [];
  List<DailyLog> logs = const [];

  // ---------- Memuat data ----------

  Future<void> load() async {
    state = LoadState.loading;
    errorMessage = null;
    notifyListeners();
    try {
      await _refresh();
      state = LoadState.ready;
    } catch (e) {
      state = LoadState.error;
      errorMessage = 'Gagal memuat data: $e';
    }
    notifyListeners();
  }

  Future<void> _refresh() async {
    final o = await _db.queryAll(DatabaseService.tOwners,
        orderBy: 'name COLLATE NOCASE');
    final p = await _db.queryAll(DatabaseService.tPets,
        orderBy: 'name COLLATE NOCASE');
    final c = await _db.queryAll(DatabaseService.tCages, orderBy: 'name');
    final b =
        await _db.queryAll(DatabaseService.tBookings, orderBy: 'check_in DESC');
    final l = await _db.queryAll(DatabaseService.tLogs, orderBy: 'date DESC');
    owners = o.map(Owner.fromMap).toList();
    pets = p.map(Pet.fromMap).toList();
    cages = c.map(Cage.fromMap).toList();
    bookings = b.map(Booking.fromMap).toList();
    logs = l.map(DailyLog.fromMap).toList();
  }

  Future<String?> _write(Future<String?> Function() action) async {
    try {
      final error = await action();
      if (error != null) return error;
      await _refresh();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Gagal menyimpan data: $e';
    }
  }

  Future<void> _upsert(
      String table, int? id, Map<String, Object?> values) async {
    if (id == null) {
      await _db.insert(table, values);
    } else {
      await _db.update(table, values, id);
    }
  }

  // ---------- Pencarian ----------

  Owner? ownerById(int id) {
    for (final o in owners) {
      if (o.id == id) return o;
    }
    return null;
  }

  Pet? petById(int id) {
    for (final p in pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  Cage? cageById(int id) {
    for (final c in cages) {
      if (c.id == id) return c;
    }
    return null;
  }

  Booking? bookingById(int id) {
    for (final b in bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<DailyLog> logsFor(int bookingId) =>
      logs.where((l) => l.bookingId == bookingId).toList();

  // ---------- Kandang & tagihan ----------

  List<Cage> availableCages(DateTime checkIn, DateTime checkOut,
      {int? ignoreBookingId}) {
    return cages
        .where((c) => BookingRules.isCageAvailable(
              cageId: c.id!,
              checkIn: checkIn,
              checkOut: checkOut,
              bookings: bookings,
              ignoreBookingId: ignoreBookingId,
            ))
        .toList();
  }

  bool isCageFreeToday(int cageId) {
    final today = dateOnly(DateTime.now());
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    return BookingRules.isCageAvailable(
      cageId: cageId,
      checkIn: today,
      checkOut: tomorrow,
      bookings: bookings,
    );
  }

  Invoice? invoiceFor(Booking booking) {
    final pet = petById(booking.petId);
    if (pet == null) return null;
    return invoiceForBooking(booking, pet);
  }

  // ---------- Pemilik ----------

  Future<String?> saveOwner(Owner owner) => _write(() async {
        await _upsert(DatabaseService.tOwners, owner.id, owner.toMap());
        return null;
      });

  Future<String?> deleteOwner(int id) => _write(() async {
        if (pets.any((p) => p.ownerId == id)) {
          return 'Pemilik masih memiliki data hewan. Hapus hewannya dulu.';
        }
        await _db.delete(DatabaseService.tOwners, id);
        return null;
      });

  // ---------- Hewan ----------

  Future<String?> savePet(Pet pet) => _write(() async {
        await _upsert(DatabaseService.tPets, pet.id, pet.toMap());
        return null;
      });

  Future<String?> deletePet(int id) => _write(() async {
        if (bookings.any((b) => b.petId == id)) {
          return 'Hewan masih memiliki data booking. Hapus bookingnya dulu.';
        }
        await _db.delete(DatabaseService.tPets, id);
        return null;
      });

  // ---------- Kandang ----------

  Future<String?> saveCage(Cage cage) => _write(() async {
        final duplicate = cages.any((c) =>
            c.id != cage.id &&
            c.name.toLowerCase() == cage.name.trim().toLowerCase());
        if (duplicate) return 'Nama kandang sudah dipakai.';
        await _upsert(DatabaseService.tCages, cage.id, cage.toMap());
        return null;
      });

  Future<String?> deleteCage(int id) => _write(() async {
        if (bookings.any((b) => b.cageId == id)) {
          return 'Kandang masih dipakai data booking, tidak bisa dihapus.';
        }
        await _db.delete(DatabaseService.tCages, id);
        return null;
      });

  // ---------- Booking ----------

  Future<String?> saveBooking(Booking booking) => _write(() async {
        final pet = petById(booking.petId);
        if (pet == null) return 'Hewan tidak ditemukan.';

        final dateError =
            BookingRules.validateDates(booking.checkIn, booking.checkOut);
        if (dateError != null) return dateError;

        if (booking.status.isActive) {
          final petError = BookingRules.validatePetEligible(pet);
          if (petError != null) return petError;

          final free = BookingRules.isCageAvailable(
            cageId: booking.cageId,
            checkIn: booking.checkIn,
            checkOut: booking.checkOut,
            bookings: bookings,
            ignoreBookingId: booking.id,
          );
          if (!free) {
            return 'Kandang sudah dipakai hewan lain pada tanggal tersebut.';
          }
        }

        final existing = booking.id == null ? null : bookingById(booking.id!);
        final locked = booking.copyWith(
          nightlyRate:
              PricingService.rateForBooking(existing: existing, pet: pet),
        );
        await _upsert(DatabaseService.tBookings, locked.id, locked.toMap());
        return null;
      });

  Future<String?> changeStatus(Booking booking, BookingStatus status) =>
      saveBooking(booking.copyWith(status: status));

  /// Check-out: simpan waktu check-out sebenarnya lalu ubah status ke Selesai.
  Future<String?> checkOut(Booking booking, DateTime actual) {
    final error = BookingRules.validateActualCheckOut(booking, actual);
    if (error != null) return Future.value(error);
    return saveBooking(booking.copyWith(
      status: BookingStatus.checkedOut,
      actualCheckOut: actual,
    ));
  }

  Future<String?> deleteBooking(int id) => _write(() async {
        final photoPaths = logsFor(id).map((l) => l.photoPath).toList();
        await _db.deleteWhere(DatabaseService.tLogs, 'booking_id = ?', [id]);
        await _db.delete(DatabaseService.tBookings, id);
        for (final path in photoPaths) {
          await photos.delete(path);
        }
        return null;
      });

  // ---------- Catatan harian ----------

  DailyLog? logById(int id) {
    for (final l in logs) {
      if (l.id == id) return l;
    }
    return null;
  }

  Future<String?> saveLog(DailyLog log) => _write(() async {
        final booking = bookingById(log.bookingId);
        if (booking == null) return 'Booking tidak ditemukan.';
        if (log.id == null) {
          final statusError = BookingRules.validateCanAddLog(booking.status);
          if (statusError != null) return statusError;
        }
        final dateError = BookingRules.validateLogDate(booking, log.date);
        if (dateError != null) return dateError;

        final oldPhoto = log.id == null ? null : logById(log.id!)?.photoPath;
        await _upsert(DatabaseService.tLogs, log.id, log.toMap());
        if (oldPhoto != null && oldPhoto != log.photoPath) {
          await photos.delete(oldPhoto);
        }
        return null;
      });

  Future<String?> deleteLog(int id) => _write(() async {
        final photoPath = logById(id)?.photoPath;
        await _db.delete(DatabaseService.tLogs, id);
        await photos.delete(photoPath);
        return null;
      });
}
