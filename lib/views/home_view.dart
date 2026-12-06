// Halaman beranda untuk input peserta, daftar menu, biaya tambahan, dan info QRIS penagih.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../viewmodels/split_bill_viewmodel.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/participant_chip.dart';
import '../widgets/qris_dialogs.dart';

/// Halaman beranda tempat pengguna memasukkan seluruh data tagihan sesuai Stitch Design System.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _participantController = TextEditingController();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemPriceController = TextEditingController();
  final TextEditingController _serviceController = TextEditingController(text: '5');
  final TextEditingController _taxController = TextEditingController(text: '11');
  final TextEditingController _discountController = TextEditingController(text: '0');

  final GlobalKey _pesananKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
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
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xFF103F2C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleAddParticipant([String? inputName]) {
    final name = inputName ?? _participantController.text;
    final vm = context.read<SplitBillViewModel>();
    final added = vm.addParticipant(name);
    if (added) {
      _participantController.clear();
    } else if (vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  void _handleAddItem([String? nameInput, int? priceInput]) {
    final vm = context.read<SplitBillViewModel>();
    final name = nameInput ?? _itemNameController.text;
    final price = priceInput ?? (int.tryParse(_itemPriceController.text.trim()) ?? 0);
    final added = vm.addItem(name, price);
    if (added) {
      _itemNameController.clear();
      _itemPriceController.clear();
    } else if (vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!);
    }
  }

  void _showAddParticipantDialog() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tambah Teman Patungan',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF103F2C),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Peserta',
                  hintText: 'Contoh: Budi',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                onSubmitted: (val) {
                  Navigator.pop(ctx);
                  _handleAddParticipant(val);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _handleAddParticipant(controller.text);
                  },
                  child: const Text('Simpan Peserta'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddMenuDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tambah Item Menu',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF103F2C),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Menu',
                  hintText: 'Contoh: Es Kopi Susu',
                  prefixIcon: Icon(Icons.fastfood_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Harga Menu (Rp)',
                  hintText: 'Contoh: 28000',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                onSubmitted: (_) {
                  final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
                  Navigator.pop(ctx);
                  _handleAddItem(nameCtrl.text, price);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
                    Navigator.pop(ctx);
                    _handleAddItem(nameCtrl.text, price);
                  },
                  child: const Text('Simpan Menu'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _scrollToPesanan() {
    final keyContext = _pesananKey.currentContext;
    if (keyContext != null) {
      Scrollable.ensureVisible(
        keyContext,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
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

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9EC),
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFF103F2C),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long,
                color: Color(0xFFC9F249),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Split-Bill',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF103F2C),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(16, 63, 44, 0.08),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                payment.hasQris ? Icons.qr_code_scanner : Icons.qr_code_2,
                color: const Color(0xFF103F2C),
                size: 20,
              ),
            ),
            tooltip: 'Atur QRIS & Rekening Penagih',
            onPressed: () => showPaymentSetupDialog(context),
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(16, 63, 44, 0.08),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.history,
                color: Color(0xFF103F2C),
                size: 20,
              ),
            ),
            tooltip: 'Riwayat Patungan',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A. Hero Card sesuai Stitch Design
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF103F2C),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(16, 63, 44, 0.12),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 0.12),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFC9F249),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Hai! Mau patungan apa hari ini?',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFC9F249),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Patungan Makan\nJadi Seru & Gampang!',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Foto struk atau masukin pesanan bareng teman, beres dalam hitungan detik.',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 14,
                      color: Color(0xFFBDEED2),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  InkWell(
                    onTap: _scrollToPesanan,
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC9F249),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Mulai Patungan',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF103F2C),
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: Color(0xFF103F2C),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // B. Bagian Peserta ("Siapa aja yang ikut?")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Siapa aja yang ikut?',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF103F2C),
                  ),
                ),
                Text(
                  '${viewModel.participants.length} Teman',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF414943),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...viewModel.participants.map((participant) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ParticipantChip(
                        name: participant.name,
                        onDeleted: () => context
                            .read<SplitBillViewModel>()
                            .removeParticipant(participant.id),
                      ),
                    );
                  }),
                  InkWell(
                    onTap: _showAddParticipantDialog,
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F3E6),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(color: const Color(0xFFC0C9C2)),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.add,
                            size: 18,
                            color: Color(0xFF103F2C),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Tambah Teman',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF103F2C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // C. Bagian Input Pesanan ("Masukin pesanan, yuk!")
            Row(
              key: _pesananKey,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Masukin pesanan, yuk!',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF103F2C),
                  ),
                ),
                InkWell(
                  onTap: _showAddMenuDialog,
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9F249),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.add,
                          size: 16,
                          color: Color(0xFF103F2C),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tambah Menu',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF103F2C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (viewModel.items.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF3EDE1)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.restaurant_menu,
                      size: 36,
                      color: Color(0xFF717973),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada menu yang dimasukkan',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1D1C14),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tekan tombol "+ Tambah Menu" di atas untuk menambahkan pesanan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        color: Color(0xFF717973),
                      ),
                    ),
                  ],
                ),
              )
            else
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
            const SizedBox(height: 24),

            // D. Bagian Biaya Tambahan & Diskon
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(16, 63, 44, 0.06),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.percent,
                        color: Color(0xFF103F2C),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Biaya Tambahan & Diskon',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF103F2C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _serviceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Service Charge (%)',
                            hintText: '5',
                          ),
                          onChanged: (value) {
                            final normalized = value.replaceAll(',', '.');
                            final parsed = double.tryParse(normalized) ?? 0;
                            context.read<SplitBillViewModel>().setServiceChargePercent(parsed);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _taxController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'PPN (%)',
                            hintText: '11',
                          ),
                          onChanged: (value) {
                            final normalized = value.replaceAll(',', '.');
                            final parsed = double.tryParse(normalized) ?? 0;
                            context.read<SplitBillViewModel>().setTaxPercent(parsed);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Diskon / Promo (Rp)',
                      hintText: 'Contoh: 15000',
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value.trim()) ?? 0;
                      context.read<SplitBillViewModel>().setDiscountAmount(parsed);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // E. Bagian Info Pembayaran & QRIS
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(16, 63, 44, 0.06),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDEED2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.qr_code_2,
                      color: Color(0xFF103F2C),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.payerName.trim().isNotEmpty
                              ? 'Penagih: ${payment.payerName.trim()}'
                              : 'Info Pembayaran & QRIS',
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF103F2C),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          payment.isEmpty
                              ? 'Atur nomor rekening & QRIS penagih'
                              : [
                                  if (payment.accountInfo.trim().isNotEmpty)
                                    payment.accountInfo.trim(),
                                  if (payment.hasQris) 'QRIS Statis aktif',
                                ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 13,
                            color: Color(0xFF414943),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => showPaymentSetupDialog(context),
                    borderRadius: BorderRadius.circular(9999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F3E6),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.upload,
                            size: 16,
                            color: Color(0xFF103F2C),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            payment.isEmpty ? 'Atur' : 'Ubah',
                            style: const TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF103F2C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // F. Tombol Hitung Tagihan CTA
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _handleCalculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF103F2C),
                  foregroundColor: const Color(0xFFC9F249),
                  elevation: 4,
                  shadowColor: const Color.fromRGBO(16, 63, 44, 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Hitung Tagihan',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC9F249),
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.calculate,
                      color: Color(0xFFC9F249),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Beranda (Active)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFC9F249),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.home,
                    color: Color(0xFF103F2C),
                    size: 20,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Beranda',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF103F2C),
                    ),
                  ),
                ],
              ),
            ),

            // Hasil
            InkWell(
              onTap: _handleCalculate,
              borderRadius: BorderRadius.circular(9999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.pie_chart_outline,
                      color: Color(0xFF414943),
                      size: 20,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Hasil',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF414943),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Riwayat
            InkWell(
              onTap: () => Navigator.pushNamed(context, '/history'),
              borderRadius: BorderRadius.circular(9999),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: Color(0xFF414943),
                      size: 20,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Riwayat',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF414943),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
