import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pet.dart';
import '../providers/pet_hotel_provider.dart';
import '../utils/validators.dart';
import '../widgets/state_views.dart';
import '../widgets/neumorphic.dart';

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.pet});

  final Pet? pet;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _weight;
  int? _ownerId;
  Species _species = Species.cat;
  bool _vaccinated = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final pet = widget.pet;
    _name = TextEditingController(text: pet?.name ?? '');
    _weight =
        TextEditingController(text: pet == null ? '' : pet.weightKg.toString());
    _ownerId = pet?.ownerId;
    _species = pet?.species ?? Species.cat;
    _vaccinated = pet?.vaccinated ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await provider.savePet(Pet(
      id: widget.pet?.id,
      ownerId: _ownerId!,
      name: _name.text.trim(),
      species: _species,
      weightKg: parseWeight(_weight.text)!,
      vaccinated: _vaccinated,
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
    final isEdit = widget.pet != null;

    if (p.owners.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tambah Hewan')),
        body: const EmptyView(
          icon: Icons.person_add_alt,
          message: 'Tambahkan data pemilik terlebih dahulu\n(tab Pemilik).',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Hewan' : 'Tambah Hewan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _ownerId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Pemilik',
              ),
              items: [
                for (final o in p.owners)
                  DropdownMenuItem<int>(value: o.id!, child: Text(o.name)),
              ],
              onChanged: (v) => setState(() => _ownerId = v),
              validator: (v) => v == null ? 'Pilih pemilik' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama hewan',
              ),
              validator: (v) => validateName(v, 'Nama hewan'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Species>(
              initialValue: _species,
              decoration: const InputDecoration(
                labelText: 'Jenis',
              ),
              items: [
                for (final s in Species.values)
                  DropdownMenuItem<Species>(value: s, child: Text(s.label)),
              ],
              onChanged: (v) => setState(() => _species = v ?? Species.cat),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weight,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Berat (kg)',
              ),
              validator: validateWeight,
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 8),
            NeuCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sudah vaksin'),
                subtitle:
                    const Text('Hewan yang belum vaksin ditolak saat booking'),
                value: _vaccinated,
                onChanged: (v) => setState(() => _vaccinated = v),
              ),
            ),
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
