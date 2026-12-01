// Widget kartu untuk satu item menu makanan/minuman dan pemilihan pesertanya.

import 'package:flutter/material.dart';
import '../models/bill_item_model.dart';
import '../models/participant_model.dart';
import '../viewmodels/split_bill_viewmodel.dart';

/// Menampilkan detail menu, harga, tombol hapus, dan chip peserta yang ikut menanggung.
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(item.price),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus menu',
                  onPressed: onDelete,
                ),
              ],
            ),
            const Divider(height: 16),
            if (item.sharedBy.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Pilih siapa yang ikut',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            if (participants.isEmpty)
              Text(
                'Tambahkan peserta terlebih dahulu.',
                style: theme.textTheme.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: participants.map((participant) {
                  final isSelected = item.sharedBy.contains(participant.id);
                  return FilterChip(
                    label: Text(participant.name),
                    selected: isSelected,
                    onSelected: (_) => onToggleParticipant(participant.id),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
