import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:herlife/core/app_lock.dart';
import 'package:herlife/core/network/api_client.dart';
import 'package:herlife/main.dart' show AppGate;
import 'package:herlife/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _wine = Color(0xFF7B2946);
const _blush = Color(0xFFF3DDE5);
const _background = Color(0xFFFAF7F8);
const _border = Color(0xFFEFE5E9);

// ------------------------------------------------------------------
// Shared pieces
// ------------------------------------------------------------------

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(title),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: children,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }
}

Widget _heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );

Widget _body(String text) => Text(text,
    style: const TextStyle(fontSize: 14, height: 1.45, color: Colors.black87));

Widget _row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: _wine),
        const SizedBox(width: 10),
        Expanded(child: _body(text)),
      ]),
    );

// ------------------------------------------------------------------
// Help & FAQ
// ------------------------------------------------------------------

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = <(String, String)>[
    (
      'How do I log my period?',
      'Open Track and tap Log period, then pick the day it started. When it '
          'ends, tap Add end next to it in History.'
    ),
    (
      'How do I do a daily check-in?',
      'Tap Check-in on Home. Pick your mood, energy, sleep, water and any '
          'symptoms. You can open it again the same day to change it.'
    ),
    (
      'How is my next period predicted?',
      'HerLife uses the average gap between the periods you logged. Until '
          'you log two periods it assumes 28 days, so log a few for a better '
          'guess.'
    ),
    (
      'How do I change my life stage?',
      'Go to Settings and tap Life stage. Home, Track and Wellness change to '
          'match.'
    ),
    (
      'Where can I read about PCOS or my stage?',
      'The Learn tab has articles for each life stage and common conditions '
          'like PCOS and PCOD.'
    ),
    (
      'How do I ask a health question?',
      'Tap the chat icon at the top right of any tab. Answers are general '
          'information, not a diagnosis.'
    ),
    (
      'How do I share my data with a doctor?',
      'Go to Settings and tap Health summary for doctor. You can copy it or '
          'send it by email.'
    ),
    (
      'I forgot my app lock PIN',
      'On the lock screen tap Forgot PIN and log out. Log in again and your '
          'data will still be there.'
    ),
  ];

  Future<void> _callEmergency(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(Uri.parse('tel:112'));
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Dial 112 from your phone app.')));
      }
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Dial 112 from your phone app.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Page(title: 'Help & FAQ', children: [
      _Card(
        color: _blush,
        child: Row(children: [
          const Expanded(
            child: Text(
              'Severe pain, very heavy bleeding or feeling unsafe? Get help now.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _wine),
            onPressed: () => _callEmergency(context),
            icon: const Icon(Icons.call, size: 18),
            label: const Text('112'),
          ),
        ]),
      ),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < _faqs.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              iconColor: _wine,
              collapsedIconColor: Colors.black38,
              title: Text(_faqs[i].$1,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [_body(_faqs[i].$2)],
            ),
          ],
        ]),
      ),
    ]);
  }
}

// ------------------------------------------------------------------
// Privacy policy
// ------------------------------------------------------------------

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _Page(title: 'Privacy policy', children: [
      const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text('Last updated December 2026',
            style: TextStyle(fontSize: 12, color: Colors.black54)),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('What we collect'),
          _body('Your name, email and password (stored scrambled). Your life '
              'stage and the answers you gave when you signed up. Anything you '
              'log: periods, symptoms and daily check-ins.'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('Why we collect it'),
          _body('Only to run HerLife for you: to show your calendar, '
              'predictions, patterns and tips that fit your stage.'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('Where it is kept'),
          _body('On the HerLife server, linked to your account. A copy is '
              'kept on your phone so the app works offline. If you set an app '
              'lock, your PIN is stored scrambled on your phone only.'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('Questions you ask in chat'),
          _body('Your question and your life stage are sent to our AI '
              'provider to write an answer. We do not send your name or email '
              'with it.'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('What we never do'),
          _body('We do not sell your data, show ads, or share your health '
              'information with anyone unless you share it yourself.'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('Your choices'),
          _body('You can see what is stored, clear the copy on your phone, '
              'or delete your account and all your data at any time from '
              'Settings, Privacy & data.'),
        ]),
      ),
    ]);
  }
}

// ------------------------------------------------------------------
// Privacy & data
// ------------------------------------------------------------------

class PrivacyDataScreen extends StatefulWidget {
  const PrivacyDataScreen({super.key});

  @override
  State<PrivacyDataScreen> createState() => _PrivacyDataScreenState();
}

class _PrivacyDataScreenState extends State<PrivacyDataScreen> {
  bool _deleting = false;

  static const _cacheKeys = [
    'period_start',
    'period_history',
    'period_end_dates',
    'symptoms',
    'checkin_mood',
    'checkin_symptoms',
  ];

  Future<void> _clearCache() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear saved copies?'),
        content: const Text(
          'This removes the offline copy of your periods, symptoms and '
          'check-ins from this phone. Your account keeps everything and the '
          'app reloads it next time you are online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _wine),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final prefs = await SharedPreferences.getInstance();
    for (final key in _cacheKeys) {
      await prefs.remove(key);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved copies cleared from this phone.')),
    );
  }

  Future<bool?> _confirmDelete() {
    var text = '';
    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) {
          final typed = text.trim().toUpperCase() == 'DELETE';
          return AlertDialog(
            title: const Text('Delete your account?'),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text(
                'This permanently deletes your account and everything you '
                'logged. It cannot be undone. Type DELETE to confirm.',
              ),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(hintText: 'DELETE'),
                onChanged: (value) => setLocal(() => text = value),
              ),
            ]),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _wine),
                onPressed: typed ? () => Navigator.pop(context, true) : null,
                child: const Text('Delete account'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteAccount() async {
    if (await _confirmDelete() != true) return;
    setState(() => _deleting = true);

    try {
      await ApiClient().dio.delete('/api/auth/me');
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiClient.formatError(e))),
      );
      return;
    }

    await AppLock.disable();
    await AuthService.logOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _Page(title: 'Privacy & data', children: [
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('On your account'),
          _row(Icons.person_outline, 'Name, email and life stage'),
          _row(Icons.water_drop_outlined, 'Period start and end dates'),
          _row(Icons.monitor_heart_outlined, 'Symptoms you logged'),
          _row(Icons.mood_outlined,
              'Daily check-ins: mood, energy, sleep, water and notes'),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('On this phone'),
          _row(Icons.offline_bolt_outlined,
              'A saved copy of your logs, so the app works offline'),
          _row(Icons.lock_outline, 'Your app lock PIN, scrambled, if you set one'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _wine,
                side: const BorderSide(color: _wine),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _deleting ? null : _clearCache,
              child: const Text('Clear saved copies'),
            ),
          ),
        ]),
      ),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _heading('Delete account'),
          _body('Removes your account and everything you logged from the '
              'HerLife server and this phone.'),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _wine,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _deleting ? null : _deleteAccount,
              child: _deleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Delete my account'),
            ),
          ),
        ]),
      ),
    ]);
  }
}