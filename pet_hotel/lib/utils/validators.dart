/// Validator form. Semua fungsi murni (tanpa widget) sehingga mudah diuji.
library;

String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) return '$label wajib diisi';
  return null;
}

String? validateName(String? value, String label) {
  final required = validateRequired(value, label);
  if (required != null) return required;
  if (value!.trim().length < 2) return '$label minimal 2 karakter';
  if (value.trim().length > 50) return '$label maksimal 50 karakter';
  return null;
}

String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Nomor telepon wajib diisi';
  if (!RegExp(r'^(\+62|62|0)8\d{8,11}$').hasMatch(v)) {
    return 'Nomor telepon tidak valid (contoh: 081234567890)';
  }
  return null;
}

double? parseWeight(String? value) {
  if (value == null) return null;
  return double.tryParse(value.trim().replaceAll(',', '.'));
}

String? validateWeight(String? value) {
  if (value == null || value.trim().isEmpty) return 'Berat wajib diisi';
  final w = parseWeight(value);
  if (w == null) return 'Berat harus berupa angka';
  if (w <= 0) return 'Berat harus lebih dari 0 kg';
  if (w > 100) return 'Berat tidak masuk akal (maksimal 100 kg)';
  return null;
}

String? validateBathCount(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Isi 0 jika tidak ada mandi tambahan';
  final n = int.tryParse(v);
  if (n == null) return 'Harus berupa bilangan bulat';
  if (n < 0) return 'Tidak boleh negatif';
  if (n > 20) return 'Maksimal 20 kali';
  return null;
}
