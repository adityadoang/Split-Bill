// Halaman hasil perhitungan tagihan per orang, tampilkan QRIS, salin ringkasan, dan simpan riwayat.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/split_bill_viewmodel.dart';
import '../widgets/qris_dialogs.dart';

/// Menampilkan ringkasan total tagihan, rincian tiap peserta, QRIS, serta aksi salin/simpan.
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  Future<void> _showSaveDialog(
    BuildContext context,
    SplitBillViewModel viewModel,
    BillResult result,
  ) async {
    final defaultTitle = 'Nongkrong ${formatDateTime(DateTime.now())}';
    final enteredTitle = await showDialog<String>(
      context: context,
      builder: (_) => _SaveSessionDialog(initialTitle: defaultTitle),
    );

    if (enteredTitle == null || !context.mounted) return;

    final saved = await viewModel.saveCurrentSession(
      enteredTitle,
      result,
    );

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
    final viewModel = context.watch<SplitBillViewModel>();
    final result = viewModel.calculate();
    final payment = viewModel.paymentInfo;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Tagihan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2),
            tooltip: payment.isEmpty ? 'Atur QRIS Penagih' : 'Lihat / Ubah QRIS',
            onPressed: () => showPaymentSetupDialog(context),
          ),
        ],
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Ringkasan Tagihan',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!payment.isEmpty)
                                FilledButton.tonalIcon(
                                  onPressed: () => showQrisPreviewDialog(
                                    context,
                                    payment,
                                    subtitle:
                                        'Grand Total: ${formatRupiah(result.grandTotal)}',
                                  ),
                                  icon: const Icon(Icons.qr_code, size: 18),
                                  label: const Text('Tampilkan QRIS'),
                                )
                              else
                                TextButton.icon(
                                  onPressed: () =>
                                      showPaymentSetupDialog(context),
                                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                                  label: const Text('Tambah QRIS'),
                                ),
                            ],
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

class _SaveSessionDialog extends StatefulWidget {
  final String initialTitle;

  const _SaveSessionDialog({required this.initialTitle});

  @override
  State<_SaveSessionDialog> createState() => _SaveSessionDialogState();
}

class _SaveSessionDialogState extends State<_SaveSessionDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Simpan ke Riwayat'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Judul sesi',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
        onSubmitted: (val) => Navigator.pop(context, val),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
