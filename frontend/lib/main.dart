import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SistemaHoteleroApp());
}

class SistemaHoteleroApp extends StatefulWidget {
  const SistemaHoteleroApp({super.key});

  @override
  State<SistemaHoteleroApp> createState() => _SistemaHoteleroAppState();
}

class _SistemaHoteleroAppState extends State<SistemaHoteleroApp> {
  int _indiceActual = 0;

  void _cambiarIndice(int index) {
    setState(() => _indiceActual = index);
  }

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      canvasColor: const Color(0xFFF5F7FA),
      cardColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: Colors.white,
        onSurface: const Color(0xFF0F172A),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0F172A),
        surfaceTintColor: Colors.white,
        elevation: 0.5,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
    );

    return MaterialApp(
      title: 'Sistema Hotelero',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: lightTheme,
      themeMode: ThemeMode.light,
      home: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        body: SafeArea(child: DashboardScreen(onNavegar: _cambiarIndice)),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: const Color(0xFF64748B),
          currentIndex: _indiceActual.clamp(0, 1),
          onTap: _cambiarIndice,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.hotel_rounded),
              label: 'Operación',
            ),
          ],
        ),
      ),
    );
  }
}
