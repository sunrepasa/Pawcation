import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/daily_log.dart';
import '../providers/pet_hotel_provider.dart';
import '../services/booking_rules.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/state_views.dart';
import '../widgets/neumorphic.dart';

class DailyLogFormScreen extends StatefulWidget {
  const DailyLogFormScreen({super.key, required this.bookingId, this.log});

  final int bookingId;
  final DailyLog? log;

  @override
  State<DailyLogFormScreen> createState() => _DailyLogFormScreenState();
}

class _DailyLogFormScreenState extends State<DailyLogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _notes;
  late DateTime _date;
  late String _meal;
  late String _condition;
  String? _photoPath;
  bool _saving = false;
  bool _picking = false;

  /// Foto baru yang belum tersimpan; dihapus bila form ditutup tanpa simpan.
  final List<String> _unsavedPhotos = [];

  @override
  void initState() {
    super.initState();
    final log = widget.log;
    _date = log?.date ?? DateTime.now();
    _meal = log?.meal ?? DailyLog.mealOptions.first;
    _condition = log?.condition ?? DailyLog.conditionOptions.first;
    _notes = TextEditingController(text: log?.notes ?? '');
    _photoPath = log?.photoPath;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _picking = true);
    try {
      final path = await provider.photos.pick(source);
      if (path != null && mounted) {
        setState(() => _photoPath = path);
        _unsavedPhotos.add(path);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _discardUnsaved({String? keep}) async {
    final photos = context.read<PetHotelProvider>().photos;
    for (final path in _unsavedPhotos) {
      if (path != keep) await photos.delete(path);
    }
    _unsavedPhotos.clear();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await provider.saveLog(DailyLog(
      id: widget.log?.id,
      bookingId: widget.bookingId,
      date: _date,
      meal: _meal,
      condition: _condition,
      notes: _notes.text.trim(),
      photoPath: _photoPath,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await _discardUnsaved(keep: _photoPath);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.log != null;
    final booking =
        context.watch<PetHotelProvider>().bookingById(widget.bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Catatan Harian')),
        body: const EmptyView(
          icon: Icons.search_off,
          message: 'Booking tidak ditemukan.',
        ),
      );
    }

    final dateError = BookingRules.validateLogDate(booking, _date);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _discardUnsaved(keep: null);
      },
      child: Scaffold(
        appBar: AppBar(
            title:
                Text(isEdit ? 'Ubah Catatan Harian' : 'Tambah Catatan Harian')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              DateTimePickerField(
                label: 'Waktu catatan',
                value: _date,
                errorText: dateError,
                onChanged: (v) => setState(() => _date = v),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _meal,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Makan',
                ),
                items: [
                  for (final m in DailyLog.mealOptions)
                    DropdownMenuItem<String>(value: m, child: Text(m)),
                ],
                onChanged: (v) => setState(() => _meal = v ?? _meal),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _condition,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kondisi',
                ),
                items: [
                  for (final c in DailyLog.conditionOptions)
                    DropdownMenuItem<String>(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _condition = v ?? _condition),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                ),
              ),
              const SizedBox(height: 8),
              Text('Foto harian (opsional)',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              _PhotoPreview(
                path: _photoPath,
                onRemove: () => setState(() => _photoPath = null),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: NeuButton(
                      label: 'Kamera',
                      icon: Icons.photo_camera,
                      expand: true,
                      onPressed: _picking
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: NeuButton(
                      label: 'Galeri',
                      icon: Icons.photo_library,
                      expand: true,
                      onPressed: _picking
                          ? null
                          : () => _pickPhoto(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              NeuButton(
                label: _saving ? 'Menyimpan...' : 'Simpan',
                icon: Icons.check,
                primary: true,
                expand: true,
                onPressed:
                    _saving || _picking || dateError != null ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.path, required this.onRemove});

  final String? path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) {
      final neu = context.neu;
      return NeuInset(
        radius: 18,
        depth: 4,
        child: SizedBox(
          height: 130,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: neu.textMuted, size: 34),
              const SizedBox(height: 8),
              Text('Belum ada foto', style: TextStyle(color: neu.textMuted)),
            ],
          ),
        ),
      );
    }
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.file(
            File(p),
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const SizedBox(
              height: 120,
              child: Center(child: Text('Foto tidak ditemukan')),
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: NeuIconButton(
            tooltip: 'Hapus foto',
            icon: Icons.close,
            size: 38,
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }
}
