// Halaman utama untuk input peserta, daftar menu, biaya tambahan, dan info QRIS penagih.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/split_bill_viewmodel.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/participant_chip.dart';
import '../widgets/qris_dialogs.dart';

/// Halaman beranda tempat pengguna memasukkan seluruh data tagihan sebelum dihitung.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _participantController = TextEditingController();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemPriceController = TextEditingController();
  final TextEditingController _serviceController =
      TextEditingController(text: '5');
  final TextEditingController _taxController =
      TextEditingController(text: '11');
  final TextEditingController _discountController =
      TextEditingController(text: '0');

  @override
  void dispose() {
    _participantController.dispose();
    _itemNameController.dispose();
    _itemPriceController.dispose();
    _serviceController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _handleAddParticipant() {
    final vm = context.read<SplitBillViewModel>();
    final added = vm.addParticipant(_participantController.text);
    if (added) {
      _participantController.clear();
    } else if (vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  void _handleAddItem() {
    final vm = context.read<SplitBillViewModel>();
    final price = int.tryParse(_itemPriceController.text.trim()) ?? 0;
    final added = vm.addItem(_itemNameController.text, price);
    if (added) {
      _itemNameController.clear();
      _itemPriceController.clear();
    } else if (vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  void _syncChargeControllersIfReset() {
    final vm = context.read<SplitBillViewModel>();
    if (vm.participants.isEmpty && vm.items.isEmpty) {
      _serviceController.text = '5';
      _taxController.text = '11';
      _discountController.text = '0';
    }
  }

  Future<void> _handleCalculate() async {
    final vm = context.read<SplitBillViewModel>();
    final validationError = vm.validateBeforeCalculate();
    if (validationError != null) {
      _showSnackBar(validationError);
      return;
    }
    await Navigator.pushNamed(context, '/result');
    if (mounted) {
      _syncChargeControllersIfReset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SplitBillViewModel>();
    final payment = viewModel.paymentInfo;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Bill Nongkrong'),
        actions: [
          IconButton(
            icon: Icon(
              payment.hasQris ? Icons.qr_code_scanner : Icons.qr_code_2,
              color: payment.hasQris ? theme.colorScheme.primary : null,
            ),
            tooltip: 'Atur QRIS & Rekening Penagih',
            onPressed: () => showPaymentSetupDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Patungan',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Kartu Peserta
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Peserta Nongkrong',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _participantController,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Nama peserta',
                              hintText: 'Contoh: Andi',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _handleAddParticipant(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _handleAddParticipant,
                          icon: const Icon(Icons.person_add),
                          label: const Text('Tambah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (viewModel.participants.isEmpty)
                      Text(
                        'Belum ada peserta. Tambahkan nama teman yang ikut patungan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: viewModel.participants.map((participant) {
                          return ParticipantChip(
                            name: participant.name,
                            onDeleted: () => context
                                .read<SplitBillViewModel>()
                                .removeParticipant(participant.id),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Kartu Tambah Menu
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah Menu',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _itemNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama menu',
                        hintText: 'Contoh: Nasi Goreng',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _itemPriceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Harga (Rp)',
                              hintText: 'Contoh: 30000',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _handleAddItem(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _handleAddItem,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Tambah'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Daftar Menu
            if (viewModel.items.isNotEmpty) ...[
              Text(
                'Daftar Menu',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: viewModel.items.map((item) {
                  return MenuItemCard(
                    item: item,
                    participants: viewModel.participants,
                    onToggleParticipant: (participantId) => context
                        .read<SplitBillViewModel>()
                        .toggleParticipantOnItem(item.id, participantId),
                    onDelete: () => context
                        .read<SplitBillViewModel>()
                        .removeItem(item.id),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],

            // 4. Kartu Biaya Tambahan
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Biaya Tambahan & Diskon',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _serviceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Service Charge (%)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (value) {
                              final normalized = value.replaceAll(',', '.');
                              final parsed = double.tryParse(normalized) ?? 0;
                              context
                                  .read<SplitBillViewModel>()
                                  .setServiceChargePercent(parsed);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _taxController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'PPN (%)',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (value) {
                              final normalized = value.replaceAll(',', '.');
                              final parsed = double.tryParse(normalized) ?? 0;
                              context
                                  .read<SplitBillViewModel>()
                                  .setTaxPercent(parsed);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Diskon (Rp)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (value) {
                        final parsed = int.tryParse(value.trim()) ?? 0;
                        context
                            .read<SplitBillViewModel>()
                            .setDiscountAmount(parsed);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 5. Kartu Info Penagih & QRIS Statis
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.qr_code_scanner,
                  color: payment.isEmpty
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.primary,
                ),
                title: Text(
                  payment.payerName.trim().isNotEmpty
                      ? 'Penagih: ${payment.payerName.trim()}'
                      : 'QRIS & Info Pembayaran Penagih',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  payment.isEmpty
                      ? 'Opsional: tambahkan QRIS statis atau nomor rekening yang menalangi'
                      : [
                          if (payment.accountInfo.trim().isNotEmpty)
                            payment.accountInfo.trim(),
                          if (payment.hasQris) 'QRIS Statis aktif',
                        ].join(' • '),
                ),
                trailing: TextButton(
                  onPressed: () => showPaymentSetupDialog(context),
                  child: Text(payment.isEmpty ? 'Atur' : 'Ubah'),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 6. Tombol Hitung Tagihan
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _handleCalculate,
                icon: const Icon(Icons.calculate),
                label: const Text('Hitung Tagihan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
