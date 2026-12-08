import 'package:flutter/material.dart';
import 'package:herlife/core/app_lock.dart';
import 'package:herlife/main.dart' show AppGate;
import 'package:herlife/screens/clinical_summary_screen.dart';
import 'package:herlife/screens/edit_profile_screen.dart';
import 'package:herlife/screens/lifecycle_screen.dart';
import 'package:herlife/screens/settings_pages.dart';
import 'package:herlife/services/auth_service.dart';
import 'package:herlife/services/profile_service.dart';
import 'package:herlife/widgets/herlife_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? name;
  String? email;
  String? lifecycleStage;
  bool appLock = false;

  static const wine = Color(0xFF7B2946);
  static const blush = Color(0xFFF3DDE5);
  static const background = Color(0xFFFAF7F8);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final savedName = await AuthService.currentName();
    final savedEmail = await AuthService.currentEmail();
    final profile = await ProfileService.getProfile();
    final prefs = await SharedPreferences.getInstance();
    final lockOn = await AppLock.isEnabled();

    if (!mounted) return;

    setState(() {
      name = savedName;
      email = savedEmail;
      lifecycleStage =
          profile?.lifecycleStage ?? prefs.getString('lifecycle_stage');
      appLock = lockOn;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _loadProfile();
  }

  Future<void> _toggleLock(bool turnOn) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PinSetupScreen(turnOff: !turnOn)),
    );
    if (changed != true) return;

    final lockOn = await AppLock.isEnabled();
    if (!mounted) return;
    setState(() => appLock = lockOn);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(lockOn ? 'App lock is on' : 'App lock is off')),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'HerLife',
      applicationVersion: 'Version 1.0.0',
      applicationIcon: const CircleAvatar(
        radius: 24,
        backgroundColor: blush,
        child: Icon(Icons.favorite_outline, color: wine),
      ),
      applicationLegalese:
          'HerLife gives general health information and helps you notice '
          'patterns in your own data. It is not a medical device and does '
          'not diagnose. Talk to a doctor about any health concern.',
    );
  }

  Future<void> _logout() async {
    await AppLock.disable();
    await AuthService.logOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = name ?? 'HerLife user';
    final displayEmail = email ?? 'No email available';
    final stage = lifecycleStage ?? 'Not selected';

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            const HerLifeHeader(showAsk: false),
            const SizedBox(height: 20),
            _profileCard(displayName, displayEmail),
            const SizedBox(height: 24),

            _sectionTitle('ACCOUNT'),
            _settingCard(
              children: [
                _settingTile(
                  icon: Icons.person_outline,
                  title: 'Edit profile',
                  subtitle: 'Name and personal details',
                  onTap: () => _open(const EditProfileScreen()),
                ),
                _divider(),
                _settingTile(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Life stage',
                  subtitle: stage,
                  onTap: () => _open(const LifecycleScreen()),
                ),
              ],
            ),

            const SizedBox(height: 24),
            _sectionTitle('PRIVACY & SECURITY'),
            _settingCard(
              children: [
                _switchTile(
                  icon: Icons.lock_outline,
                  title: 'App lock',
                  subtitle: appLock
                      ? 'PIN needed to open HerLife'
                      : 'Ask for a PIN when HerLife opens',
                  value: appLock,
                  onChanged: _toggleLock,
                ),
                _divider(),
                _settingTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy & data',
                  subtitle: 'See what is stored, delete your account',
                  onTap: () => _open(const PrivacyDataScreen()),
                ),
                _divider(),
                _settingTile(
                  icon: Icons.description_outlined,
                  title: 'Health summary for doctor',
                  subtitle: 'Your cycles and symptoms, ready to share',
                  onTap: () => _open(const ClinicalSummaryScreen()),
                ),
              ],
            ),

            const SizedBox(height: 24),
            _sectionTitle('SUPPORT'),
            _settingCard(
              children: [
                _settingTile(
                  icon: Icons.help_outline,
                  title: 'Help & FAQ',
                  subtitle: 'How to use HerLife',
                  onTap: () => _open(const HelpScreen()),
                ),
                _divider(),
                _settingTile(
                  icon: Icons.info_outline,
                  title: 'About HerLife',
                  subtitle: 'Version 1.0.0',
                  onTap: _showAbout,
                ),
                _divider(),
                _settingTile(
                  icon: Icons.policy_outlined,
                  title: 'Privacy policy',
                  subtitle: 'How HerLife handles your information',
                  onTap: () => _open(const PrivacyPolicyScreen()),
                ),
              ],
            ),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: wine,
                side: const BorderSide(color: wine),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileCard(String displayName, String displayEmail) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: blush),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: blush,
            child: Text(
              displayName.isEmpty
                  ? 'H'
                  : displayName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: wine,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayEmail,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _open(const EditProfileScreen()),
            icon: const Icon(Icons.edit_outlined, color: wine),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          color: wine,
        ),
      ),
    );
  }

  Widget _settingCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEFE5E9)),
      ),
      child: Column(children: children),
    );
  }

  Widget _leadingIcon(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: blush,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: wine, size: 21),
    );
  }

  Widget _tileText(String text, {required bool isTitle}) {
    return Text(
      text,
      style: isTitle
          ? const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)
          : const TextStyle(fontSize: 12, color: Colors.black54),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _leadingIcon(icon),
      title: _tileText(title, isTitle: true),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: _tileText(subtitle, isTitle: false),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.black38),
      onTap: onTap,
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _leadingIcon(icon),
      title: _tileText(title, isTitle: true),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: _tileText(subtitle, isTitle: false),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: wine,
      ),
      onTap: () => onChanged(!value),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 74, endIndent: 16);
  }
}