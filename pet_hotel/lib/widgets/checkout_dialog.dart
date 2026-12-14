import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/booking_rules.dart';
import '../services/pricing_service.dart';
import 'date_time_picker_field.dart';
import 'neumorphic.dart';

/// Dialog untuk mencatat waktu check-out sebenarnya.
/// Mengembalikan waktu yang dipilih, atau null bila dibatalkan.
Future<DateTime?> showCheckoutDialog(BuildContext context, Booking booking) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _CheckoutDialog(booking: booking),
  );
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog({required this.booking});

  final Booking booking;

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  late DateTime _value;

  @override
  void initState() {
    super.initState();
    // Bawaan: waktu sekarang. Bila sekarang belum lewat 1 malam dari check-in
    // (misalnya data contoh bertanggal di masa depan), pakai rencana check-out.
    final now = DateTime.now();
    final nowValid =
        BookingRules.validateActualCheckOut(widget.booking, now) == null;
    _value = nowValid ? now : widget.booking.checkOut;
  }

  @override
  Widget build(BuildContext context) {
    final error = BookingRules.validateActualCheckOut(widget.booking, _value);
    final late = PricingService.isLateCheckout(_value);
    return AlertDialog(
      title: const Text('Check-out'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Waktu hewan dijemput pemilik:'),
          const SizedBox(height: 12),
          DateTimePickerField(
            label: 'Waktu check-out',
            value: _value,
            errorText: error,
            onChanged: (v) => setState(() => _value = v),
          ),
          if (error == null && late) ...[
            const SizedBox(height: 8),
            Text(
              'Lewat pukul 12.00: dikenakan tambahan 1 malam.',
              style: TextStyle(color: context.neu.danger),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      actions: [
        NeuButton(
          label: 'Batal',
          compact: true,
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 8),
        NeuButton(
          label: 'Check-out',
          compact: true,
          primary: true,
          onPressed:
              error == null ? () => Navigator.pop(context, _value) : null,
        ),
      ],
    );
  }
}
