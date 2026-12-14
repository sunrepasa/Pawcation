import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pet_hotel_provider.dart';
import '../widgets/badges.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/neu_list_tile.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'cage_form_screen.dart';

class CageListTab extends StatelessWidget {
  const CageListTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final neu = context.neu;
    if (p.cages.isEmpty) {
      return const EmptyView(
        icon: Icons.home_work_outlined,
        message: 'Belum ada kandang.\nKetuk tombol Tambah untuk menambah.',
      );
    }
    return ListView.builder(
      padding: neuListPadding,
      itemCount: p.cages.length,
      itemBuilder: (context, i) {
        final cage = p.cages[i];
        final free = p.isCageFreeToday(cage.id!);
        return NeuListTile(
          leading: const NeuIconCircle(icon: Icons.home_work),
          title: cage.name,
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cage.description.isNotEmpty) Text(cage.description),
              const SizedBox(height: 8),
              LabelBadge(
                text: free ? 'Tersedia hari ini' : 'Terisi hari ini',
                color: free ? neu.success : neu.info,
              ),
            ],
          ),
          trailing: NeuIconButton(
            tooltip: 'Hapus',
            icon: Icons.delete_outline,
            color: neu.danger,
            size: 38,
            onPressed: () => confirmAndDelete(
              context,
              what: cage.name,
              onDelete: () =>
                  context.read<PetHotelProvider>().deleteCage(cage.id!),
            ),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => CageFormScreen(cage: cage)),
          ),
        );
      },
    );
  }
}
