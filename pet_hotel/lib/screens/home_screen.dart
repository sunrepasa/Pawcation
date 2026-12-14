import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pet_hotel_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/brand.dart';
import '../widgets/neumorphic.dart';
import '../widgets/state_views.dart';
import 'booking_form_screen.dart';
import 'booking_list_tab.dart';
import 'cage_form_screen.dart';
import 'cage_list_tab.dart';
import 'owner_form_screen.dart';
import 'owner_list_tab.dart';
import 'pet_form_screen.dart';
import 'pet_list_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _tabs = [
    NeuNavItem(Icons.event_note, 'Booking'),
    NeuNavItem(Icons.pets, 'Hewan'),
    NeuNavItem(Icons.person, 'Pemilik'),
    NeuNavItem(Icons.home_work, 'Kandang'),
  ];

  void _onAdd() {
    final Widget screen = switch (_index) {
      0 => const BookingFormScreen(),
      1 => const PetFormScreen(),
      2 => const OwnerFormScreen(),
      _ => const CageFormScreen(),
    };
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetHotelProvider>();
    final theme = context.watch<ThemeProvider>();
    final p = context.neu;

    final Widget body = switch (provider.state) {
      LoadState.loading => const LoadingView(showLogo: true),
      LoadState.error => ErrorView(
          message: provider.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: provider.load,
        ),
      LoadState.ready => IndexedStack(
          index: _index,
          children: const [
            BookingListTab(),
            PetListTab(),
            OwnerListTab(),
            CageListTab(),
          ],
        ),
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: Row(
          children: [
            const BrandEmblem(size: 46),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pawcation'),
                Text(
                  _tabs[_index].label,
                  style: TextStyle(
                    fontSize: 13,
                    color: p.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          NeuIconButton(
            icon: themeModeIcon(theme.mode),
            tooltip: 'Tema: ${themeModeLabel(theme.mode)} (ketuk untuk ganti)',
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await theme.cycle();
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(themeModeLabel(theme.mode)),
                  duration: const Duration(seconds: 1),
                ));
            },
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: body,
      floatingActionButton: provider.state == LoadState.ready
          ? NeuButton(
              label: 'Tambah',
              icon: Icons.add,
              primary: true,
              onPressed: _onAdd,
            )
          : null,
      bottomNavigationBar: NeuBottomNav(
        items: _tabs,
        index: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}
