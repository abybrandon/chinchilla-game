import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:matching_gaming/main.dart'; 
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  const GameScreen({super.key, required this.mode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _isMuted = false;
  bool _isVibrateOn = true;
  String _username = "Bi"; 

  final List<String> _allChinchillas = List.generate(19, (i) => 'assets/chinchilla${i + 1}.png');
  
  int _currentLevel = 1;
  int _gridCols = 3;
  List<String> _gameCards = [];
  List<bool> _isFlipped = [];
  List<bool> _isMatched = [];
  int? _firstClick;
  bool _busy = false;
  bool _isGameOver = false; 
  int _secondsLeft = 30; 
  int _maxSeconds = 30;
  int _flashCountdown = 3; 
  bool _isIntipPhase = false; 
  Timer? _timer;
  
  String _bgImagePath = 'assets/chinchilla1.png';

  @override
  void initState() {
    super.initState();
    _initGameAndSettings();
  }

  void _initGameAndSettings() async {
    await _loadSettings();
    _setupLevelConfig();
    _startBgm();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _username = prefs.getString('user_name') ?? "Bi"; 
        _isMuted = prefs.getBool('is_muted') ?? false;
        _isVibrateOn = prefs.getBool('is_vibrate') ?? true;
      });
    }
  }

  void _startBgm() async {
    if (_isMuted) return; 
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.4);
      await _bgmPlayer.play(AssetSource('audio/bgm_game.mp3'));
    } catch (e) {
      debugPrint("Error loading BGM: $e");
    }
  }

  void _playSfx(String fileName) {
    if (_isMuted) return; 
    _sfxPlayer.play(AssetSource('audio/$fileName'));
  }

  void _vibrate(HapticFeedbackType type) {
    if (!_isVibrateOn) return;
    switch (type) {
      case HapticFeedbackType.light: HapticFeedback.lightImpact(); break;
      case HapticFeedbackType.medium: HapticFeedback.mediumImpact(); break;
      case HapticFeedbackType.heavy: HapticFeedback.heavyImpact(); break;
      case HapticFeedbackType.selection: HapticFeedback.selectionClick(); break;
      case HapticFeedbackType.vibrate: HapticFeedback.vibrate(); break;
    }
  }

  void _setupLevelConfig() {
    int pairCount;
    if (_currentLevel == 1) { _gridCols = 3; pairCount = 6; }
    else if (_currentLevel == 2) { _gridCols = 4; pairCount = 8; }
    else { _gridCols = 6; pairCount = 18; }
    
    _bgImagePath = _allChinchillas[math.Random().nextInt(_allChinchillas.length)];
    _setupGame(pairCount);
  }

  void _setupGame(int pairCount) {
    bool isFlash = widget.mode == GameMode.flash;
    List<String> pool = List.from(_allChinchillas)..shuffle();
    List<String> selectedImages = pool.sublist(0, pairCount);

    _gameCards = [...selectedImages, ...selectedImages]..shuffle();
    int totalCards = _gameCards.length;
    
    _isFlipped = List.filled(totalCards, false);
    _isMatched = List.filled(totalCards, false);
    
    _maxSeconds = isFlash ? (20 + (_currentLevel * 15)) : (20 + (_currentLevel * 10));
    if (widget.mode == GameMode.zen) _maxSeconds = 999;
    
    _secondsLeft = _maxSeconds;
    _flashCountdown = _currentLevel == 3 ? 6 : 3; 
    _busy = false;
    _isGameOver = false; 
    _firstClick = null;

    if (isFlash) {
      _isIntipPhase = true;
      _isFlipped = List.filled(totalCards, true); 
      _busy = true; 
      
      Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) { t.cancel(); return; }
        setState(() {
          if (_flashCountdown > 1) {
            _flashCountdown--;
            _playSfx('sfx_tick.mp3');
            _vibrate(HapticFeedbackType.medium);
          } else {
            t.cancel();
            _isIntipPhase = false;
            _isFlipped = List.filled(totalCards, false); 
            _busy = false; 
            _vibrate(HapticFeedbackType.heavy);
            _startTimer(); 
          }
        });
      });
    } else {
      _isIntipPhase = false;
      _startTimer();
    }
  }

  void _startTimer() {
    if (widget.mode == GameMode.zen) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _isGameOver) { t.cancel(); return; }
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
        if (_secondsLeft <= 5) {
          _playSfx('sfx_tick.mp3');
          _vibrate(HapticFeedbackType.vibrate);
        }
      } else {
        t.cancel();
        _isGameOver = true; 
        _showGameOver(false);
      }
    });
  }

  void _handleTap(int index) {
    if (_busy || _isFlipped[index] || _isMatched[index] || _isGameOver) return;
    _playSfx('sfx_flip.mp3');
    _vibrate(HapticFeedbackType.selection);
    setState(() => _isFlipped[index] = true);

    if (_firstClick == null) {
      _firstClick = index;
    } else {
      _busy = true;
      if (_gameCards[_firstClick!] == _gameCards[index]) {
        Timer(const Duration(milliseconds: 300), () {
          if (mounted && !_isGameOver) {
            _playSfx('sfx_match.mp3');
            _vibrate(HapticFeedbackType.medium);
            setState(() {
              _isMatched[_firstClick!] = true;
              _isMatched[index] = true;
              _firstClick = null;
              _busy = false;
              if (_isMatched.every((e) => e)) { 
                _isGameOver = true; _timer?.cancel(); _showGameOver(true); 
              }
            });
          }
        });
      } else {
        Timer(const Duration(milliseconds: 600), () {
          if (mounted && !_isGameOver) {
            setState(() {
              _isFlipped[_firstClick!] = false;
              _isFlipped[index] = false;
              _firstClick = null;
              _busy = false;
            });
          }
        });
      }
    }
  }

  void _showGameOver(bool win) {
    _bgmPlayer.pause();
    _playSfx(win ? 'sfx_win.mp3' : 'sfx_lose.mp3');
    _vibrate(HapticFeedbackType.heavy);

    showDialog(context: context, barrierDismissible: false, builder: (c) => AlertDialog(
      backgroundColor: Colors.orange.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25), side: BorderSide(color: Colors.orange, width: 4)),
      title: Text(win ? "LEVEL $_currentLevel CLEAR! 🏆" : "GAGAL.. 💀", textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Text(win ? "Memori lu ngeri, $_username! 🔥" : "Ayo fokus lagi, $_username!", textAlign: TextAlign.center),
      actions: [
        Center(
          child: Column(
            children: [
              if (win && _currentLevel < 3)
                ElevatedButton(
                  onPressed: () { 
                    Navigator.pop(context); 
                    if (!_isMuted) _bgmPlayer.resume();
                    setState(() { _currentLevel++; _setupLevelConfig(); }); 
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: StadiumBorder()),
                  child: const Text("NEXT LEVEL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                )
              else
                ElevatedButton(
                  onPressed: () { 
                    Navigator.pop(context); 
                    if (!_isMuted) _bgmPlayer.resume();
                    _setupLevelConfig(); 
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: StadiumBorder()),
                  child: const Text("COBA LAGI", style: TextStyle(color: Colors.white)),
                ),
              const SizedBox(height: 10),
              TextButton(onPressed: () => Navigator.popUntil(context, (r) => r.isFirst), child: const Text("BALIK MENU")),
            ],
          ),
        )
      ],
    ));
  }

  @override
  void dispose() { 
    _timer?.cancel(); 
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    super.dispose(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. BACKGROUND GRADIENT GAME STYLE
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  Colors.orange.shade100, 
                  Colors.orange.shade300, // Gelap di pinggir (Vignette)
                ],
              ),
            ),
          ),
          // Background Image (Maskot)
          Positioned.fill(
            child: Opacity(
              opacity: 0.08, 
              child: Padding(
                padding: const EdgeInsets.all(50.0),
                child: Image.asset(_bgImagePath, fit: BoxFit.contain),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                _buildGameHeader(), // HEADER BARU
                if (widget.mode != GameMode.zen) _buildTimerBar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _gridCols,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: _gameCards.length,
                      itemBuilder: (c, i) => _buildAnimatedCard(i),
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

  // --- UI COMPONENTS ---

  Widget _buildGameHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade800, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.shade900.withOpacity(0.5),
            offset: const Offset(0, 6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleBtn(Icons.close, Colors.redAccent, () => Navigator.pop(context)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.mode.name.toUpperCase(), 
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange.shade900, letterSpacing: 1.5)
              ),
              Text(
                "LEVEL $_currentLevel", 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87)
              ),
            ],
          ),
          _circleBtn(Icons.refresh, Colors.blueAccent, () {
            _timer?.cancel();
            _setupLevelConfig();
          }),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, Color col, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: col, 
          shape: BoxShape.circle, 
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildTimerBar() {
    double progress = (_secondsLeft / _maxSeconds).clamp(0, 1);
    Color barColor = _secondsLeft <= 5 ? Colors.red : Colors.greenAccent.shade700;

    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 25, 40, 10),
      child: Column(
        children: [
          // Border HP Bar Style
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 14,
                backgroundColor: Colors.grey.shade800,
                color: barColor,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "TIME: $_secondsLeft s", 
            style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.bold, fontSize: 14)
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedCard(int index) {
    bool isFlipped = _isFlipped[index] || _isMatched[index];
    return GestureDetector(
      onTap: () => _handleTap(index),
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: isFlipped ? 180 : 0),
        duration: const Duration(milliseconds: 300),
        builder: (context, double angle, child) {
          bool isBack = angle >= 90;
          return Transform(
            transform: Matrix4.identity()..setEntry(3, 2, 0.002)..rotateY(angle * math.pi / 180),
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                // Warna card dibuat lebih kontras
                color: _isMatched[index] 
                    ? Colors.greenAccent.shade400 
                    : (isBack ? Colors.white : Colors.orange.shade500),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    offset: isFlipped ? const Offset(0, 2) : const Offset(0, 5),
                    blurRadius: isFlipped ? 2 : 0,
                  ),
                ],
              ),
              child: isBack 
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(_gameCards[index], fit: BoxFit.cover),
                      ),
                    ),
                  )
                : Center(
                    child: Icon(
                      Icons.star_rounded, 
                      color: Colors.white, 
                      size: _currentLevel == 3 ? 24 : 35,
                      shadows: const [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
                    )
                  ),
            ),
          );
        },
      ),
    );
  }
}

enum HapticFeedbackType { medium, light, selection, vibrate, heavy }