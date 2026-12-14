<p align="center"><img src="docs/logo.png" width="220" alt="Logo Pawcation"></p>

# Pawcation - Aplikasi Penitipan Hewan (Pet Hotel)

- **Nama**: Gusti Ngurah Fajar Aditya Darma Putra
- **NIM**: 2401020086
- **Judul aplikasi**: Pawcation - Pet Hotel (Penitipan Hewan)

Aplikasi Flutter untuk usaha penitipan kucing dan anjing: mengatur data pemilik dan hewan,
booking check-in/check-out, kandang, catatan harian, dan tagihan.

## Fitur

1. Data pemilik dan hewan (jenis, berat, status vaksin) - CRUD
2. Booking check-in dan check-out - CRUD + status (Dipesan, Menginap, Selesai, Dibatalkan).
   Saat check-out, waktu jemput sebenarnya dicatat dan dipakai untuk tagihan.
3. Data kandang dan ketersediaan - CRUD, status "tersedia/terisi hari ini"; form booking hanya
   menampilkan kandang yang kosong pada tanggal yang dipilih
4. Catatan harian (makan, kondisi) - CRUD per booking, hanya untuk hewan yang sedang menginap
   dan tanggalnya harus di dalam masa menginap
5. Tagihan dengan layanan tambahan (mandi) - dihitung otomatis, ada perkiraan saat mengisi booking.
   Tarif per malam dikunci saat booking disimpan, jadi mengubah berat hewan tidak mengubah tagihan lama.
6. **Bonus - kirim foto harian ke pemilik**: catatan harian bisa diberi foto (kamera/galeri),
   lalu tombol *Kirim ke pemilik* membagikan foto + pesan kabar harian lewat WhatsApp atau aplikasi lain.

## Aturan bisnis

| Aturan | Implementasi |
| --- | --- |
| Tarif per malam: kucing Rp50.000, anjing < 10 kg Rp75.000, anjing >= 10 kg Rp120.000 | `PricingService.nightlyRate` |
| Jumlah malam = tanggal check-out - tanggal check-in | `PricingService.nights` |
| Check-out setelah pukul 12.00 tambah 1 malam | `PricingService.isLateCheckout` |
| Hewan yang belum vaksin ditolak | `BookingRules.validatePetEligible` |
| Mandi tambahan Rp40.000 per kali | `PricingService.bathFee` |
| Satu kandang hanya untuk satu hewan pada tanggal yang sama | `BookingRules.isCageAvailable` |

Aturan tambahan:

| Aturan | Implementasi |
| --- | --- |
| Tarif dikunci saat booking disimpan | `PricingService.rateForBooking` |
| Tagihan memakai waktu check-out aktual bila sudah check-out | `invoiceForBooking`, `Booking.effectiveCheckOut` |
| Check-out aktual minimal 1 malam setelah check-in | `BookingRules.validateActualCheckOut` |
| Catatan harian baru hanya saat status Menginap | `BookingRules.validateCanAddLog` |
| Tanggal catatan harus di dalam masa menginap | `BookingRules.validateLogDate` |
| Pesan kabar harian ke pemilik | `DailyReportService.buildMessage` |

Catatan: check-in pada hari yang sama dengan check-out booking lain di kandang yang sama
diperbolehkan. Hanya booking berstatus Dipesan/Menginap yang memakai kandang.
Check-out tepat pukul 12.00 belum dihitung terlambat; 12.01 sudah.

## Teknologi

- Flutter (stable terbaru), Dart 3
- State management: Provider
- Penyimpanan lokal: sqflite (SQLite), data tetap ada setelah aplikasi ditutup
- Navigasi: `Navigator`
- Foto & berbagi: image_picker, path_provider, share_plus
- Tampilan: gaya neumorphism warna coklat, mode terang / gelap / ikuti sistem
  (tombol di kanan atas, pilihan tersimpan dengan shared_preferences)
- Platform: Android dan iOS

## Struktur folder

```
lib/
  models/      Owner, Pet, Cage, Booking, DailyLog (fromMap / toMap)
  services/    pricing_service, booking_rules, daily_report_service (logika murni),
               database_service (SQLite), photo_service (foto & berbagi)
  providers/   pet_hotel_provider (data), theme_provider (mode terang/gelap)
  screens/     home (4 tab), form pemilik/hewan/kandang/booking/catatan, detail booking
  widgets/     neumorphic (komponen & palet), brand (tema terang/gelap & logo),
               state_views (loading/kosong/error), invoice_card, checkout_dialog, badges, dll
  utils/       validators, formatters, date_helpers
test/          unit test aturan bisnis, model, validator, dan widget test tagihan
assets/images/ logo dan ikon aplikasi
```

## Cara menjalankan

```bash
flutter pub get
flutter run          # Android emulator / perangkat
flutter test         # menjalankan unit test
flutter analyze      # analisis statis
flutter build apk --release   # APK ada di build/app/outputs/flutter-apk/app-release.apk
```

Catatan: sqflite berjalan di Android/iOS (bukan di Flutter web / desktop).

### iOS

Build iOS hanya bisa dilakukan di macOS dengan Xcode:

```bash
flutter pub get
cd ios && pod install && cd ..
flutter run -d <id-iphone>     # atau buka ios/Runner.xcworkspace di Xcode
flutter build ipa              # butuh akun Apple Developer untuk distribusi
```

Izin kamera dan galeri sudah ada di `ios/Runner/Info.plist`.

## Screenshot

Simpan screenshot ke folder `docs/screenshots/` dengan nama berikut:

| Daftar booking | Form booking |
| --- | --- |
| ![Daftar booking](docs/screenshots/booking_list.png) | ![Form booking](docs/screenshots/booking_form.png) |

| Detail + tagihan + catatan harian | Daftar kandang |
| --- | --- |
| ![Detail booking](docs/screenshots/booking_detail.png) | ![Kandang](docs/screenshots/cages.png) |

## Skenario uji manual (untuk video demo)

1. Tambah pemilik, lalu tambah hewan (coba kosongkan field untuk melihat validasi).
2. Buat booking kucing 3 malam -> tagihan Rp150.000.
3. Buat booking anjing 12 kg, 2 malam, mandi 1 kali -> Rp280.000.
4. Buat booking kucing 2 malam dengan check-out pukul 14.00 -> Rp150.000.
5. Tambah hewan dengan status belum vaksin, coba booking -> ditolak.
6. Booking kandang yang sama pada tanggal yang bertumpuk -> kandang tidak muncul / ditolak.
7. Check-in, tambah catatan harian dengan foto, tekan *Kirim ke pemilik*.
   Ganti mode terang/gelap lewat tombol di kanan atas.
8. Check-out dengan memilih waktu jemput (coba lewat pukul 12.00 -> tambah 1 malam).
9. Ubah dan hapus data.
10. Tutup aplikasi lalu buka lagi -> data masih ada.
