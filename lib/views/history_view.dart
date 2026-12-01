// Halaman riwayat sesi patungan yang tersimpan di penyimpanan lokal Hive.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bill_history_model.dart';
import '../viewmodels/split_bill_viewmodel.dart';

/// Menampilkan daftar riwayat patungan lengkap dengan rincian per orang dan hapus.
class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  Future<void> _confirmDelete(BuildContext context, BillHistory item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Riwayat'),
          content: Text('Yakin ingin menghapus "${item.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<SplitBillViewModel>().deleteHistory(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SplitBillViewModel>();
    final histories = viewModel.history;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Patungan'),
      ),
      body: histories.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada riwayat',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: histories.length,
              itemBuilder: (context, index) {
                final item = histories[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${formatDateTime(item.createdAt)} • ${formatRupiah(item.grandTotal)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus riwayat',
                          onPressed: () => _confirmDelete(context, item),
                        ),
                      ),
                      ExpansionTile(
                        title: const Text('Lihat rincian per orang'),
                        children: item.persons.map((person) {
                          return ListTile(
                            dense: true,
                            title: Text(
                              person.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              'Subtotal: ${formatRupiah(person.subtotal)} | '
                              'Servis: ${formatRupiah(person.service)} | '
                              'PPN: ${formatRupiah(person.tax)} | '
                              'Diskon: ${formatRupiah(person.discount)}',
                            ),
                            trailing: Text(
                              formatRupiah(person.total),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
