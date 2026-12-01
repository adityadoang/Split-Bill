// Widget chip untuk menampilkan peserta patungan beserta tombol hapus.

import 'package:flutter/material.dart';

/// Menampilkan nama peserta dalam bentuk InputChip dengan inisial avatar.
class ParticipantChip extends StatelessWidget {
  final String name;
  final VoidCallback onDeleted;
  final bool selected;

  const ParticipantChip({
    super.key,
    required this.name,
    required this.onDeleted,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return InputChip(
      avatar: CircleAvatar(
        child: Text(initial),
      ),
      label: Text(name),
      selected: selected,
      onDeleted: onDeleted,
      deleteButtonTooltipMessage: 'Hapus peserta',
    );
  }
}
