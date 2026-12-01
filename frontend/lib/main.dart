import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'widgets/app_drawer.dart';

import 'screens/dashboard_screen.dart';
import 'screens/hoteles_screen.dart';
import 'screens/sucursales_screen.dart';
import 'screens/habitaciones_screen.dart';
import 'screens/clientes_screen.dart';
import 'screens/reservas_screen.dart';
import 'screens/servicios_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema Hotelero',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  void _cambiarPantalla(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavegar: _cambiarPantalla),
      AppHotelesScreen(),
      AppSucursalesScreen(),
      AppHabitacionesScreen(),
      AppClientesScreen(),
      AppReservasScreen(),
      AppServiciosScreen(),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3E5F5), Color(0xFFE0F7FA)],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          drawer: AppDrawer(
            selectedIndex: _index,
            onSelect: (i) {
              _cambiarPantalla(i);
              Navigator.pop(context);
            },
          ),
          appBar: AppBar(title: const Text('Sistema Hotelero')),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: screens[_index],
          ),
        ),
      ),
    );
  }
}
