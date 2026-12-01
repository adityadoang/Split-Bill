// Entry point aplikasi Split Bill Nongkrong: inisialisasi Hive, format tanggal, dan Provider.

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'services/hive_service.dart';
import 'viewmodels/split_bill_viewmodel.dart';
import 'views/history_view.dart';
import 'views/home_view.dart';
import 'views/result_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await HiveService.init();

  runApp(const SplitBillApp());
}

/// Widget root aplikasi dengan tema Material 3 dan routing utama.
class SplitBillApp extends StatelessWidget {
  const SplitBillApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SplitBillViewModel(HiveService()),
      child: MaterialApp(
        title: 'Split Bill Nongkrong',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeView(),
          '/result': (_) => const ResultView(),
          '/history': (_) => const HistoryView(),
        },
      ),
    );
  }
}
