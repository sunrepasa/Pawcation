import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../models/daily_log.dart';
import '../providers/pet_hotel_provider.dart';
import '../services/booking_rules.dart';
import '../services/daily_report_service.dart';
import '../utils/formatters.dart';
import '../widgets/badges.dart';
import '../widgets/checkout_dialog.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/invoice_card.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'booking_form_screen.dart';
import 'daily_log_form_screen.dart';

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final int bookingId;

  Future<void> _changeStatus(
      BuildContext context, Booking booking, BookingStatus status) async {
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await provider.changeStatus(booking, status);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _checkOut(BuildContext context, Booking booking) async {
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final actual = await showCheckoutDialog(context, booking);
    if (actual == null) return;
    final error = await provider.checkOut(booking, actual);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Check-out berhasil dicatat.')),
    );
  }

  Future<void> _deleteBooking(BuildContext context, Booking booking) async {
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus booking?',
      message: 'Booking beserta catatan hariannya akan dihapus.',
    );
    if (!ok) return;
    navigator.pop();
    final error = await provider.deleteBooking(booking.id!);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Booking berhasil dihapus.')),
    );
  }

  Widget _info(NeuPalette p, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: p.textMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: p.text, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final neu = context.neu;
    final booking = p.bookingById(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Booking')),
        body: const EmptyView(
          icon: Icons.search_off,
          message: 'Booking tidak ditemukan.',
        ),
      );
    }

    final pet = p.petById(booking.petId);
    final owner = pet == null ? null : p.ownerById(pet.ownerId);
    final cage = p.cageById(booking.cageId);
    final invoice = p.invoiceFor(booking);
    final logs = p.logsFor(bookingId);
    final canAddLog = BookingRules.validateCanAddLog(booking.status) == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Booking'),
        actions: [
          NeuIconButton(
            tooltip: 'Ubah',
            icon: Icons.edit_outlined,
            size: 40,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => BookingFormScreen(booking: booking),
              ),
            ),
          ),
          const SizedBox(width: 14),
          NeuIconButton(
            tooltip: 'Hapus',
            icon: Icons.delete_outline,
            size: 40,
            color: neu.danger,
            onPressed: () => _deleteBooking(context, booking),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          NeuCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const NeuIconCircle(icon: Icons.pets, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        pet?.name ?? 'Hewan dihapus',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    StatusBadge(status: booking.status),
                  ],
                ),
                const SizedBox(height: 14),
                _info(
                  neu,
                  'Jenis',
                  pet == null
                      ? '-'
                      : '${pet.species.label}, ${formatWeight(pet.weightKg)}',
                ),
                _info(neu, 'Pemilik', owner?.name ?? '-'),
                _info(neu, 'Telepon', owner?.phone ?? '-'),
                _info(neu, 'Kandang', cage?.name ?? '-'),
                _info(neu, 'Check-in', formatDateTime(booking.checkIn)),
                _info(
                  neu,
                  booking.actualCheckOut == null
                      ? 'Check-out'
                      : 'Rencana keluar',
                  formatDateTime(booking.checkOut),
                ),
                if (booking.actualCheckOut != null)
                  _info(neu, 'Check-out aktual',
                      formatDateTime(booking.actualCheckOut!)),
                _info(neu, 'Mandi', '${booking.bathCount} kali'),
                if (booking.notes.isNotEmpty)
                  _info(neu, 'Catatan', booking.notes),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (booking.status == BookingStatus.booked)
            Row(
              children: [
                Expanded(
                  child: NeuButton(
                    label: 'Check-in',
                    icon: Icons.login,
                    primary: true,
                    expand: true,
                    onPressed: () => _changeStatus(
                        context, booking, BookingStatus.checkedIn),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: NeuButton(
                    label: 'Batalkan',
                    icon: Icons.cancel_outlined,
                    danger: true,
                    expand: true,
                    onPressed: () => _changeStatus(
                        context, booking, BookingStatus.cancelled),
                  ),
                ),
              ],
            ),
          if (booking.status == BookingStatus.checkedIn)
            NeuButton(
              label: 'Check-out',
              icon: Icons.logout,
              primary: true,
              expand: true,
              onPressed: () => _checkOut(context, booking),
            ),
          const SizedBox(height: 12),
          if (invoice != null) InvoiceCard(invoice: invoice),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Catatan Harian',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              NeuButton(
                label: 'Tambah',
                icon: Icons.add,
                compact: true,
                onPressed: canAddLog
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DailyLogFormScreen(bookingId: bookingId),
                          ),
                        )
                    : null,
              ),
            ],
          ),
          if (!canAddLog && booking.status == BookingStatus.booked)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Catatan harian bisa ditambah setelah hewan check-in.',
                style: TextStyle(color: neu.textMuted, fontSize: 13),
              ),
            ),
          const SizedBox(height: 8),
          if (logs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada catatan harian.',
                  style: TextStyle(color: neu.textMuted),
                ),
              ),
            )
          else
            for (final log in logs) _LogTile(log: log, bookingId: bookingId),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.log, required this.bookingId});

  final DailyLog log;
  final int bookingId;

  Future<void> _sendToOwner(BuildContext context) async {
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final booking = provider.bookingById(bookingId);
    final pet = booking == null ? null : provider.petById(booking.petId);
    if (pet == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Data hewan tidak ditemukan.')),
      );
      return;
    }
    final text = DailyReportService.buildMessage(
      pet: pet,
      owner: provider.ownerById(pet.ownerId),
      log: log,
    );
    try {
      await provider.photos.share(text: text, photoPath: log.photoPath);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal mengirim: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final neu = context.neu;
    return NeuCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => DailyLogFormScreen(bookingId: bookingId, log: log),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (log.hasPhoto) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(log.photoPath!),
                height: 170,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDateTime(log.date),
                  style: TextStyle(
                    color: neu.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${log.meal} - ${log.condition}',
                  style: TextStyle(color: neu.textMuted),
                ),
                if (log.notes.isNotEmpty)
                  Text(log.notes, style: TextStyle(color: neu.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              NeuButton(
                label: 'Kirim ke pemilik',
                icon: Icons.send,
                compact: true,
                onPressed: () => _sendToOwner(context),
              ),
              const Spacer(),
              NeuIconButton(
                tooltip: 'Hapus',
                icon: Icons.delete_outline,
                color: neu.danger,
                size: 38,
                onPressed: () => confirmAndDelete(
                  context,
                  what: 'catatan harian',
                  onDelete: () =>
                      context.read<PetHotelProvider>().deleteLog(log.id!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
