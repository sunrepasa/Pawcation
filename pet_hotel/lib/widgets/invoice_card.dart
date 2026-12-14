import 'package:flutter/material.dart';

import '../services/pricing_service.dart';
import '../utils/formatters.dart';
import 'neumorphic.dart';

class InvoiceCard extends StatelessWidget {
  const InvoiceCard({super.key, required this.invoice, this.title = 'Tagihan'});

  final Invoice invoice;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;

    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: TextStyle(color: p.textMuted)),
              ),
              Text(value, style: TextStyle(color: p.text)),
            ],
          ),
        );

    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: p.accent),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: p.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          row('Tarif per malam', formatRupiah(invoice.nightlyRate)),
          row(
            'Menginap (${invoice.nights} malam)',
            formatRupiah(invoice.accommodationTotal),
          ),
          if (invoice.lateCheckoutNights > 0)
            row(
              'Check-out lewat 12.00 (+1 malam)',
              formatRupiah(invoice.lateCheckoutTotal),
            ),
          if (invoice.bathCount > 0)
            row(
              'Mandi tambahan (${invoice.bathCount} x ${formatRupiah(PricingService.bathFee)})',
              formatRupiah(invoice.bathTotal),
            ),
          const SizedBox(height: 12),
          NeuInset(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      color: p.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  formatRupiah(invoice.total),
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
