import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pet_hotel_provider.dart';
import '../utils/formatters.dart';
import '../widgets/badges.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/neu_list_tile.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'pet_form_screen.dart';

class PetListTab extends StatelessWidget {
  const PetListTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final neu = context.neu;
    if (p.pets.isEmpty) {
      return const EmptyView(
        icon: Icons.pets,
        message: 'Belum ada data hewan.\nTambahkan pemilik, lalu hewannya.',
      );
    }
    return ListView.builder(
      padding: neuListPadding,
      itemCount: p.pets.length,
      itemBuilder: (context, i) {
        final pet = p.pets[i];
        final owner = p.ownerById(pet.ownerId);
        return NeuListTile(
          leading: const NeuIconCircle(icon: Icons.pets),
          title: pet.name,
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${pet.species.label} - ${formatWeight(pet.weightKg)} - '
                '${owner?.name ?? '-'}',
              ),
              const SizedBox(height: 8),
              LabelBadge(
                text: pet.vaccinated ? 'Sudah vaksin' : 'Belum vaksin',
                color: pet.vaccinated ? neu.success : neu.danger,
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
              what: 'hewan ${pet.name}',
              onDelete: () =>
                  context.read<PetHotelProvider>().deletePet(pet.id!),
            ),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => PetFormScreen(pet: pet)),
          ),
        );
      },
    );
  }
}
