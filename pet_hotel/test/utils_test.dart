import 'package:flutter_test/flutter_test.dart';
import 'package:pet_hotel/utils/formatters.dart';
import 'package:pet_hotel/utils/validators.dart';

void main() {
  group('formatRupiah', () {
    test('memakai titik sebagai pemisah ribuan', () {
      expect(formatRupiah(150000), 'Rp150.000');
      expect(formatRupiah(280000), 'Rp280.000');
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(1250000), 'Rp1.250.000');
    });
  });

  group('validator form', () {
    test('nama kosong atau terlalu pendek ditolak', () {
      expect(validateName('', 'Nama'), isNotNull);
      expect(validateName('A', 'Nama'), isNotNull);
      expect(validateName('Budi', 'Nama'), isNull);
    });

    test('nomor telepon harus format Indonesia', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('12345'), isNotNull);
      expect(validatePhone('081234567890'), isNull);
      expect(validatePhone('+6281234567890'), isNull);
    });

    test('berat harus angka positif yang masuk akal', () {
      expect(validateWeight(''), isNotNull);
      expect(validateWeight('abc'), isNotNull);
      expect(validateWeight('0'), isNotNull);
      expect(validateWeight('-3'), isNotNull);
      expect(validateWeight('500'), isNotNull);
      expect(validateWeight('12,5'), isNull);
      expect(validateWeight('4'), isNull);
    });

    test('jumlah mandi harus bilangan bulat 0..20', () {
      expect(validateBathCount(''), isNotNull);
      expect(validateBathCount('1.5'), isNotNull);
      expect(validateBathCount('-1'), isNotNull);
      expect(validateBathCount('21'), isNotNull);
      expect(validateBathCount('0'), isNull);
      expect(validateBathCount('2'), isNull);
    });
  });
}
