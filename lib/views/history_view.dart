// Halaman riwayat sesi patungan lengkap dengan pelacakan status Lunas/Belum Bayar dan QRIS.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/bill_history_model.dart';
import '../viewmodels/split_bill_viewmodel.dart';
import '../widgets/qris_dialogs.dart';

/// Menampilkan daftar riwayat patungan lengkap dengan checklist lunas, QRIS, dan hapus.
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
    final totalUnpaid = viewModel.totalUnpaidAllHistory;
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
              itemCount: histories.length + 1,
              itemBuilder: (context, index) {
                // Elemen pertama: banner ringkasan piutang keseluruhan
                if (index == 0) {
                  final allClear = totalUnpaid == 0;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    color: allClear
                        ? theme.colorScheme.secondaryContainer
                        : theme.colorScheme.tertiaryContainer,
                    child: ListTile(
                      leading: Icon(
                        allClear
                            ? Icons.check_circle_outline
                            : Icons.pending_actions_outlined,
                      ),
                      title: Text(
                        allClear
                            ? 'Semua tagihan riwayat sudah lunas!'
                            : 'Total Piutang Belum Terkumpul',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        allClear
                            ? '${histories.length} sesi patungan tercatat'
                            : '${formatRupiah(totalUnpaid)} belum dibayar teman',
                      ),
                    ),
                  );
                }

                final item = histories[index - 1];
                final isAllPaid = item.isAllPaid;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isAllPaid
                                    ? Colors.green.withValues(alpha: 0.15)
                                    : Colors.orange.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isAllPaid
                                    ? 'Lunas Semua'
                                    : '${item.paidCount}/${item.persons.length} Lunas',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isAllPaid
                                      ? Colors.green.shade800
                                      : Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${formatDateTime(item.createdAt)} • Total ${formatRupiah(item.grandTotal)}'
                            '${isAllPaid ? '' : '\nSisa belum bayar: ${formatRupiah(item.unpaidTotal)}'}',
                          ),
                        ),
                        isThreeLine: !isAllPaid,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus riwayat',
                          onPressed: () => _confirmDelete(context, item),
                        ),
                      ),
                      ExpansionTile(
                        title: const Text(
                          'Cek status pembayaran & rincian per orang',
                        ),
                        children: [
                          ...List.generate(item.persons.length, (personIndex) {
                            final person = item.persons[personIndex];
                            return CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              dense: true,
                              value: person.isPaid,
                              onChanged: (_) => context
                                  .read<SplitBillViewModel>()
                                  .togglePersonPaidStatus(
                                    item.id,
                                    personIndex,
                                  ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      person.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        decoration: person.isPaid
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    person.isPaid ? 'LUNAS' : 'BELUM',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: person.isPaid
                                          ? Colors.green.shade700
                                          : theme.colorScheme.error,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatRupiah(person.total),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                'Subtotal: ${formatRupiah(person.subtotal)} | '
                                'Servis: ${formatRupiah(person.service)} | '
                                'PPN: ${formatRupiah(person.tax)}'
                                '${person.discount > 0 ? ' | Diskon: -${formatRupiah(person.discount)}' : ''}',
                              ),
                            );
                          }),
                          const Divider(height: 8),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                TextButton.icon(
                                  onPressed: () => context
                                      .read<SplitBillViewModel>()
                                      .markAllPersonsPaid(
                                        item.id,
                                        isPaid: !isAllPaid,
                                      ),
                                  icon: Icon(
                                    isAllPaid
                                        ? Icons.restart_alt
                                        : Icons.done_all,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isAllPaid
                                        ? 'Reset Status'
                                        : 'Tandai Semua Lunas',
                                  ),
                                ),
                                if (!isAllPaid)
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      final text = viewModel
                                          .buildUnpaidReminderText(item);
                                      Clipboard.setData(
                                        ClipboardData(text: text),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Pengingat belum bayar disalin ke clipboard',
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.notifications_active_outlined,
                                      size: 18,
                                    ),
                                    label: const Text('Salin Pengingat'),
                                  ),
                                if (!item.paymentInfo.isEmpty)
                                  FilledButton.tonalIcon(
                                    onPressed: () => showQrisPreviewDialog(
                                      context,
                                      item.paymentInfo,
                                      subtitle: isAllPaid
                                          ? 'Semua sudah lunas'
                                          : 'Sisa belum bayar: ${formatRupiah(item.unpaidTotal)}',
                                    ),
                                    icon: const Icon(Icons.qr_code, size: 18),
                                    label: const Text('Lihat QRIS'),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
