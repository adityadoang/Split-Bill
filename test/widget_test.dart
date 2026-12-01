// Unit test untuk memverifikasi logika perhitungan, validasi, dan format SplitBillViewModel.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:splitbill/models/bill_history_model.dart';
import 'package:splitbill/services/hive_service.dart';
import 'package:splitbill/viewmodels/split_bill_viewmodel.dart';

/// Fake HiveService di memori agar unit test berjalan tanpa akses disk.
class InMemoryHiveService extends HiveService {
  final Map<String, BillHistory> _storage = {};

  @override
  Future<void> saveHistory(BillHistory history) async {
    _storage[history.id] = history;
  }

  @override
  List<BillHistory> getAllHistory() {
    final list = _storage.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> deleteHistory(String id) async {
    _storage.remove(id);
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('SplitBillViewModel', () {
    late SplitBillViewModel viewModel;

    setUp(() {
      viewModel = SplitBillViewModel(InMemoryHiveService());
    });

    test('verifikasi perhitungan contoh dosen (Andi 29.138, Budi 17.483, Total 46.621)', () {
      viewModel.addParticipant('Andi');
      viewModel.addParticipant('Budi');

      final andi = viewModel.participants[0];
      final budi = viewModel.participants[1];

      viewModel.addItem('Nasi Goreng', 30000);
      viewModel.addItem('Es Teh', 10000);

      final nasiGoreng = viewModel.items[0];
      final esTeh = viewModel.items[1];

      viewModel.toggleParticipantOnItem(nasiGoreng.id, andi.id);
      viewModel.toggleParticipantOnItem(nasiGoreng.id, budi.id);
      viewModel.toggleParticipantOnItem(esTeh.id, andi.id);

      viewModel.setServiceChargePercent(5);
      viewModel.setTaxPercent(11);
      viewModel.setDiscountAmount(0);

      expect(viewModel.validateBeforeCalculate(), isNull);
      final result = viewModel.calculate();

      expect(result.isValid, isTrue);
      expect(result.persons.length, 2);

      final andiBill = result.persons.firstWhere((p) => p.name == 'Andi');
      final budiBill = result.persons.firstWhere((p) => p.name == 'Budi');

      expect(andiBill.subtotal, 25000);
      expect(andiBill.service, 1250);
      expect(andiBill.tax, 2888);
      expect(andiBill.total, 29138);

      expect(budiBill.subtotal, 15000);
      expect(budiBill.service, 750);
      expect(budiBill.tax, 1733);
      expect(budiBill.total, 17483);

      expect(result.grandTotal, 46621);
    });

    test('diskon Rp 5.000 diterapkan secara proporsional', () {
      viewModel.addParticipant('Andi');
      viewModel.addParticipant('Budi');

      final andi = viewModel.participants[0];
      final budi = viewModel.participants[1];

      viewModel.addItem('Nasi Goreng', 30000);
      viewModel.addItem('Es Teh', 10000);

      viewModel.toggleParticipantOnItem(viewModel.items[0].id, andi.id);
      viewModel.toggleParticipantOnItem(viewModel.items[0].id, budi.id);
      viewModel.toggleParticipantOnItem(viewModel.items[1].id, andi.id);

      viewModel.setDiscountAmount(5000);

      final result = viewModel.calculate();
      final andiBill = result.persons.firstWhere((p) => p.name == 'Andi');
      final budiBill = result.persons.firstWhere((p) => p.name == 'Budi');

      expect(andiBill.discount, 3125);
      expect(budiBill.discount, 1875);
      expect(result.discountAll, 5000);
    });

    test('validasi menolak peserta kosong, menu kosong, dan menu tanpa peserta', () {
      expect(viewModel.validateBeforeCalculate(), isNotNull);

      viewModel.addParticipant('Andi');
      expect(viewModel.validateBeforeCalculate(), isNotNull);

      viewModel.addItem('Kopi', 20000);
      final error = viewModel.validateBeforeCalculate();
      expect(error, contains('Kopi'));

      viewModel.toggleParticipantOnItem(
        viewModel.items[0].id,
        viewModel.participants[0].id,
      );
      expect(viewModel.validateBeforeCalculate(), isNull);
    });

    test('hapus peserta membersihkan ID dari sharedBy semua menu', () {
      viewModel.addParticipant('Andi');
      final andiId = viewModel.participants[0].id;

      viewModel.addItem('Bakso', 25000);
      viewModel.toggleParticipantOnItem(viewModel.items[0].id, andiId);
      expect(viewModel.items[0].sharedBy, contains(andiId));

      viewModel.removeParticipant(andiId);
      expect(viewModel.participants, isEmpty);
      expect(viewModel.items[0].sharedBy, isEmpty);
    });

    test('formatRupiah menghasilkan format tanpa desimal', () {
      expect(formatRupiah(25000), 'Rp 25.000');
      expect(formatRupiah(0), 'Rp 0');
    });
  });
}
