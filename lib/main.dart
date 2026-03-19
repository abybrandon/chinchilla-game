import 'package:flutter/material.dart';
import 'package:matching_gaming/menu/main_menu_screen.dart';
import 'package:matching_gaming/username_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_native_splash/flutter_native_splash.dart'; // IMPORT INI

// 1. Definisi Game Mode
enum GameMode { zen, blitz, flash, puzzle }
void main() async {
  // 1. Inisialisasi binding
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Tahan Splash Screen (Jangan hilang dulu!)
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // 3. Tunggu selama 2 detik (Delay manual)
  await Future.delayed(const Duration(seconds: 2));

  // 4. Baru jalankan App
  runApp(const ChinchillaMatchApp());
  
  // 5. Buang Splash Screen-nya setelah App jalan
  FlutterNativeSplash.remove();
}


class ChinchillaMatchApp extends StatelessWidget {
  const ChinchillaMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chinchilla Match',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      // Cek dulu apakah user sudah punya nama atau belum
      home: const AppInitializer(),
    );
  }
}

// --- LOGIC PENGECEKAN AWAL ---
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  void _checkUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? name = prefs.getString('user_name');
    
    // Kasih delay dikit biar nggak kaget transisinya
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    if (name != null && name.isNotEmpty) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const MainMenuScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const UsernameScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: Colors.orange)),
    );
  }
}

