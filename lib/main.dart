import 'package:flutter/material.dart';
import 'package:herlife/screens/auth_screens.dart';
import 'package:herlife/services/auth_service.dart';
import 'package:herlife/services/tracking_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:herlife/screens/tabs/home_tab.dart';
import 'package:herlife/screens/tabs/track_tab.dart';
import 'package:herlife/screens/tabs/wellness_tab.dart';
import 'package:herlife/screens/tabs/learn_tab.dart';
import 'package:herlife/screens/settings_screen.dart';
import 'package:herlife/screens/tabs/ui.dart';
import 'package:herlife/screens/lifecycle_screen.dart';
import 'package:herlife/widgets/herlife_logo.dart';
import 'package:herlife/core/network/api_client.dart';
import 'package:herlife/core/config/app_config.dart';
import 'package:herlife/widgets/server_config_dialog.dart';
import 'package:herlife/core/tab_nav.dart';
import 'package:herlife/screens/onboarding/onboarding_screen.dart';
import 'package:herlife/services/profile_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.loadPersistedUrl();
  runApp(const HerLifeApp());
}

class HerLifeApp extends StatelessWidget {
  const HerLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'HerLife',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kWine),
        fontFamily: 'sans',
      ),
      home: const AppGate(),
    );
  }
}

/// Professional HerLife Splash & Loading Screen.
class HerLifeSplashScreen extends StatelessWidget {
  final String? subtitle;

  const HerLifeSplashScreen({super.key, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const HerLifeBrandLogo(
              iconSize: 76,
              fontSize: 34,
              direction: Axis.vertical,
              hasBackgroundIcon: true,
            ),
            const SizedBox(height: 24),
            Text(
              subtitle ?? 'Your health, your data, your journey.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 36),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: kWine,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decides the first screen: logged out -> welcome, logged in without a
/// stage -> stage picker, logged in with a stage -> the main app.
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  late final Future<Widget> _destination;

  @override
  void initState() {
    super.initState();
    ApiClient().onUnauthorized = () {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (route) => false,
        );
      }
    };
    _destination = _decide();
  }

  Future<Widget> _decide() async {
    final isValidSession = await AuthService.validateSession();
    if (!isValidSession) return const WelcomeScreen();
        final onboardingDone = await ProfileService.isOnboardingDone();
    if (!onboardingDone) {
      return OnboardingScreen(
        onComplete: () => navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AppGate()),
          (route) => false,
        ),
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final stage = prefs.getString('lifecycle_stage');

    if (stage == null || stage.isEmpty) return const LifecycleScreen();
    return const MainNavigation();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _destination,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const HerLifeSplashScreen();
        }
        return snapshot.data!;
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onLongPress: () => ServerConfigDialog.show(context),
                child: const HerLifeBrandLogo(
                  iconSize: 84,
                  fontSize: 36,
                  direction: Axis.vertical,
                  hasBackgroundIcon: true,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Understand your health. Track your patterns. Get information tailored to your lifecycle stage.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kWine,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()),
                    );
                  },
                  child: const Text(
                    'Create account',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kWine,
                    side: const BorderSide(color: kWine),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: const Text('Log in', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    HomeTab(),
    TrackTab(),
    WellnessTab(),
    LearnTab(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    TabNav.index.value = 0;
    TabNav.index.addListener(_onTabChange);
  }

  @override
  void dispose() {
    TabNav.index.removeListener(_onTabChange);
    super.dispose();
  }

  void _onTabChange() {
    if (mounted && TabNav.index.value != currentIndex) {
      setState(() => currentIndex = TabNav.index.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 68,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final on = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 11,
              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
              color: on ? kWine : Colors.black54,
            );
          }),
        ),
        child: NavigationBar(
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: currentIndex,
          onDestinationSelected: (i) => TabNav.index.value = i,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.track_changes_outlined),
              selectedIcon: Icon(Icons.track_changes),
              label: 'Track',
            ),
            NavigationDestination(
              icon: Icon(Icons.self_improvement_outlined),
              selectedIcon: Icon(Icons.self_improvement),
              label: 'Wellness',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

// PASTE THIS OVER the existing `class CheckInScreen` and `_CheckInScreenState`
// in lib/main.dart. It uses only imports main.dart already has
// (material, SharedPreferences, TrackingService, kBg, kBlush, kWine).

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  String? mood;
  int? energy; // 1 (low) to 5 (high), optional
  final Set<String> symptoms = {};
  final TextEditingController _note = TextEditingController();
  bool _saving = false;

  // The mood words must stay exactly as they are: the backend, Home and
  // Track all read them.
  static const _moods = [
    ['😄', 'Great'],
    ['🙂', 'Good'],
    ['😐', 'Okay'],
    ['😕', 'Low'],
    ['😣', 'Not well'],
  ];

  static const _symptomOptions = [
    'Cramps',
    'Headache',
    'Fatigue',
    'Bloating',
    'Stress',
    'Back pain',
    'Nausea',
    'Cravings',
    'Acne',
    'Breast tenderness',
    'Poor sleep',
    'Low mood',
  ];

  @override
  void initState() {
    super.initState();
    _loadMood();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Pre-selects the last saved mood. Symptoms are NOT pre-loaded any more:
  /// the old code ticked every symptom ever logged and then saved them all
  /// again, creating duplicates.
  Future<void> _loadMood() async {
    try {
      final checkins = await TrackingService.getCheckins();
      final prefs = await SharedPreferences.getInstance();
      final savedMood = checkins.isNotEmpty
          ? checkins.first.mood
          : prefs.getString('checkin_mood');
      if (!mounted) return;
      setState(() => mood = savedMood);
    } catch (_) {
      // Not being able to pre-fill is fine. She can still check in.
    }
  }

  Future<void> _save() async {
    if (mood == null || _saving) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final note = _note.text.trim();

    try {
      // TrackingService never throws: it returns null when a call fails,
      // so the results must be checked or a failed save looks like success.
      final saved = await TrackingService.createCheckin(
        now,
        mood!,
        energy: energy,
        notes: note.isEmpty ? null : note,
      );
      final results = await Future.wait(
        symptoms.map((s) => TrackingService.createSymptom(now, s)),
      );
      if (saved == null || results.any((r) => r == null)) {
        throw Exception('save failed');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('checkin_mood', mood!);
      await prefs.setStringList('checkin_symptoms', symptoms.toList());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in saved')),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't save. Please try again.")),
      );
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );

  Widget _moodRow() {
    return Row(
      children: [
        for (var i = 0; i < _moods.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _moodTile(_moods[i][0], _moods[i][1])),
        ],
      ],
    );
  }

  Widget _moodTile(String emoji, String label) {
    final selected = mood == label;
    return GestureDetector(
      onTap: () => setState(() => mood = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? kBlush : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? kWine : const Color(0xFFF1D6DA),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? kWine : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1 to 5. Tap the selected number again to clear it.
  Widget _energyRow() {
    return Column(
      children: [
        Row(
          children: List.generate(5, (i) {
            final v = i + 1;
            final on = energy == v;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                child: GestureDetector(
                  onTap: () => setState(() => energy = on ? null : v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? kWine : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: on ? kWine : const Color(0xFFF1D6DA),
                      ),
                    ),
                    child: Text(
                      '$v',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: on ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Low', style: TextStyle(fontSize: 11, color: Colors.black54)),
            Text('High', style: TextStyle(fontSize: 11, color: Colors.black54)),
          ],
        ),
      ],
    );
  }

  Widget _symptomChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _symptomOptions.map((s) {
        final on = symptoms.contains(s);
        return FilterChip(
          label: Text(s),
          selected: on,
          showCheckmark: false,
          backgroundColor: Colors.white,
          selectedColor: kWine,
          side: BorderSide(color: on ? kWine : const Color(0xFFF1D6DA)),
          labelStyle: TextStyle(
            fontSize: 13,
            color: on ? Colors.white : Colors.black87,
          ),
          onSelected: (v) => setState(() {
            if (v) {
              symptoms.add(s);
            } else {
              symptoms.remove(s);
            }
          }),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        title: const Text(
          'Check-in',
          style: TextStyle(color: kWine, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Mood'),
                    _moodRow(),
                    const SizedBox(height: 24),
                    _label('Energy'),
                    _energyRow(),
                    const SizedBox(height: 24),
                    _label('Symptoms'),
                    _symptomChips(),
                    const SizedBox(height: 24),
                    _label('Note'),
                    TextField(
                      controller: _note,
                      maxLength: 140,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Anything else? (optional)',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: Color(0xFFF1D6DA)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: Color(0xFFF1D6DA)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: kWine),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The save button stays put while the form scrolls.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kWine,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: (mood == null || _saving) ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}