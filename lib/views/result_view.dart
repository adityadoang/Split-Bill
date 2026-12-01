// Halaman hasil perhitungan tagihan per orang, salin ringkasan, dan simpan riwayat.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/split_bill_viewmodel.dart';

/// Menampilkan ringkasan total tagihan, rincian tiap peserta, serta aksi salin/simpan.
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  Future<void> _showSaveDialog(
    BuildContext context,
    SplitBillViewModel viewModel,
    BillResult result,
  ) async {
    final defaultTitle = 'Nongkrong ${formatDateTime(DateTime.now())}';
    final titleController = TextEditingController(text: defaultTitle);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Simpan ke Riwayat'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: 'Judul sesi',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      titleController.dispose();
      return;
    }

    final saved = await viewModel.saveCurrentSession(
      titleController.text,
      result,
    );
    titleController.dispose();

    if (!context.mounted) return;
    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tersimpan di riwayat')),
      );
      viewModel.resetSession();
      Navigator.popUntil(context, ModalRoute.withName('/'));
    } else if (viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage!)),
      );
    }
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<SplitBillViewModel>();
    final result = viewModel.calculate();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Tagihan'),
      ),
      body: !result.isValid
          ? const Center(
              child: Text('Tidak ada data untuk dihitung'),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Kartu ringkasan keseluruhan
                  Card(
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan Tagihan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildSummaryRow(
                            'Total Belanja',
                            formatRupiah(result.subtotalAll),
                          ),
                          _buildSummaryRow(
                            'Total Service',
                            formatRupiah(result.serviceAll),
                          ),
                          _buildSummaryRow(
                            'Total PPN',
                            formatRupiah(result.taxAll),
                          ),
                          _buildSummaryRow(
                            'Total Diskon',
                            formatRupiah(result.discountAll),
                          ),
                          const Divider(height: 16),
                          _buildSummaryRow(
                            'Grand Total',
                            formatRupiah(result.grandTotal),
                            isBold: true,
                            valueColor: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daftar rincian per orang
                  Expanded(
                    child: ListView.builder(
                      itemCount: result.persons.length,
                      itemBuilder: (context, index) {
                        final person = result.persons[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _buildSummaryRow(
                                  'Subtotal',
                                  formatRupiah(person.subtotal),
                                ),
                                _buildSummaryRow(
                                  'Servis',
                                  formatRupiah(person.service),
                                ),
                                _buildSummaryRow(
                                  'PPN',
                                  formatRupiah(person.tax),
                                ),
                                _buildSummaryRow(
                                  'Diskon',
                                  formatRupiah(person.discount),
                                ),
                                const Divider(height: 14),
                                _buildSummaryRow(
                                  'Total Bayar',
                                  formatRupiah(person.total),
                                  isBold: true,
                                  valueColor: theme.colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Dua tombol aksi di bawah
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final text = viewModel.buildShareText(
                              result,
                              'Nongkrong',
                            );
                            Clipboard.setData(ClipboardData(text: text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Ringkasan tersalin ke clipboard'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('Salin Ringkasan'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              _showSaveDialog(context, viewModel, result),
                          icon: const Icon(Icons.save),
                          label: const Text('Simpan ke Riwayat'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
