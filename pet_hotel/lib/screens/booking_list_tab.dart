import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pet_hotel_provider.dart';
import '../utils/formatters.dart';
import '../widgets/badges.dart';
import '../widgets/neu_list_tile.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'booking_detail_screen.dart';

class BookingListTab extends StatelessWidget {
  const BookingListTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final neu = context.neu;
    if (p.bookings.isEmpty) {
      return const EmptyView(
        icon: Icons.event_busy,
        message:
            'Belum ada booking.\nKetuk tombol Tambah untuk membuat booking.',
      );
    }
    return ListView.builder(
      padding: neuListPadding,
      itemCount: p.bookings.length,
      itemBuilder: (context, i) {
        final b = p.bookings[i];
        final pet = p.petById(b.petId);
        final cage = p.cageById(b.cageId);
        final invoice = p.invoiceFor(b);
        return NeuListTile(
          leading: const NeuIconCircle(icon: Icons.pets),
          title: pet?.name ?? 'Hewan dihapus',
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cage?.name ?? '-'),
              Text('${formatDate(b.checkIn)} - ${formatDate(b.checkOut)}'),
            ],
          ),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge(status: b.status),
              const SizedBox(height: 8),
              if (invoice != null)
                Text(
                  formatRupiah(invoice.total),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: neu.accent,
                  ),
                ),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => BookingDetailScreen(bookingId: b.id!),
            ),
          ),
        );
      },
    );
  }
}
