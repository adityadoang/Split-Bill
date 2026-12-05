// Dialog pengaturan info pembayaran/QRIS penagih dan pratinjau scan QRIS statis.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/payment_info_model.dart';
import '../services/qris_image_service.dart';
import '../viewmodels/split_bill_viewmodel.dart';

/// Menampilkan dialog untuk mengatur nama penagih, nomor rekening/e-wallet, dan upload QRIS.
Future<void> showPaymentSetupDialog(BuildContext context) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => const _PaymentSetupDialog(),
  );

  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Info pembayaran & QRIS berhasil disimpan'),
      ),
    );
  }
}

class _PaymentSetupDialog extends StatefulWidget {
  const _PaymentSetupDialog();

  @override
  State<_PaymentSetupDialog> createState() => _PaymentSetupDialogState();
}

class _PaymentSetupDialogState extends State<_PaymentSetupDialog> {
  late final TextEditingController _payerController;
  late final TextEditingController _accountController;
  String? _draftQrisBase64;
  Uint8List? _previewBytes;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    final initial = context.read<SplitBillViewModel>().paymentInfo;
    _payerController = TextEditingController(text: initial.payerName);
    _accountController = TextEditingController(text: initial.accountInfo);
    _draftQrisBase64 = initial.qrisBase64;
    _previewBytes = QrisImageService.decodeBase64(initial.qrisBase64);
  }

  @override
  void dispose() {
    _payerController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _handlePickQris() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    final vm = context.read<SplitBillViewModel>();
    final base64Result = await vm.pickQrisBase64Only();

    if (!mounted) return;
    setState(() {
      _isPicking = false;
      if (base64Result != null) {
        _draftQrisBase64 = base64Result;
        _previewBytes = QrisImageService.decodeBase64(base64Result);
      }
    });
  }

  void _handleRemoveQris() {
    setState(() {
      _draftQrisBase64 = null;
      _previewBytes = null;
    });
  }

  Future<void> _handleSave() async {
    final vm = context.read<SplitBillViewModel>();
    final updated = PaymentInfo(
      payerName: _payerController.text,
      accountInfo: _accountController.text,
      qrisBase64: _draftQrisBase64,
    );
    final ok = await vm.saveFullPaymentInfo(updated);
    if (!mounted) return;
    Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = _previewBytes;

    return AlertDialog(
      title: const Text('Info Pembayaran & QRIS'),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Atur data teman yang menalangi tagihan agar ikut tercantum saat tagihan dibagikan.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _payerController,
                decoration: const InputDecoration(
                  labelText: 'Nama yang menalangi',
                  hintText: 'Contoh: Andi',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _accountController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Rekening / E-Wallet',
                  hintText: 'Contoh: BCA 1234567890 / GoPay 0812xxxx',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gambar QRIS Statis',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (preview != null) ...[
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                  padding: const EdgeInsets.all(8),
                  height: 220,
                  alignment: Alignment.center,
                  child: Image.memory(
                    preview,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Text(
                      'Format gambar tidak dapat ditampilkan',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPicking ? null : _handlePickQris,
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          _isPicking ? 'Memuat...' : 'Ganti QRIS',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Hapus gambar QRIS',
                      color: theme.colorScheme.error,
                      onPressed: _handleRemoveQris,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ] else
                OutlinedButton.icon(
                  onPressed: _isPicking ? null : _handlePickQris,
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(
                    _isPicking
                        ? 'Memilih gambar...'
                        : 'Upload Gambar QRIS Statis',
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _handleSave,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

/// Menampilkan popup gambar QRIS statis berukuran besar agar mudah di-scan teman.
Future<void> showQrisPreviewDialog(
  BuildContext context,
  PaymentInfo info, {
  String? subtitle,
}) async {
  final qrisBytes = QrisImageService.decodeBase64(info.qrisBase64);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        title: Text(
          info.payerName.trim().isNotEmpty
              ? 'Bayar ke ${info.payerName.trim()}'
              : 'Info Pembayaran & QRIS',
        ),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
                if (qrisBytes != null)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    height: 300,
                    alignment: Alignment.center,
                    child: Image.memory(
                      qrisBytes,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Text(
                        'Gambar QRIS gagal dimuat',
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Gambar QRIS belum diunggah.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (info.accountInfo.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            info.accountInfo.trim(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Salin nomor rekening',
                          icon: const Icon(Icons.copy, size: 20),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: info.accountInfo.trim()),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Info rekening disalin'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Selesai'),
          ),
        ],
      );
    },
  );
}
