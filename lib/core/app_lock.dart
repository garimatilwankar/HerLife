import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:herlife/main.dart' show AppGate;
import 'package:herlife/services/auth_service.dart';

const _wine = Color(0xFF7B2946);
const _blush = Color(0xFFF3DDE5);
const _background = Color(0xFFFAF7F8);

/// Lets the lock screen send the user back to login after "Forgot PIN".
/// main.dart passes this to MaterialApp as `navigatorKey`.
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Stores a scrambled (hashed) 4-digit PIN in secure storage.
class AppLock {
  static const _storage = FlutterSecureStorage();
  static const _key = 'app_lock_pin_hash';
  static const pinLength = 4;

  static String _hash(String pin) =>
      sha256.convert(utf8.encode('herlife-lock:$pin')).toString();

  static Future<bool> isEnabled() async =>
      (await _storage.read(key: _key)) != null;

  static Future<void> setPin(String pin) =>
      _storage.write(key: _key, value: _hash(pin));

  static Future<bool> verify(String pin) async =>
      (await _storage.read(key: _key)) == _hash(pin);

  static Future<void> disable() => _storage.delete(key: _key);
}

/// Wraps the whole app. Shows the lock screen on launch and every time
/// the app comes back from the background, if a PIN is set.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _checking = true;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _check();
  }

  Future<void> _check() async {
    final enabled = await AppLock.isEnabled();
    if (!mounted) return;
    if (enabled) FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _locked = enabled;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(child: widget.child),
      if (_checking)
        const Positioned.fill(child: ColoredBox(color: _background))
      else if (_locked)
        Positioned.fill(
          child: _LockScreen(onUnlocked: () => setState(() => _locked = false)),
        ),
    ]);
  }
}

class _LockScreen extends StatefulWidget {
  const _LockScreen({required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  bool _askForgot = false;

  Future<String?> _verify(String pin) async {
    if (await AppLock.verify(pin)) {
      widget.onUnlocked();
      return null;
    }
    return 'Wrong PIN. Try again.';
  }

  Future<void> _resetAndLogOut() async {
    await AppLock.disable();
    await AuthService.logOut();
    widget.onUnlocked();
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AppGate()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              PinPad(
                title: 'Enter your PIN',
                subtitle: 'HerLife is locked',
                onComplete: _verify,
              ),
              const SizedBox(height: 12),
              if (!_askForgot)
                TextButton(
                  onPressed: () => setState(() => _askForgot = true),
                  child: const Text('Forgot PIN?',
                      style: TextStyle(color: _wine)),
                )
              else ...[
                const Text(
                  'Log out to remove the PIN. Your tracked data stays on your account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  TextButton(
                    onPressed: () => setState(() => _askForgot = false),
                    child: const Text('Cancel',
                        style: TextStyle(color: Colors.black54)),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _wine),
                    onPressed: _resetAndLogOut,
                    child: const Text('Log out'),
                  ),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// A 4-dot PIN entry with its own number keys, so no keyboard pops up.
/// [onComplete] returns an error to show, or null when the PIN is accepted.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onComplete,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Future<String?> Function(String pin) onComplete;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  String? _error;
  bool _busy = false;

  Future<void> _tap(String digit) async {
    if (_busy || _pin.length >= AppLock.pinLength) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length < AppLock.pinLength) return;

    _busy = true;
    final error = await widget.onComplete(_pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pin = '';
      _error = error;
    });
  }

  void _backspace() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Widget _key(String label) {
    if (label.isEmpty) return const SizedBox(width: 72, height: 72);
    final isBack = label == '<';
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: isBack ? Colors.transparent : Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isBack ? _backspace : () => _tap(label),
          child: Center(
            child: isBack
                ? const Icon(Icons.backspace_outlined, color: _wine)
                : Text(label,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '<'],
    ];

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(color: _blush, shape: BoxShape.circle),
        child: const Icon(Icons.lock_outline, color: _wine, size: 30),
      ),
      const SizedBox(height: 16),
      Text(widget.title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      if (widget.subtitle != null) ...[
        const SizedBox(height: 6),
        Text(widget.subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54)),
      ],
      const SizedBox(height: 24),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < AppLock.pinLength; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _pin.length ? _wine : Colors.transparent,
              border: Border.all(color: _wine, width: 1.5),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 20,
        child: Text(_error ?? '',
            style: const TextStyle(color: _wine, fontSize: 13)),
      ),
      const SizedBox(height: 12),
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final label in row)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _key(label),
              ),
          ]),
        ),
    ]);
  }
}

/// Opened from Settings to turn the lock on (choose PIN twice) or off
/// (enter the current PIN). Pops with true when something changed.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key, required this.turnOff});

  final bool turnOff;

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String? _first;

  Future<String?> _onPin(String pin) async {
    if (widget.turnOff) {
      if (!await AppLock.verify(pin)) return 'Wrong PIN. Try again.';
      await AppLock.disable();
      if (mounted) Navigator.pop(context, true);
      return null;
    }

    if (_first == null) {
      setState(() => _first = pin);
      return null;
    }
    if (pin != _first) {
      setState(() => _first = null);
      return 'PINs did not match. Start again.';
    }

    await AppLock.setPin(pin);
    if (mounted) Navigator.pop(context, true);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.turnOff
        ? 'Enter your current PIN'
        : (_first == null ? 'Choose a 4-digit PIN' : 'Enter the same PIN again');

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(widget.turnOff ? 'Turn off app lock' : 'Set app lock'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: PinPad(
            title: title,
            subtitle: widget.turnOff
                ? null
                : 'You will enter it each time you open HerLife',
            onComplete: _onPin,
          ),
        ),
      ),
    );
  }
}