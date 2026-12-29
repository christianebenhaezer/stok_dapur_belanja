import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/pantry_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StokDapurApp());
}

class StokDapurApp extends StatelessWidget {
  const StokDapurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PantryProvider()..loadIngredients(),
      child: MaterialApp(
        title: 'Stok Dapur & Daftar Belanja',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
