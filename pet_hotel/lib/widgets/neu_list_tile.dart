import 'package:flutter/material.dart';

import 'neumorphic.dart';

/// Baris daftar berbentuk kartu timbul.
class NeuListTile extends StatelessWidget {
  const NeuListTile({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.neu;
    return NeuCard(
      onTap: onTap,
      margin: const EdgeInsets.symmetric(vertical: 9),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  DefaultTextStyle.merge(
                    style: TextStyle(color: p.textMuted, fontSize: 13),
                    child: subtitle!,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Padding standar daftar: ruang untuk bayangan dan tombol Tambah.
const neuListPadding = EdgeInsets.fromLTRB(20, 8, 20, 96);
