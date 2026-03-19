import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:matching_gaming/menu/main_menu_screen.dart';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    // Efek animasi detak jantung pada logo/teks
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _login() async {
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      // Feedback kalau kosong (biar kerasa gamenya)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Isi dulu namamu, Hero! 🐾"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);

    if (!mounted) return;
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (c) => const MainMenuScreen())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE (Sama dengan Menu biar konsisten)
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/bg_chinchilla.png'), // Ganti sesuai assetmu
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. BLUR & DARK OVERLAY
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),

          // 3. KONTEN UTAMA
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // LOGO CHINCHILLA YANG BERDETAK
                    ScaleTransition(
                      scale: Tween(begin: 1.0, end: 1.1).animate(_pulseController),
                      child: Container(
                        height: 120,
                        width: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 20)
                          ],
                          image: const DecorationImage(
                            image: AssetImage('assets/logo.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // TEKS JUDUL STYLE GAME
                    const Text(
                      "IDENTITAS HERO",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                        shadows: [
                          Shadow(color: Colors.orange, offset: Offset(2, 2), blurRadius: 4),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Siapa nama pilot Chinchilla kita?",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 40),

                    // INPUT FIELD STYLE GLASSMORPHISM
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 10)
                        ],
                      ),
                      child: TextField(
                        controller: _nameController,
                        textAlign: TextAlign.center,
                        maxLength: 12,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown),
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: "MASUKKAN NAMA...",
                          hintStyle: TextStyle(color: Colors.brown.withOpacity(0.5), fontSize: 16),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // TOMBOL GAS MAIN (STYLE 3D)
                    GestureDetector(
                      onTap: _login,
                      child: Container(
                        height: 60,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.orange.shade800,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            // Bayangan 3D bawah
                            BoxShadow(
                              color: Colors.orange.shade900,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "GAS MAIN! 🚀",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 50),
                    const Text(
                      "Your progress will be saved automatically.",
                      style: TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}