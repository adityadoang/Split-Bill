// Widget kartu untuk satu item menu makanan/minuman dan pemilihan pesertanya sesuai Stitch Design System.

import 'package:flutter/material.dart';
import '../models/bill_item_model.dart';
import '../models/participant_model.dart';
import '../viewmodels/split_bill_viewmodel.dart';
import 'participant_chip.dart';

/// Menampilkan detail menu, harga, icon kategori, tombol hapus, dan chip toggle peserta.
class MenuItemCard extends StatelessWidget {
  final BillItem item;
  final List<Participant> participants;
  final void Function(String participantId) onToggleParticipant;
  final VoidCallback onDelete;

  const MenuItemCard({
    super.key,
    required this.item,
    required this.participants,
    required this.onToggleParticipant,
    required this.onDelete,
  });

  /// Menentukan ikon menu berdasarkan kata kunci pada nama menu.
  IconData _getMenuIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('kopi') || lower.contains('es') || lower.contains('teh') || lower.contains('minum') || lower.contains('jus')) {
      return Icons.local_cafe;
    } else if (lower.contains('nasi') || lower.contains('mie') || lower.contains('ayam') || lower.contains('makan')) {
      return Icons.rice_bowl;
    } else if (lower.contains('kentang') || lower.contains('snack') || lower.contains('roti') || lower.contains('goreng')) {
      return Icons.tapas;
    }
    return Icons.restaurant;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(16, 63, 44, 0.06),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color.fromRGBO(16, 63, 44, 0.04),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Icon Kategori, Nama Menu, Harga, Tombol Hapus
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F3E6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getMenuIcon(item.name),
                    color: const Color(0xFF103F2C),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D1C14),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(item.price),
                        style: const TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF103F2C),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFF717973),
                    size: 22,
                  ),
                  tooltip: 'Hapus menu',
                  onPressed: onDelete,
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(
                height: 1,
                color: Color(0xFFF3EDE1),
              ),
            ),

            // Baris Bawah: Dibagi ke (Peserta)
            Row(
              children: [
                const Text(
                  'Dibagi ke:',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF414943),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: participants.isEmpty
                      ? const Text(
                          'Tambahkan peserta dulu',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 12,
                            color: Color(0xFF717973),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: participants.map((participant) {
                              final isSelected = item.sharedBy.contains(participant.id);
                              final initial = participant.name.isNotEmpty
                                  ? participant.name.trim()[0].toUpperCase()
                                  : '?';
                              final colors = ParticipantAvatarColors.getForName(participant.name);

                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: InkWell(
                                  onTap: () => onToggleParticipant(participant.id),
                                  borderRadius: BorderRadius.circular(9999),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected ? colors.bg : const Color(0xFFE8E2D5),
                                      border: Border.all(
                                        color: isSelected ? const Color(0xFF103F2C) : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        initial,
                                        style: TextStyle(
                                          fontFamily: 'Plus Jakarta Sans',
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? colors.text : const Color(0xFF717973),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                ),
              ],
            ),
            if (item.sharedBy.isEmpty && participants.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  '⚠️ Pilih minimal 1 orang yang ikut bayar menu ini',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFBA1A1A),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
