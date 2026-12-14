import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../providers/pet_hotel_provider.dart';
import '../services/booking_rules.dart';
import '../services/pricing_service.dart';
import '../utils/date_helpers.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/invoice_card.dart';
import '../widgets/state_views.dart';
import '../widgets/neumorphic.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, this.booking});

  final Booking? booking;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bath;
  late final TextEditingController _notes;
  late DateTime _checkIn;
  late DateTime _checkOut;
  int? _petId;
  int? _cageId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    final today = dateOnly(DateTime.now());
    _checkIn = b?.checkIn ?? DateTime(today.year, today.month, today.day, 14);
    _checkOut =
        b?.checkOut ?? DateTime(today.year, today.month, today.day + 1, 11);
    _petId = b?.petId;
    _cageId = b?.cageId;
    _bath = TextEditingController(text: (b?.bathCount ?? 0).toString());
    _notes = TextEditingController(text: b?.notes ?? '');
  }

  @override
  void dispose() {
    _bath.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (BookingRules.validateDates(_checkIn, _checkOut) != null) return;
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await provider.saveBooking(Booking(
      id: widget.booking?.id,
      petId: _petId!,
      cageId: _cageId!,
      checkIn: _checkIn,
      checkOut: _checkOut,
      bathCount: int.parse(_bath.text.trim()),
      status: widget.booking?.status ?? BookingStatus.booked,
      notes: _notes.text.trim(),
      actualCheckOut: widget.booking?.actualCheckOut,
    ));
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final isEdit = widget.booking != null;

    if (p.pets.isEmpty || p.cages.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tambah Booking')),
        body: EmptyView(
          icon: Icons.info_outline,
          message: p.pets.isEmpty
              ? 'Tambahkan data hewan terlebih dahulu (tab Hewan).'
              : 'Tambahkan data kandang terlebih dahulu (tab Kandang).',
        ),
      );
    }

    final dateError = BookingRules.validateDates(_checkIn, _checkOut);
    final available = p.availableCages(_checkIn, _checkOut,
        ignoreBookingId: widget.booking?.id);
    final cageValue = available.any((c) => c.id == _cageId) ? _cageId : null;

    final pet = _petId == null ? null : p.petById(_petId!);
    Invoice? preview;
    if (pet != null && dateError == null) {
      preview = PricingService.calculate(
        species: pet.species,
        weightKg: pet.weightKg,
        checkIn: _checkIn,
        checkOut: _checkOut,
        bathCount: int.tryParse(_bath.text.trim()) ?? 0,
        lockedRate:
            PricingService.rateForBooking(existing: widget.booking, pet: pet),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Booking' : 'Tambah Booking')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _petId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Hewan',
              ),
              items: [
                for (final x in p.pets)
                  DropdownMenuItem<int>(
                    value: x.id!,
                    child: Text(
                      '${x.name} (${x.species.label}, ${formatWeight(x.weightKg)})'
                      '${x.vaccinated ? '' : ' - belum vaksin'}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _petId = v),
              validator: (v) {
                if (v == null) return 'Pilih hewan';
                final selected = p.petById(v);
                if (selected == null) return 'Hewan tidak ditemukan';
                return BookingRules.validatePetEligible(selected);
              },
            ),
            const SizedBox(height: 16),
            DateTimePickerField(
              label: 'Check-in',
              value: _checkIn,
              onChanged: (v) => setState(() => _checkIn = v),
            ),
            const SizedBox(height: 16),
            DateTimePickerField(
              label: 'Check-out',
              value: _checkOut,
              errorText: dateError,
              onChanged: (v) => setState(() => _checkOut = v),
            ),
            const SizedBox(height: 4),
            Text(
              'Check-out setelah pukul 12.00 dikenakan tambahan 1 malam.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              // Daftar kandang berubah mengikuti tanggal, jadi field dibuat
              // ulang setiap kali pilihan yang tersedia berubah.
              key: ValueKey(
                  'cage-${available.map((c) => c.id).join(',')}-$cageValue'),
              initialValue: cageValue,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Kandang (yang tersedia pada tanggal tersebut)',
                helperText: available.isEmpty
                    ? 'Tidak ada kandang kosong pada tanggal ini'
                    : null,
              ),
              items: [
                for (final c in available)
                  DropdownMenuItem<int>(value: c.id!, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _cageId = v),
              validator: (v) =>
                  v == null ? 'Pilih kandang yang tersedia' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bath,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Mandi tambahan (kali)',
                helperText: '${formatRupiah(PricingService.bathFee)} per kali',
              ),
              validator: validateBathCount,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: 8),
              InvoiceCard(invoice: preview, title: 'Perkiraan tagihan'),
            ],
            const SizedBox(height: 16),
            NeuButton(
              label: _saving ? 'Menyimpan...' : 'Simpan',
              icon: Icons.check,
              primary: true,
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
