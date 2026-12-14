import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/owner.dart';
import '../providers/pet_hotel_provider.dart';
import '../utils/validators.dart';
import '../widgets/neumorphic.dart';

class OwnerFormScreen extends StatefulWidget {
  const OwnerFormScreen({super.key, this.owner});

  final Owner? owner;

  @override
  State<OwnerFormScreen> createState() => _OwnerFormScreenState();
}

class _OwnerFormScreenState extends State<OwnerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.owner?.name ?? '');
    _phone = TextEditingController(text: widget.owner?.phone ?? '');
    _address = TextEditingController(text: widget.owner?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetHotelProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await provider.saveOwner(Owner(
      id: widget.owner?.id,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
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
    final isEdit = widget.owner != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Pemilik' : 'Tambah Pemilik')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama pemilik',
              ),
              validator: (v) => validateName(v, 'Nama pemilik'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor telepon',
                hintText: '081234567890',
              ),
              validator: validatePhone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alamat (opsional)',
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
