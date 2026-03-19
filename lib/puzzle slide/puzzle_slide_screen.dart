import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart'; 
import 'package:shared_preferences/shared_preferences.dart';

class PuzzleScreen extends StatefulWidget {
  final String imagePath; 
  const PuzzleScreen({super.key, required this.imagePath});

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> with TickerProviderStateMixin {
  // --- AUDIO CONTROLLERS ---
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  // --- SETTINGS & USER STATE ---
  bool _isMuted = false;
  bool _isVibrateOn = true;
  String _username = "Bi"; // Variabel username agar tidak error

  // --- GAME STATE ---
  int _currentLevel = 1;
  late int _gridSize; 
  late List<int> _tiles;
  bool _win = false;
  final double puzzleSize = 300.0;
  late String _currentImagePath;

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.imagePath; 
    
    // Inisialisasi awal level
    _gridSize = _currentLevel == 3 ? 5 : 3;
    int totalTiles = _gridSize * _gridSize;
    _tiles = List.generate(totalTiles, (i) => i);
    _shuffleTiles(totalTiles); 

    // Ambil setting user (termasuk username)
    _initAudioSettings();
  }

  void _initAudioSettings() async {
    await _loadSettings();
    _startBgm();
  }

  // --- LOAD DATA DARI SHARED PREFERENCES ---
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        // Mengambil username yang diinput di awal, default "Bi"
        _username = prefs.getString('user_name') ?? "Bi"; 
        _isMuted = prefs.getBool('is_muted') ?? false;
        _isVibrateOn = prefs.getBool('is_vibrate') ?? true;
      });
    }
  }

  // --- LOGIC AUDIO ---
  void _startBgm() async {
    if (_isMuted) return; 
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.3); 
      await _bgmPlayer.play(AssetSource('audio/bgm_game.mp3'));
    } catch (e) {
      debugPrint("Error BGM: $e");
    }
  }

  void _playSfx(String fileName) async {
    if (_isMuted) return; 
    try {
      await _sfxPlayer.stop(); 
      await _sfxPlayer.play(AssetSource('audio/$fileName'));
    } catch (e) {
      debugPrint("Error SFX: $e");
    }
  }

  // --- LOGIC VIBRATION ---
  void _vibrate(HapticFeedbackType type) {
    if (!_isVibrateOn) return;
    switch (type) {
      case HapticFeedbackType.light: HapticFeedback.lightImpact(); break;
      case HapticFeedbackType.medium: HapticFeedback.mediumImpact(); break;
      case HapticFeedbackType.heavy: HapticFeedback.heavyImpact(); break;
      case HapticFeedbackType.vibrate: HapticFeedback.vibrate(); break;
      case HapticFeedbackType.selection: HapticFeedback.selectionClick(); break;
    }
  }

  // --- LOGIC GAMEPLAY ---
  void _setupLevel() {
    _vibrate(HapticFeedbackType.medium);
    setState(() {
      _win = false;
      _gridSize = _currentLevel == 3 ? 5 : 3;
      int totalTiles = _gridSize * _gridSize;
      _tiles = List.generate(totalTiles, (i) => i);
      _shuffleTiles(totalTiles);
    });
  }

  void _shuffleTiles(int total) {
    Random random = Random();
    int shuffleSteps = _currentLevel == 3 ? 200 : 100;
    for (int i = 0; i < shuffleSteps; i++) {
      int hole = _currentLevel == 1 ? (random.nextBool() ? 7 : 8) : total - 1;
      int holeIdx = _tiles.indexOf(hole);
      List<int> neighbors = _getNeighbors(holeIdx);
      int moveIdx = neighbors[random.nextInt(neighbors.length)];
      int temp = _tiles[holeIdx];
      _tiles[holeIdx] = _tiles[moveIdx];
      _tiles[moveIdx] = temp;
    }
  }

  List<int> _getNeighbors(int index) {
    List<int> neighbors = [];
    int r = index ~/ _gridSize;
    int c = index % _gridSize;
    if (r > 0) neighbors.add(index - _gridSize);
    if (r < _gridSize - 1) neighbors.add(index + _gridSize);
    if (c > 0) neighbors.add(index - 1);
    if (c < _gridSize - 1) neighbors.add(index + 1);
    return neighbors;
  }

  void _onTileClick(int index) {
    if (_win) return;
    List<int> holesIdx = [];
    if (_currentLevel == 1) {
      holesIdx.add(_tiles.indexOf(7));
      holesIdx.add(_tiles.indexOf(8));
    } else {
      holesIdx.add(_tiles.indexOf((_gridSize * _gridSize) - 1));
    }
    
    for (int holeIdx in holesIdx) {
      if (_isAdjacent(index, holeIdx)) {
        _swap(index, holeIdx);
        break;
      }
    }
  }

  bool _isAdjacent(int idx1, int idx2) {
    int r1 = idx1 ~/ _gridSize; int c1 = idx1 % _gridSize;
    int r2 = idx2 ~/ _gridSize; int c2 = idx2 % _gridSize;
    return (r1 == r2 && (c1 - c2).abs() == 1) || (c1 == c2 && (r1 - r2).abs() == 1);
  }

  void _swap(int i, int j) {
    _playSfx('sfx_flip.mp3'); 
    _vibrate(HapticFeedbackType.light);
    setState(() {
      int temp = _tiles[i];
      _tiles[i] = _tiles[j];
      _tiles[j] = temp;
    });
    Future.delayed(const Duration(milliseconds: 150), _checkWin);
  }

  void _checkWin() {
    bool isAllCorrect = true;
    if (_currentLevel == 1) {
      for (int i = 0; i < 7; i++) {
        if (_tiles[i] != i) { isAllCorrect = false; break; }
      }
    } else {
      for (int i = 0; i < _tiles.length; i++) {
        if (_tiles[i] != i) { isAllCorrect = false; break; }
      }
    }

    if (isAllCorrect && !_win) {
      _playSfx('sfx_win.mp3'); 
      _vibrate(HapticFeedbackType.heavy);
      setState(() => _win = true);
    }
  }

  void _nextLevel() {
    _vibrate(HapticFeedbackType.selection);
    if (_currentLevel < 3) {
      _currentLevel++;
      setState(() {
        if (_currentLevel == 2) _currentImagePath = 'assets/chinchilla_puzzle2.png';
        else if (_currentLevel == 3) _currentImagePath = 'assets/chinchilla_puzzle3.png';
      });
      _setupLevel();
    } else {
      Navigator.pop(context); 
    }
  }

  @override
  void dispose() {
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }

  // --- UI BUILDER ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [Colors.orange.shade100, Colors.orange.shade300],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildGameHeader(),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStatusBadge(),
                    const SizedBox(height: 25),
                    _buildPuzzleBoard(),
                    const SizedBox(height: 35),
                    _buildControls(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade800, width: 3),
        boxShadow: [
          BoxShadow(color: Colors.orange.shade900.withOpacity(0.5), offset: const Offset(0, 5), blurRadius: 0),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleIconButton(Icons.close, Colors.redAccent, () => Navigator.pop(context)),
          Text(
            "PUZZLE LV $_currentLevel",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange.shade900),
          ),
          _circleIconButton(Icons.refresh, Colors.blueAccent, _setupLevel),
        ],
      ),
    );
  }

  Widget _circleIconButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color, shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
      decoration: BoxDecoration(
        color: _win ? Colors.greenAccent.shade700 : Colors.black87,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Text(
        _win 
          ? "LEVEL CLEAR, $_username! 🏆" 
          : (_currentLevel == 3 
              ? "FINAL BOSS: 5x5 🔥" 
              : "SLIDE IT, $_username! ⚡"),
        style: const TextStyle(
          color: Colors.white, 
          fontWeight: FontWeight.bold, 
          fontSize: 15, 
          letterSpacing: 1.1,
          shadows: [Shadow(color: Colors.black45, offset: Offset(1, 1), blurRadius: 2)]
        ),
      ),
    );
  }

  Widget _buildPuzzleBoard() {
    return Container(
      width: puzzleSize + 30,
      height: puzzleSize + 30,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.orange.shade900, 
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(color: Colors.black45, blurRadius: 20, offset: const Offset(0, 10)),
          const BoxShadow(color: Colors.white24, offset: Offset(-3, -3), blurRadius: 5),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _gridSize, 
            crossAxisSpacing: _win ? 0 : 3, 
            mainAxisSpacing: _win ? 0 : 3,
          ),
          itemCount: _tiles.length, 
          itemBuilder: (c, i) {
            int val = _tiles[i];
            bool isHole = _currentLevel == 1 ? (val == 7 || val == 8) : (val == (_gridSize * _gridSize) - 1);

            if (isHole && !_win) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(5),
                ),
              );
            }

            return GestureDetector(
              onTap: () => _onTileClick(i),
              child: Container(
                decoration: BoxDecoration(
                  border: _win ? null : Border.all(color: Colors.white.withOpacity(0.5), width: 1),
                  borderRadius: BorderRadius.circular(_win ? 0 : 10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_win ? 0 : 8),
                  child: OverflowBox(
                    maxWidth: puzzleSize,
                    maxHeight: puzzleSize,
                    alignment: Alignment(
                      (val % _gridSize) * (2 / (_gridSize - 1)) - 1.0, 
                      (val ~/ _gridSize) * (2 / (_gridSize - 1)) - 1.0
                    ),
                    child: Image.asset(
                      _currentImagePath, 
                      width: puzzleSize, 
                      height: puzzleSize, 
                      fit: BoxFit.cover
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildControls() {
    if (_win) {
      return TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        builder: (context, double val, child) {
          return Transform.scale(
            scale: val,
            child: ElevatedButton(
              onPressed: _nextLevel,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 18),
                shape: const StadiumBorder(),
                elevation: 10,
                side: const BorderSide(color: Colors.white, width: 3),
              ),
              child: Text(
                _currentLevel == 3 ? "VICTORY! BALIK MENU" : "NEXT LEVEL >>", 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          );
        }
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        "TIPS: Geser kepingan ke kotak kosong!", 
        style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 12)
      ),
    );
  }
}

enum HapticFeedbackType { light, medium, heavy, vibrate, selection }