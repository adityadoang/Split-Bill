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

/// Widget root aplikasi dengan tema Material 3 dan routing utama sesuai Stitch Design System.
class SplitBillApp extends StatelessWidget {
  const SplitBillApp({super.key});

  @override
  Widget build(BuildContext context) {
    const deepGreen = Color(0xFF103F2C);
    const electricLime = Color(0xFFC9F249);
    const warmCream = Color(0xFFFFF9EC);
    const onSurfaceDark = Color(0xFF1D1C14);
    const onSurfaceMuted = Color(0xFF414943);

    return ChangeNotifierProvider(
      create: (_) => SplitBillViewModel(HiveService()),
      child: MaterialApp(
        title: 'Split-Bill',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Plus Jakarta Sans',
          scaffoldBackgroundColor: warmCream,
          colorScheme: ColorScheme.fromSeed(
            seedColor: deepGreen,
            primary: deepGreen,
            onPrimary: Colors.white,
            primaryContainer: deepGreen,
            onPrimaryContainer: electricLime,
            secondary: electricLime,
            onSecondary: deepGreen,
            secondaryContainer: electricLime,
            onSecondaryContainer: deepGreen,
            surface: warmCream,
            onSurface: onSurfaceDark,
            onSurfaceVariant: onSurfaceMuted,
            outlineVariant: const Color(0xFFC0C9C2),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: warmCream,
            foregroundColor: deepGreen,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleTextStyle: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: deepGreen,
            ),
          ),
          cardTheme: const CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF9F3E6),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: deepGreen, width: 2),
            ),
            hintStyle: const TextStyle(
              color: Color(0xFF717973),
              fontSize: 14,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: deepGreen,
              foregroundColor: electricLime,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: electricLime,
              foregroundColor: deepGreen,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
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
