import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pet_hotel_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/neu_list_tile.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'owner_form_screen.dart';

class OwnerListTab extends StatelessWidget {
  const OwnerListTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PetHotelProvider>();
    final neu = context.neu;
    if (p.owners.isEmpty) {
      return const EmptyView(
        icon: Icons.person_off,
        message: 'Belum ada data pemilik.\nKetuk tombol Tambah untuk menambah.',
      );
    }
    return ListView.builder(
      padding: neuListPadding,
      itemCount: p.owners.length,
      itemBuilder: (context, i) {
        final owner = p.owners[i];
        final petCount = p.pets.where((x) => x.ownerId == owner.id).length;
        return NeuListTile(
          leading: const NeuIconCircle(icon: Icons.person),
          title: owner.name,
          subtitle: Text('${owner.phone} - $petCount hewan'),
          trailing: NeuIconButton(
            tooltip: 'Hapus',
            icon: Icons.delete_outline,
            color: neu.danger,
            size: 38,
            onPressed: () => confirmAndDelete(
              context,
              what: 'pemilik ${owner.name}',
              onDelete: () =>
                  context.read<PetHotelProvider>().deleteOwner(owner.id!),
            ),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => OwnerFormScreen(owner: owner),
            ),
          ),
        );
      },
    );
  }
}
