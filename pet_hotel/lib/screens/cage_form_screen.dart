import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cage.dart';
import '../providers/pet_hotel_provider.dart';
import '../utils/validators.dart';
import '../widgets/neumorphic.dart';

class CageFormScreen extends StatefulWidget {
  const CageFormScreen({super.key, this.cage});

  final Cage? cage;

  @override
  State<CageFormScreen> createState() => _CageFormScreenState();
}

class _CageFormScreenState extends State<CageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.cage?.name ?? '');
    _description = TextEditingController(text: widget.cage?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await provider.saveCage(Cage(
      id: widget.cage?.id,
      name: _name.text.trim(),
      description: _description.text.trim(),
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
    final isEdit = widget.cage != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Kandang' : 'Tambah Kandang')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama kandang',
                hintText: 'Contoh: Kandang 5',
              ),
              validator: (v) => validateRequired(v, 'Nama kandang'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
              ),
            ),
            const SizedBox(height: 24),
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
