import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _username = "Username";
  bool _isMuted = false;
  bool _isVibrateOn = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('user_name') ?? "Username";
      _isMuted = prefs.getBool('is_muted') ?? false;
      _isVibrateOn = prefs.getBool('is_vibrate') ?? true;
    });
  }

  void _updateSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'is_muted') _isMuted = value;
      if (key == 'is_vibrate') _isVibrateOn = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Background pake gradasi biar gak flat
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.orange.shade300, Colors.orange.shade100, Colors.white],
          ),
        ),
        child: Stack(
          children: [
            // Ornamen pemanis di background (opsional)
            Positioned(
              top: -50,
              right: -50,
              child: CircleAvatar(radius: 100, backgroundColor: Colors.white.withOpacity(0.2)),
            ),
            
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        const SizedBox(height: 10),
                        _buildProfileCard(),
                        const SizedBox(height: 30),
                        
                        _buildSectionTitle("GAME AUDIO"),
                        _buildSettingTile(
                          title: "Mute Sound",
                          subtitle: "Matikan BGM & Efek Suara",
                          icon: _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          value: _isMuted,
                          activeColor: Colors.redAccent,
                          onChanged: (val) => _updateSetting('is_muted', val),
                        ),
                        
                        const SizedBox(height: 15),
                        _buildSectionTitle("HAPTIC & SYSTEM"),
                        // _buildSettingTile(
                        //   title: "Vibration",
                        //   subtitle: "Getar saat klik kartu",
                        //   icon: _isVibrateOn ? Icons.vibration_rounded : Icons.mobile_off_rounded,
                        //   value: _isVibrateOn,
                        //   activeColor: Colors.teal,
                        //   onChanged: (val) => _updateSetting('is_vibrate', val),
                        // ),

                        const SizedBox(height: 40),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CUSTOM APP BAR ---
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 10)],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.orange, size: 20),
            ),
          ),
          const Expanded(
            child: Center(
              child: Text(
                "GAME SETTINGS",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.brown, letterSpacing: 1.5),
              ),
            ),
          ),
          const SizedBox(width: 40), // Spacing penyeimbang
        ],
      ),
    );
  }

  // --- PROFILE CARD ALA GAME ---
  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(color: Colors.orange.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
            child: const CircleAvatar(
              radius: 35,
              backgroundColor: Colors.white,
              child: Icon(Icons.face_retouching_natural_rounded, color: Colors.orange, size: 40),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("COMMANDER", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(
                _username,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.brown),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10),
      child: Text(
        title,
        style: TextStyle(color: Colors.brown.withOpacity(0.6), fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }

  // --- SETTING TILE YANG DI-UPGRADE ---
  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Color activeColor,
    required Function(bool) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: value ? activeColor.withOpacity(0.5) : Colors.transparent, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          secondary: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: value ? activeColor.withOpacity(0.1) : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: value ? activeColor : Colors.grey),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.brown)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          value: value,
          activeColor: activeColor,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Image.asset('assets/logo.png', height: 60, opacity: const AlwaysStoppedAnimation(0.5)),
        const SizedBox(height: 10),
        const Text(
          "CHINCHILLA WORLD\nv1.0.5 - Stable",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.brown, fontSize: 12, fontWeight: FontWeight.bold, height: 1.5),
        ),
      ],
    );
  }
}