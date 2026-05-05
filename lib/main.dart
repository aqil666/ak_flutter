import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

// =============================================
// MAIN ENTRY POINT
// =============================================
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SmartKidsApp());
}

// =============================================
// THEME & CONSTANTS
// =============================================
class AppTheme {
  static const Color primary = Color(0xFFFF6B6B);
  static const Color secondary = Color(0xFF4ECDC4);
  static const Color accent = Color(0xFFFFE66D);
  static const Color purple = Color(0xFFA855F7);
  static const Color orange = Color(0xFFFF9F43);
  static const Color green = Color(0xFF26de81);
  static const Color bg = Color(0xFFFFF9F0);
  static const Color card = Colors.white;
  static const Color textDark = Color(0xFF2D3436);
  static const Color textLight = Color(0xFF636E72);

  static const String firebaseHost =
      'https://mobileappass3-default-rtdb.asia-southeast1.firebasedatabase.app';

  static ThemeData get theme => ThemeData(
    fontFamily: 'Nunito',
    colorScheme: ColorScheme.fromSeed(seedColor: primary),
    scaffoldBackgroundColor: bg,
    useMaterial3: true,
  );
}

// =============================================
// AUTH STATE MANAGER (Simple In-Memory)
// =============================================
class AuthManager {
  static String? _currentUser;
  static String? get currentUser => _currentUser;
  static bool get isLoggedIn => _currentUser != null;

  // Hardcoded demo users (in real app, use Firebase Auth)
  static final Map<String, String> _users = {
    'aqil': 'aqildanish',
    'Madam Akma': 'madamakma',
    'user': 'user1234',
  };

  static bool login(String username, String password) {
    if (_users.containsKey(username) && _users[username] == password) {
      _currentUser = username;
      return true;
    }
    return false;
  }

  static void logout() => _currentUser = null;
}

// =============================================
// FIREBASE SERVICE
// =============================================
class FirebaseService {
  static Timer? _timer;
  static final _controller = StreamController<Map<String, dynamic>>.broadcast();

  static Stream<Map<String, dynamic>> get sensorStream => _controller.stream;

  static void startListening() {
    _timer?.cancel();
    _fetchData(); // fetch immediately
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _fetchData());
  }

  static void stopListening() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> _fetchData() async {
    try {
      final url = Uri.parse('${AppTheme.firebaseHost}/MobileApp.json');
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data is Map) {
          _controller.add(Map<String, dynamic>.from(data));
        }
      }
    } catch (_) {
      // Silently handle errors - use last known data
    }
  }

  static Future<bool> sendCommand(String command) async {
    try {
      final url = Uri.parse('${AppTheme.firebaseHost}/Commands.json');
      final response = await http
          .put(url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'command': command, 'timestamp': DateTime.now().toIso8601String()}))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

// =============================================
// MAIN APP WIDGET
// =============================================
class SmartKidsApp extends StatelessWidget {
  const SmartKidsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartKids IoT',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

// =============================================
// SPLASH SCREEN
// =============================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _scale = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 1.0)));
    _ctrl.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginPage()));
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53), Color(0xFFFFE66D)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scale,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text('🌟', style: TextStyle(fontSize: 64)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    const Text(
                      'SmartKids IoT',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Monitor Pintar untuk Kanak-Kanak 🎈',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================
// LOGIN PAGE
// =============================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;

  final List<String> _emojis = ['🌟', '🎈', '🚀', '🌈', '🦋', '🎉'];
  int _emojiIdx = 0;
  Timer? _emojiTimer;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _bounceAnim = Tween<double>(begin: 0, end: -10).animate(
        CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));
    _bounceCtrl.repeat(reverse: true);

    _emojiTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      setState(() => _emojiIdx = (_emojiIdx + 1) % _emojis.length);
    });
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _emojiTimer?.cancel();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    final ok = AuthManager.login(_userCtrl.text.trim(), _passCtrl.text.trim());

    if (!mounted) return;

    if (ok) {
      Navigator.pushReplacement(
          context, _fadeRoute(const MainShell()));
    } else {
      setState(() {
        _loading = false;
        _error = 'Username atau password salah! Cuba lagi ya 😊';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF9F0), Color(0xFFFFECEC)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                // Bouncing emoji
                AnimatedBuilder(
                  animation: _bounceAnim,
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, _bounceAnim.value),
                    child: Text(_emojis[_emojiIdx],
                        style: const TextStyle(fontSize: 72)),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Selamat Datang!',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark)),
                const SizedBox(height: 6),
                const Text('Log masuk untuk teruskan',
                    style: TextStyle(
                        fontSize: 16, color: AppTheme.textLight)),
                const SizedBox(height: 40),

                // Demo hint
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accent),
                  ),
                  child: const Row(
                    children: [
                      Text('💡', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cuba: admin / admin123\natau demo / demo123',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Username field
                _buildTextField(
                  controller: _userCtrl,
                  label: 'Username',
                  icon: '👤',
                  hint: 'Masukkan username',
                ),
                const SizedBox(height: 16),

                // Password field
                _buildTextField(
                  controller: _passCtrl,
                  label: 'Password',
                  icon: '🔒',
                  hint: 'Masukkan password',
                  isPassword: true,
                ),
                const SizedBox(height: 12),

                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Text('❌'),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(_error!,
                                style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),

                const SizedBox(height: 28),

                // Login Button
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      elevation: 5,
                      shadowColor: AppTheme.primary.withOpacity(0.4),
                    ),
                    child: _loading
                        ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                        : const Text('🚀  Log Masuk',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 40),
                Text('SmartKids IoT v1.0 🌟',
                    style: TextStyle(
                        color: AppTheme.textLight.withOpacity(0.6),
                        fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String icon,
    required String hint,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 4))
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && _obscure,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textLight),
            onPressed: () => setState(() => _obscure = !_obscure),
          )
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          floatingLabelStyle: const TextStyle(
              color: AppTheme.primary, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// =============================================
// MAIN SHELL (Bottom Navigation)
// =============================================
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  final List<Widget> _pages = const [
    HomePage(),
    FeaturesPage(),
    DetailPage(),
    SettingsPage(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: '🏠', label: 'Home'),
    _NavItem(icon: '⚡', label: 'Features'),
    _NavItem(icon: '📊', label: 'Detail'),
    _NavItem(icon: '⚙️', label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    FirebaseService.startListening();
  }

  @override
  void dispose() {
    FirebaseService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) =>
            FadeTransition(opacity: anim, child: child),
        child: KeyedSubtree(
          key: ValueKey(_idx),
          child: _pages[_idx],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == _idx;
              return GestureDetector(
                onTap: () => setState(() => _idx = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primary.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(item.icon,
                          style: TextStyle(
                              fontSize: selected ? 26 : 22)),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selected
                              ? AppTheme.primary
                              : AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

// =============================================
// HOME PAGE
// =============================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> _data = {};
  bool _alertActive = false;
  late Timer _timeTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    FirebaseService.sensorStream.listen((data) {
      if (mounted) {
        setState(() {
          _data = data;
          final gas = double.tryParse(data['gas']?.toString() ?? '0') ?? 0;
          final dist = double.tryParse(data['distance']?.toString() ?? '999') ?? 999;
          final soil = double.tryParse(data['soil']?.toString() ?? '0') ?? 0;
          _alertActive = gas > 2000 || dist < 15 || soil > 1500;
        });
      }
    });
    _timeTimer = Timer.periodic(const Duration(seconds: 1),
            (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timeTimer.cancel();
    super.dispose();
  }

  String get _greeting {
    final h = _now.hour;
    if (h < 12) return 'Selamat Pagi';
    if (h < 17) return 'Selamat Petang';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildStatusBanner(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('📡 Data Sensor'),
                  const SizedBox(height: 12),
                  _buildSensorCards(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('🎈 Status Sistem'),
                  const SizedBox(height: 12),
                  _buildSystemStatus(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('🌈 Aktiviti Terkini'),
                  const SizedBox(height: 12),
                  _buildActivityLog(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_greeting, ${AuthManager.currentUser ?? "Pengguna"}! 👋',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_now.day}/${_now.month}/${_now.year} • ${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text('🌟', style: TextStyle(fontSize: 28)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _alertActive
              ? [AppTheme.primary, const Color(0xFFFF8E53)]
              : [AppTheme.secondary, const Color(0xFF26de81)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (_alertActive ? AppTheme.primary : AppTheme.secondary)
                .withOpacity(0.35),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          Text(_alertActive ? '🚨' : '✅',
              style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _alertActive ? 'AMARAN AKTIF!' : 'Semua Selamat!',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900),
                ),
                Text(
                  _alertActive
                      ? 'Sila periksa sensor segera'
                      : 'Sistem berjalan normal',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.9), fontSize: 13),
                ),
              ],
            ),
          ),
          if (_alertActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('!',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20)),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark));
  }

  Widget _buildSensorCards() {
    final dist = _data['distance']?.toString() ?? '--';
    final gas = _data['gas']?.toString() ?? '--';
    final soil = _data['soil']?.toString() ?? '--';

    final distVal = double.tryParse(dist) ?? 0;
    final gasVal = double.tryParse(gas) ?? 0;
    final soilVal = double.tryParse(soil) ?? 0;

    return Row(
      children: [
        Expanded(
          child: _SensorCard(
            emoji: '📏',
            label: 'Jarak',
            value: distVal > 0 ? '${dist.contains('.') ? double.parse(dist).toStringAsFixed(1) : dist} cm' : '--',
            color: distVal < 15 ? AppTheme.primary : AppTheme.secondary,
            status: distVal < 15 ? 'Terlalu Dekat!' : 'Selamat',
            progress: distVal > 0 ? (1 - (distVal / 400).clamp(0, 1)) : 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SensorCard(
            emoji: '💨',
            label: 'Gas',
            value: gas != '--' ? gas : '--',
            color: gasVal > 2000 ? AppTheme.primary : AppTheme.orange,
            status: gasVal > 2000 ? 'Bahaya!' : 'Normal',
            progress: gasVal > 0 ? (gasVal / 4095).clamp(0, 1) : 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SensorCard(
            emoji: '🌱',
            label: 'Tanah',
            value: soil != '--' ? soil : '--',
            color: soilVal > 1500 ? AppTheme.primary : AppTheme.green,
            status: soilVal > 1500 ? 'Kering!' : 'Basah',
            progress: soilVal > 0 ? (soilVal / 4095).clamp(0, 1) : 0,
          ),
        ),
      ],
    );
  }

  Widget _buildSystemStatus() {
    return Row(
      children: [
        Expanded(
          child: _StatusTile(
              emoji: '💡',
              label: 'LED',
              isOn: _alertActive,
              color: AppTheme.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusTile(
              emoji: '🔔',
              label: 'Buzzer',
              isOn: _alertActive,
              color: AppTheme.orange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusTile(
              emoji: '🔌',
              label: 'Relay',
              isOn: _alertActive,
              color: AppTheme.purple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusTile(
              emoji: '📶',
              label: 'WiFi',
              isOn: true,
              color: AppTheme.secondary),
        ),
      ],
    );
  }

  Widget _buildActivityLog() {
    final logs = [
      '📡 Data diterima dari Firebase',
      '🔄 Sensor dikemas kini',
      '✅ Sistem aktif & berjalan',
      '🌐 WiFi bersambung',
      '🕐 Pengemaskinian setiap 3 saat',
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: List.generate(logs.length, (i) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: i < logs.length - 1
                  ? Border(
                  bottom: BorderSide(
                      color: Colors.grey.withOpacity(0.1), width: 1))
                  : null,
            ),
            child: Row(
              children: [
                Text(logs[i], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;
  final String status;
  final double progress;

  const _SensorCard({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
    required this.status,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textLight)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: color)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 4),
          Text(status,
              style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isOn;
  final Color color;

  const _StatusTile(
      {required this.emoji,
        required this.label,
        required this.isOn,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isOn ? color.withOpacity(0.12) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isOn ? color.withOpacity(0.4) : Colors.grey.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isOn ? color : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(isOn ? 'ON' : 'OFF',
                style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

// =============================================
// FEATURES PAGE
// =============================================
class FeaturesPage extends StatefulWidget {
  const FeaturesPage({super.key});
  @override
  State<FeaturesPage> createState() => _FeaturesPageState();
}

class _FeaturesPageState extends State<FeaturesPage> {
  Map<String, dynamic> _data = {};
  bool _relayManual = false;
  String _cmdStatus = '';

  @override
  void initState() {
    super.initState();
    FirebaseService.sensorStream.listen((data) {
      if (mounted) setState(() => _data = data);
    });
  }

  Future<void> _sendCmd(String cmd) async {
    setState(() => _cmdStatus = 'Menghantar...');
    final ok = await FirebaseService.sendCommand(cmd);
    if (mounted) {
      setState(() => _cmdStatus = ok ? '✅ Berjaya dihantar!' : '❌ Gagal hantar');
    }
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _cmdStatus = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: AppTheme.secondary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4ECDC4), Color(0xFF26de81)],
                  ),
                ),
                child: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('⚡ Features & Kawalan',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900)),
                        Text('Kawal sistem IoT anda',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_cmdStatus.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(_cmdStatus,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700)),
                    ),

                  // Control Panel
                  _buildFeatureSection(),
                  const SizedBox(height: 24),
                  _buildGaugesSection(),
                  const SizedBox(height: 24),
                  _buildQuickStats(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🎛️ Panel Kawalan',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _ControlCard(
              emoji: '🔔',
              label: 'Test Buzzer',
              color: AppTheme.orange,
              onTap: () => _sendCmd('BUZZ_TEST'),
            ),
            _ControlCard(
              emoji: '💡',
              label: 'Test LED',
              color: AppTheme.accent,
              onTap: () => _sendCmd('LED_TEST'),
            ),
            _ControlCard(
              emoji: '🔌',
              label: _relayManual ? 'Relay: ON' : 'Relay: OFF',
              color: _relayManual ? AppTheme.primary : AppTheme.purple,
              onTap: () {
                setState(() => _relayManual = !_relayManual);
                _sendCmd(_relayManual ? 'RELAY_ON' : 'RELAY_OFF');
              },
            ),
            _ControlCard(
              emoji: '🔄',
              label: 'Refresh Data',
              color: AppTheme.secondary,
              onTap: () => _sendCmd('REFRESH'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGaugesSection() {
    final gas = double.tryParse(_data['gas']?.toString() ?? '0') ?? 0;
    final soil = double.tryParse(_data['soil']?.toString() ?? '0') ?? 0;
    final dist = double.tryParse(_data['distance']?.toString() ?? '0') ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('📊 Meter Sensor',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            children: [
              _GaugeRow(
                  label: '💨 Gas (MQ-2)',
                  value: gas,
                  max: 4095,
                  dangerThreshold: 2000,
                  color: AppTheme.orange),
              const SizedBox(height: 16),
              _GaugeRow(
                  label: '🌱 Kelembapan Tanah',
                  value: soil,
                  max: 4095,
                  dangerThreshold: 1500,
                  color: AppTheme.green),
              const SizedBox(height: 16),
              _GaugeRow(
                  label: '📏 Jarak Ultrasonic',
                  value: dist > 400 ? 400 : dist,
                  max: 400,
                  dangerThreshold: 15,
                  color: AppTheme.secondary,
                  invertDanger: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats() {
    final gas = double.tryParse(_data['gas']?.toString() ?? '0') ?? 0;
    final soil = double.tryParse(_data['soil']?.toString() ?? '0') ?? 0;
    final dist = double.tryParse(_data['distance']?.toString() ?? '0') ?? 0;

    final alerts = [
      if (gas > 2000) '💨 Gas melebihi paras selamat',
      if (dist < 15 && dist > 0) '📏 Objek terlalu dekat',
      if (soil > 1500) '🌱 Tanah terlalu kering',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('⚠️ Senarai Amaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        alerts.isEmpty
            ? Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.green.withOpacity(0.3)),
          ),
          child: const Row(
            children: [
              Text('🎉', style: TextStyle(fontSize: 28)),
              SizedBox(width: 12),
              Text('Tiada amaran! Semua OK!',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.green)),
            ],
          ),
        )
            : Column(
          children: alerts.map((a) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Text('🚨'),
                const SizedBox(width: 10),
                Text(a,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary)),
              ],
            ),
          )).toList(),
        ),
      ],
    );
  }
}

class _ControlCard extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ControlCard(
      {required this.emoji,
        required this.label,
        required this.color,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _GaugeRow extends StatelessWidget {
  final String label;
  final double value;
  final double max;
  final double dangerThreshold;
  final Color color;
  final bool invertDanger;

  const _GaugeRow({
    required this.label,
    required this.value,
    required this.max,
    required this.dangerThreshold,
    required this.color,
    this.invertDanger = false,
  });

  bool get isDanger =>
      invertDanger ? value < dangerThreshold : value > dangerThreshold;

  @override
  Widget build(BuildContext context) {
    final progress = (value / max).clamp(0.0, 1.0);
    final barColor = isDanger ? AppTheme.primary : color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13)),
            Text(
              value.toStringAsFixed(0),
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: barColor,
                  fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: barColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 10,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0',
                style: TextStyle(fontSize: 10, color: AppTheme.textLight)),
            if (isDanger)
              Text('⚠️ Bahaya!',
                  style: TextStyle(
                      fontSize: 10,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700)),
            Text(max.toStringAsFixed(0),
                style: TextStyle(fontSize: 10, color: AppTheme.textLight)),
          ],
        ),
      ],
    );
  }
}

// =============================================
// DETAIL PAGE
// =============================================
class DetailPage extends StatefulWidget {
  const DetailPage({super.key});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic> _data = {};
  final List<Map<String, dynamic>> _history = [];
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    FirebaseService.sensorStream.listen((data) {
      if (mounted) {
        setState(() {
          _data = data;
          _history.insert(0, {
            ...data,
            'time': DateTime.now(),
          });
          if (_history.length > 20) _history.removeLast();
        });
      }
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            expandedHeight: 130,
            backgroundColor: AppTheme.purple,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
                  ),
                ),
                child: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('📊 Detail & Analisis',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900)),
                        Text('Maklumat terperinci sensor',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800),
              tabs: const [
                Tab(text: '📡 Live'),
                Tab(text: '📜 History'),
                Tab(text: '📈 Stats'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildLiveTab(),
            _buildHistoryTab(),
            _buildStatsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _DetailCard(
            title: '📏 Sensor Ultrasonic (HC-SR04)',
            emoji: '📏',
            color: AppTheme.secondary,
            fields: [
              _Field('Nilai Semasa', '${_data['distance'] ?? '--'} cm'),
              _Field('Status',
                  (double.tryParse(_data['distance']?.toString() ?? '999') ?? 999) < 15
                      ? '⚠️ Terlalu Dekat!'
                      : '✅ Selamat'),
              _Field('Pin Trig', 'GPIO 5'),
              _Field('Pin Echo', 'GPIO 18'),
              _Field('Ambang Bahaya', '< 15 cm'),
            ],
          ),
          const SizedBox(height: 16),
          _DetailCard(
            title: '💨 Sensor Gas (MQ-2)',
            emoji: '💨',
            color: AppTheme.orange,
            fields: [
              _Field('Nilai Semasa', _data['gas'] ?? '--'),
              _Field('Status',
                  (double.tryParse(_data['gas']?.toString() ?? '0') ?? 0) > 2000
                      ? '🚨 Bahaya!'
                      : '✅ Normal'),
              _Field('Pin ADC', 'GPIO 34'),
              _Field('Julat ADC', '0 - 4095'),
              _Field('Ambang Bahaya', '> 2000'),
            ],
          ),
          const SizedBox(height: 16),
          _DetailCard(
            title: '🌱 Sensor Tanah',
            emoji: '🌱',
            color: AppTheme.green,
            fields: [
              _Field('Nilai Semasa', _data['soil'] ?? '--'),
              _Field('Status',
                  (double.tryParse(_data['soil']?.toString() ?? '0') ?? 0) > 1500
                      ? '🌵 Terlalu Kering!'
                      : '💧 Baik'),
              _Field('Pin ADC', 'GPIO 35'),
              _Field('Julat ADC', '0 - 4095'),
              _Field('Ambang Bahaya', '> 1500'),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_history.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('⏳', style: TextStyle(fontSize: 56)),
            SizedBox(height: 12),
            Text('Menunggu data...',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _history.length,
      itemBuilder: (_, i) {
        final item = _history[i];
        final time = item['time'] as DateTime;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppTheme.purple)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '📏 ${item['distance']} cm  •  💨 ${item['gas']}  •  🌱 ${item['soil']}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textLight),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsTab() {
    if (_history.isEmpty) {
      return const Center(
        child: Text('⏳ Kumpul data dahulu...',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
    }

    final gasVals = _history
        .map((h) => double.tryParse(h['gas']?.toString() ?? '0') ?? 0)
        .toList();
    final soilVals = _history
        .map((h) => double.tryParse(h['soil']?.toString() ?? '0') ?? 0)
        .toList();
    final distVals = _history
        .map((h) => double.tryParse(h['distance']?.toString() ?? '0') ?? 0)
        .toList();

    double avg(List<double> l) => l.isEmpty ? 0 : l.reduce((a, b) => a + b) / l.length;
    double maxV(List<double> l) => l.isEmpty ? 0 : l.reduce(max);
    double minV(List<double> l) => l.isEmpty ? 0 : l.reduce(min);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _StatsCard(
            title: '💨 Gas MQ-2',
            color: AppTheme.orange,
            avg: avg(gasVals),
            max: maxV(gasVals),
            min: minV(gasVals),
            count: gasVals.length,
          ),
          const SizedBox(height: 16),
          _StatsCard(
            title: '🌱 Kelembapan Tanah',
            color: AppTheme.green,
            avg: avg(soilVals),
            max: maxV(soilVals),
            min: minV(soilVals),
            count: soilVals.length,
          ),
          const SizedBox(height: 16),
          _StatsCard(
            title: '📏 Jarak',
            color: AppTheme.secondary,
            avg: avg(distVals),
            max: maxV(distVals),
            min: minV(distVals),
            count: distVals.length,
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final List<_Field> fields;

  const _DetailCard(
      {required this.title,
        required this.emoji,
        required this.color,
        required this.fields});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)]),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ],
            ),
          ),
          ...fields.map((f) => Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: Colors.grey.withOpacity(0.1))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(f.label,
                    style: const TextStyle(
                        color: AppTheme.textLight,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                Text(f.value.toString(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _Field {
  final String label;
  final dynamic value;
  const _Field(this.label, this.value);
}

class _StatsCard extends StatelessWidget {
  final String title;
  final Color color;
  final double avg;
  final double max;
  final double min;
  final int count;

  const _StatsCard(
      {required this.title,
        required this.color,
        required this.avg,
        required this.max,
        required this.min,
        required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(title.split(' ').first,
                    style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title.split(' ').skip(1).join(' '),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    Text('$count bacaan',
                        style: const TextStyle(
                            color: AppTheme.textLight, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _StatBox(
                      label: 'Purata', value: avg.toStringAsFixed(1), color: color)),
              const SizedBox(width: 8),
              Expanded(
                  child: _StatBox(
                      label: 'Maks', value: max.toStringAsFixed(1), color: AppTheme.primary)),
              const SizedBox(width: 8),
              Expanded(
                  child: _StatBox(
                      label: 'Min', value: min.toStringAsFixed(1), color: AppTheme.green)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: color,
                  fontSize: 16)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textLight,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// =============================================
// SETTINGS PAGE
// =============================================
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _autoRefresh = true;
  bool _soundAlert = true;
  String _refreshRate = '3 saat';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 130,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFA855F7)],
                  ),
                ),
                child: const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('⚙️ Settings & Info',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900)),
                        Text('Tetapan dan maklumat sistem',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile Card
                  _buildProfileCard(),
                  const SizedBox(height: 20),
                  // Settings
                  _buildSettingsGroup('🔔 Notifikasi', [
                    _SettingRow(
                      icon: '🔔',
                      title: 'Notifikasi Amaran',
                      subtitle: 'Terima amaran push notification',
                      value: _notifications,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                    _SettingRow(
                      icon: '🔊',
                      title: 'Bunyi Amaran',
                      subtitle: 'Bunyi apabila sensor bahaya',
                      value: _soundAlert,
                      onChanged: (v) => setState(() => _soundAlert = v),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSettingsGroup('📡 Sambungan', [
                    _SettingRow(
                      icon: '🔄',
                      title: 'Auto Refresh',
                      subtitle: 'Kemaskini data secara automatik',
                      value: _autoRefresh,
                      onChanged: (v) => setState(() => _autoRefresh = v),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  // About
                  _buildAboutSection(),
                  const SizedBox(height: 16),
                  // Hardware Info
                  _buildHardwareInfo(),
                  const SizedBox(height: 20),
                  // Logout
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: () {
                        AuthManager.logout();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary, width: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('🚪  Log Keluar',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, Color(0xFFFF8E53)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: AppTheme.primary.withOpacity(0.35),
              blurRadius: 15,
              offset: const Offset(0, 6))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('👤', style: TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AuthManager.currentUser?.toUpperCase() ?? 'PENGGUNA',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900),
                ),
                const Text('SmartKids IoT User',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('✅ Aktif',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textLight,
                    fontSize: 13)),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ℹ️ Tentang App',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 12),
          _InfoRow(label: '📱 App', value: 'SmartKids IoT Dashboard'),
          _InfoRow(label: '🔖 Versi', value: '1.0.0'),
          _InfoRow(label: '🛠️ Framework', value: 'Flutter'),
          _InfoRow(label: '🗄️ Database', value: 'Firebase RTDB'),
          _InfoRow(label: '🌐 Region', value: 'Asia Southeast 1'),
          _InfoRow(label: '👨‍💻 Platform', value: 'Android / iOS'),
        ],
      ),
    );
  }

  Widget _buildHardwareInfo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🔧 Hardware IoT',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 12),
          _InfoRow(label: '💻 MCU', value: 'ESP32'),
          _InfoRow(label: '📏 Sensor 1', value: 'Ultrasonic HC-SR04'),
          _InfoRow(label: '💨 Sensor 2', value: 'Gas MQ-2'),
          _InfoRow(label: '🌱 Sensor 3', value: 'Soil Moisture'),
          _InfoRow(label: '🔔 Output 1', value: 'Buzzer (GPIO 19)'),
          _InfoRow(label: '💡 Output 2', value: 'LED (GPIO 2)'),
          _InfoRow(label: '🔌 Output 3', value: 'Relay (GPIO 23)'),
          _InfoRow(label: '📶 WiFi', value: 'IEEE 802.11 b/g/n'),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
            top: BorderSide(color: Colors.grey.withOpacity(0.1))),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppTheme.textLight, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13)),
        ],
      ),
    );
  }
}

// =============================================
// HELPERS
// =============================================
PageRouteBuilder _fadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
    transitionDuration: const Duration(milliseconds: 400),
  );
}