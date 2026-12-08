import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:herlife/screens/tabs/ui.dart' show HerData;
import 'package:herlife/services/auth_service.dart';
import 'package:herlife/services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const _wine = Color(0xFF7B2946);
const _blush = Color(0xFFF3DDE5);
const _background = Color(0xFFFAF7F8);

/// A plain-text summary of what she logged, to copy or email to a doctor.
/// Built on the phone from the same HerData the Track tab uses, so the
/// numbers always match Track.
class ClinicalSummaryScreen extends StatefulWidget {
  const ClinicalSummaryScreen({super.key});

  @override
  State<ClinicalSummaryScreen> createState() => _ClinicalSummaryScreenState();
}

class _ClinicalSummaryScreenState extends State<ClinicalSummaryScreen> {
  String? _summary;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _summary = null;
      _failed = false;
    });
    try {
      final data = await HerData.load();
      final prefs = await SharedPreferences.getInstance();
      final email = await AuthService.currentEmail();
      if (!mounted) return;
      setState(() =>
          _summary = _compose(data, prefs.getString('pcos_status'), email));
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  String _compose(HerData d, String? pcos, String? email) {
    final b = StringBuffer()
      ..writeln('HerLife health summary')
      ..writeln('Created on ${d.fmt(d.today)}');
    if (d.name != null && d.name!.isNotEmpty) b.writeln('Name: ${d.name}');
    if (email != null && email.isNotEmpty) b.writeln('Email: $email');
    b
      ..writeln('Life stage: ${d.stage ?? 'Not set'}')
      ..writeln('PCOS/PCOD: ${ProfileService.pcosLabel(pcos)}')
      ..writeln()
      ..writeln('CYCLES');

    if (d.periods.isEmpty) {
      b.writeln('No periods logged yet.');
    } else {
      b
        ..writeln('Last period started: ${d.fmt(d.last!)}, '
            'today is cycle day ${d.cycleDay}')
        ..writeln('Periods logged: ${d.periods.length}');

      final lengths = d.lengths;
      if (lengths.isEmpty) {
        b.writeln('Cycle length: needs at least 2 logged periods');
      } else {
        final shortest = lengths.reduce((a, c) => a < c ? a : c);
        final longest = lengths.reduce((a, c) => a > c ? a : c);
        final recent =
            lengths.length > 6 ? lengths.sublist(lengths.length - 6) : lengths;
        b
          ..writeln('Average cycle: ${d.avg.round()} days '
              '(shortest $shortest, longest $longest)')
          ..writeln('Recent cycle lengths: ${recent.join(', ')} days');
        if (d.next != null) {
          b.writeln('Next period expected around: ${d.fmt(d.next!)}');
        }
      }

      final periodDays = <int>[
        for (final start in d.periods.take(6))
          if (d.ends[start.toIso8601String()] != null)
            d.ends[start.toIso8601String()]!.difference(start).inDays + 1,
      ];
      if (periodDays.isNotEmpty) {
        b.writeln('Period length, latest first: ${periodDays.join(', ')} days');
      }
    }

    b
      ..writeln()
      ..writeln('SYMPTOMS, LAST 30 DAYS');
    if (d.topSymptoms.isEmpty) {
      b.writeln('None logged.');
    } else {
      for (final e in d.topSymptoms) {
        b.writeln('- ${e.key}: ${e.value} ${e.value == 1 ? 'day' : 'days'}');
      }
    }

    final c = d.todayCheckin;
    if (c != null) {
      b
        ..writeln()
        ..writeln('TODAY\'S CHECK-IN')
        ..writeln('Mood: ${c.mood}');
      if (c.energy != null) b.writeln('Energy: ${c.energy}/5');
      if (c.sleepQuality != null) b.writeln('Sleep quality: ${c.sleepQuality}/5');
      if (c.waterGlasses != null) b.writeln('Water: ${c.waterGlasses} glasses');
    }

    b
      ..writeln()
      ..writeln('Self-tracked in the HerLife app. This is not a diagnosis.');
    return b.toString().trimRight();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _summary!));
    if (mounted) _snack('Summary copied');
  }

  Future<void> _email() async {
    final subject = Uri.encodeComponent('My HerLife health summary');
    final body = Uri.encodeComponent(_summary!);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse('mailto:?subject=$subject&body=$body'));
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) _snack('No email app found. Use Copy instead.');
  }

  @override
  Widget build(BuildContext context) {
    final ready = _summary != null;

    Widget body;
    if (_failed) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Could not load your data.',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _load, child: const Text('Try again')),
        ]),
      );
    } else if (!ready) {
      body = const Center(child: CircularProgressIndicator(color: _wine));
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _blush,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(children: [
              Icon(Icons.info_outline, color: _wine, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Only what you logged is included. Check it before sharing.',
                  style: TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEFE5E9)),
            ),
            child: SelectableText(
              _summary!,
              style: const TextStyle(fontSize: 14, height: 1.55),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Health summary'),
      ),
      body: SafeArea(top: false, child: body),
      bottomNavigationBar: ready
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copy,
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _wine,
                        side: const BorderSide(color: _wine),
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _email,
                      icon: const Icon(Icons.mail_outline),
                      label: const Text('Email'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _wine,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ]),
              ),
            )
          : null,
    );
  }
}