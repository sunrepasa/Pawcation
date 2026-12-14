import 'package:flutter/material.dart';

import 'neumorphic.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Hapus',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      actions: [
        NeuButton(
          label: 'Batal',
          compact: true,
          onPressed: () => Navigator.pop(ctx, false),
        ),
        const SizedBox(width: 8),
        NeuButton(
          label: confirmLabel,
          compact: true,
          danger: true,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Konfirmasi lalu hapus; hasilnya (berhasil / pesan error) tampil di SnackBar.
Future<void> confirmAndDelete(
  BuildContext context, {
  required String what,
  required Future<String?> Function() onDelete,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showConfirmDialog(
    context,
    title: 'Hapus $what?',
    message: 'Data yang dihapus tidak dapat dikembalikan.',
  );
  if (!ok) return;
  final error = await onDelete();
  messenger.showSnackBar(
    SnackBar(content: Text(error ?? '$what berhasil dihapus.')),
  );
}
