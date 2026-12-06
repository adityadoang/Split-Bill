// Widget chip untuk menampilkan peserta patungan dengan gaya Stitch Design.

import 'package:flutter/material.dart';

/// Preset warna aksen avatar peserta sesuai design system Stitch.
class ParticipantAvatarColors {
  final Color bg;
  final Color text;

  const ParticipantAvatarColors(this.bg, this.text);

  static const List<ParticipantAvatarColors> palette = [
    ParticipantAvatarColors(Color(0xFFFFB68F), Color(0xFF592A0D)), // Coral
    ParticipantAvatarColors(Color(0xFFBDEED2), Color(0xFF103F2C)), // Soft Green
    ParticipantAvatarColors(Color(0xFFC9F249), Color(0xFF103F2C)), // Electric Lime
    ParticipantAvatarColors(Color(0xFFA9D8FF), Color(0xFF103F2C)), // Sky Blue
    ParticipantAvatarColors(Color(0xFFFFDBCA), Color(0xFF331100)), // Warm Orange
  ];

  static ParticipantAvatarColors getForName(String name) {
    if (name.isEmpty) return palette[0];
    final index = name.codeUnits.fold(0, (sum, char) => sum + char) % palette.length;
    return palette[index];
  }
}

/// Menampilkan nama peserta dalam bentuk chip pill yang dapat dihapus/dipilih.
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
    final colors = ParticipantAvatarColors.getForName(name);

    return Container(
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF103F2C) : Colors.white,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: selected ? const Color(0xFF103F2C) : const Color(0xFFEDE8DB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(16, 63, 44, 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.only(left: 4, right: 8, top: 4, bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: colors.bg,
            child: Text(
              initial,
              style: TextStyle(
                color: colors.text,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: TextStyle(
              color: selected ? const Color(0xFFC9F249) : const Color(0xFF1D1C14),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onDeleted,
            borderRadius: BorderRadius.circular(9999),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                Icons.cancel,
                size: 18,
                color: selected ? const Color(0xFFC9F249) : const Color(0xFF717973),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
