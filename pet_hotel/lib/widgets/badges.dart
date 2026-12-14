import 'package:flutter/material.dart';

import '../models/booking.dart';
import 'neumorphic.dart';

/// Label kecil cekung dengan titik warna.
class LabelBadge extends StatelessWidget {
  const LabelBadge({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return NeuInset(
      radius: 12,
      depth: 2,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    final color = switch (status) {
      BookingStatus.booked => p.info,
      BookingStatus.checkedIn => p.success,
      BookingStatus.checkedOut => p.textMuted,
      BookingStatus.cancelled => p.danger,
    };
    return LabelBadge(text: status.label, color: color);
  }
}
