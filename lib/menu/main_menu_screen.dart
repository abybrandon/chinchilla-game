import 'package:flutter/material.dart';
import 'package:matching_gaming/menu/setting_screen.dart'; // Pastikan path ini bener di project lu
import 'dart:ui'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'package:matching_gaming/game%20screen/game_screen.dart';
import 'package:matching_gaming/main.dart';
import 'package:matching_gaming/puzzle%20slide/puzzle_slide_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  
  // --- STATE DATA USER & SETTINGS ---
  String _username = "Username"; 
  bool _isMuted = false;
  bool _isVibrateOn = true;

  @override
  void initState() {
    super.initState();
    _loadAllSettings(); // Ambil semua data pas aplikasi nyala
    
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  // --- FUNGSI LOAD DATA DARI STORAGE ---
  void _loadAllSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('user_name') ?? "Username";
      _isMuted = prefs.getBool('is_muted') ?? false;
      _isVibrateOn = prefs.getBool('is_vibrate') ?? true;
    });
    print("Data Loaded: $_username, Mute: $_isMuted, Vibrate: $_isVibrateOn");
  }

  // --- LOGIKA LOGOUT ---
  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (context) => const ChinchillaMatchApp()),
      (route) => false
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE UTAMA (Lapisan paling bawah)
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/bg_chinchilla.png'), 
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // 2. GRADIENT OVERLAY
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.white.withOpacity(0.1),
                ],
              ),
            ),
          ),

          // 3. KONTEN UTAMA & TOMBOL
          SafeArea(
            child: Stack(
              children: [
                // --- LAYER A: KONTEN MENU (Ditaruh duluan agar di belakang Layer B) ---
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),
                        
                        // WELCOME LABEL
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.orange, width: 1),
                          ),
                          child: Text(
                            "HI, $_username! 🔥", 
                            style: const TextStyle(
                              color: Colors.white, 
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // LOGO ANIMASI (MELAYANG)
                        AnimatedBuilder(
                          animation: _floatController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, 15 * _floatController.value),
                              child: child,
                            );
                          },
                          child: Container(
                            height: 160, width: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 6),
                              boxShadow: const [
                                BoxShadow(color: Colors.black45, blurRadius: 25)
                              ],
                              image: const DecorationImage(
                                image: AssetImage('assets/logo.png'), 
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 25),
                        
                        // JUDUL GAME
                        Text(
                          'CHINCHILLA\nWORLD',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 0.9,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: Colors.orange.shade900, 
                                offset: const Offset(4, 4), 
                                blurRadius: 8
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 45),

                        // LIST TOMBOL MENU (MODES)
                        _menuBtn(context, "ZEN MODE", "Santai & Tenang", Icons.self_improvement, Colors.teal, GameMode.zen),
                        _menuBtn(context, "BLITZ MODE", "Adu Kecepatan!", Icons.bolt, Colors.redAccent, GameMode.blitz),
                        _menuBtn(context, "FLASH MEMORY", "Ingatan Super!", Icons.auto_awesome, Colors.purple, GameMode.flash),
                        _menuBtn(context, "PUZZLE SLIDE", "Geser & Susun!", Icons.extension, Colors.brown, GameMode.puzzle),
                        
                        const SizedBox(height: 40),
                        
                        // FOOTER & VERSION
                        TextButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, color: Colors.white70, size: 18),
                          label: const Text(
                            "Logout / Ganti Akun", 
                            style: TextStyle(color: Colors.white70, fontSize: 14)
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "v1.0.5 - Official Release Candidate", 
                          style: TextStyle(color: Colors.white38, fontSize: 11)
                        ),
                        const Text(
                          "Made with 🧡 by Abi", 
                          style: TextStyle(color: Colors.white38, fontSize: 10)
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // --- LAYER B: TOMBOL SETTINGS (Ditaruh paling bawah di Stack agar di PALING DEPAN) ---
                Positioned(
                  top: 10,
                  right: 20,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque, // Memastikan area klik sensitif
                    onTap: () {
                      print("Setting Button Pressed!"); // Cek di console log
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsScreen()),
                      ).then((_) {
                        _loadAllSettings(); // Refresh data pas balik
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.orange.shade700, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4))
                        ],
                      ),
                      child: Icon(
                        Icons.settings, 
                        color: Colors.orange.shade900, 
                        size: 30
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET TOMBOL MENU REUSABLE ---
  Widget _menuBtn(BuildContext context, String title, String sub, IconData icon, Color col, GameMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
      child: InkWell(
        onTap: () {
          if (mode == GameMode.puzzle) {
            Navigator.push(context, MaterialPageRoute(builder: (c) => const PuzzleScreen(imagePath: 'assets/chinchilla_puzzle.png')));
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (c) => GameScreen(mode: mode)));
          }
        },
        borderRadius: BorderRadius.circular(25),
        child: Container(
          height: 95,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.98),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: col.withOpacity(0.4),
                offset: const Offset(0, 8),
                blurRadius: 0, 
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 85,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: col,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(21),
                    bottomLeft: Radius.circular(21),
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 42),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, 
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey.shade900)
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub, 
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade600)
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 25),
                child: Icon(Icons.play_circle_fill_rounded, color: col, size: 35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}