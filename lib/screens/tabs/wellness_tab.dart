import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:herlife/core/stages.dart';
import 'package:herlife/core/wellness_data.dart';
import 'package:herlife/screens/tabs/ui.dart';
import 'package:herlife/services/profile_service.dart';
import 'package:herlife/widgets/herlife_header.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class WellnessTab extends StatefulWidget {
  const WellnessTab({super.key});

  @override
  State<WellnessTab> createState() => _WellnessTabState();
}

class _WellnessTabState extends State<WellnessTab> {
  bool _ready = false;
  String? _stage;
  bool _hasPcos = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stage = LifeStages.normalize(
      ProfileService.cachedProfile?.lifecycleStage ??
          prefs.getString('lifecycle_stage'),
    );
    final pcos = prefs.getString('pcos_status') == 'yes';
    if (!mounted) return;
    setState(() {
      _stage = stage;
      _hasPcos = pcos;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: kBg,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: HerLifeHeader(),
              ),
              const TabBar(
                labelColor: kWine,
                indicatorColor: kWine,
                unselectedLabelColor: Colors.black54,
                tabs: [
                  Tab(text: 'Move'),
                  Tab(text: 'Eat'),
                  Tab(text: 'Calm'),
                ],
              ),
              Expanded(
                child: !_ready
                    ? const Center(child: CircularProgressIndicator(color: kWine))
                    : TabBarView(
                        children: [
                          _MovePage(stage: _stage, hasPcos: _hasPcos),
                          _EatPage(stage: _stage, hasPcos: _hasPcos),
                          _CalmPage(stage: _stage),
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

/// A small, quiet note. Used only where a safety line really matters.
class _Note extends StatelessWidget {
  final String text;
  const _Note(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBlush.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: kWine),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

// ======================= MOVE =======================

class _MovePage extends StatefulWidget {
  final String? stage;
  final bool hasPcos;
  const _MovePage({required this.stage, required this.hasPcos});

  @override
  State<_MovePage> createState() => _MovePageState();
}

class _MovePageState extends State<_MovePage> {
  String _tag = 'All';

  Future<void> _open(MoveRoutine r) async {
    final url = Uri.parse(
      'https://www.youtube.com/results?search_query='
      '${Uri.encodeQueryComponent(r.query)}',
    );
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = WellnessData.routinesFor(widget.stage, widget.hasPcos);
    final present = all.map((r) => r.tag).toSet();
    final tags = [
      'All',
      for (final t in WellnessData.moveTagOrder)
        if (present.contains(t)) t,
    ];
    final tag = tags.contains(_tag) ? _tag : 'All';
    final shown = all.where((r) => tag == 'All' || r.tag == tag).toList();
    final note = WellnessData.moveNote(widget.stage);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (note != null) ...[
          _Note(note),
          const SizedBox(height: 14),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final t in tags)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Pill(t, selected: tag == t, onTap: () => setState(() => _tag = t)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty)
          const AppCard(child: Text('No routines here yet. Check back soon.'))
        else
          for (final r in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => _open(r),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: kBlush,
                      child: Icon(Icons.play_arrow_rounded, color: kWine),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(r.blurb,
                              style: const TextStyle(fontSize: 13, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

// ======================= EAT =======================

class _EatPage extends StatefulWidget {
  final String? stage;
  final bool hasPcos;
  const _EatPage({required this.stage, required this.hasPcos});

  @override
  State<_EatPage> createState() => _EatPageState();
}

class _EatPageState extends State<_EatPage> {
  bool _loaded = false;
  bool _editing = false;
  String? _diet;
  Set<String> _avoid = {};
  int _shift = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _diet = p.getString('eat_diet');
      _avoid = (p.getStringList('eat_allergens') ?? []).toSet();
      _editing = _diet == null;
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('eat_diet', _diet!);
    await p.setStringList('eat_allergens', _avoid.toList());
    if (!mounted) return;
    setState(() {
      _editing = false;
      _shift = 0;
    });
  }

  void _openRecipe(Recipe r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kWine)),
            const SizedBox(height: 6),
            Text(r.why, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            const Text('Ingredients', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(r.ingredients, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 12),
            const Text('How to make it', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(r.how, style: const TextStyle(height: 1.4)),
            if (r.allergens.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Contains: ${r.allergens.join(', ')}. Always check labels.',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _questionnaire() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tell us how you eat',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('We will only show dishes that suit you. You can change this any time.',
              style: TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 14),
          const Text('1. Your food preference', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in WellnessData.diets)
                Pill(d, selected: _diet == d, onTap: () => setState(() => _diet = d)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('2. Anything you are allergic to or avoid?',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in WellnessData.allergens)
                Pill(
                  a,
                  selected: _avoid.contains(a),
                  onTap: () => setState(() {
                    _avoid.contains(a) ? _avoid.remove(a) : _avoid.add(a);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kWine),
              onPressed: _diet == null ? null : _save,
              child: const Text('Show my dishes'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Center(child: CircularProgressIndicator(color: kWine));

    final list = WellnessData.filter(
      _diet,
      _avoid,
      stage: widget.stage,
      hasPcos: widget.hasPcos,
    );
    final today = DateTime.now();
    final dayOfYear = today.difference(DateTime(today.year, 1, 1)).inDays;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_editing)
          _questionnaire()
        else ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  '$_diet${_avoid.isEmpty ? '' : '  •  avoiding ${_avoid.length}'}',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _editing = true),
                child: const Text('Change'),
              ),
            ],
          ),
          if (list.isEmpty)
            const AppCard(
              child: Text('No dishes match these choices yet. Try removing an allergen filter.'),
            )
          else ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: kWine, size: 20),
                      SizedBox(width: 8),
                      Text('Try something new today',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Builder(builder: (_) {
                    final pick = list[(dayOfYear + _shift) % list.length];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pick.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(pick.why,
                            style: const TextStyle(fontSize: 13, color: Colors.black54)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton(
                                onPressed: () => _openRecipe(pick),
                                child: const Text('See recipe')),
                            TextButton(
                                onPressed: () => setState(() => _shift++),
                                child: const Text('Show another')),
                          ],
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text('Dishes for you',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final r in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => _openRecipe(r),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: kBlush,
                        child: Icon(Icons.restaurant_outlined, color: kWine, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.name,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(r.why,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.black54)),
                          ],
                        ),
                      ),
                      Text(r.time, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

// ======================= CALM =======================

class _Pattern {
  final String name;
  final String note;
  final List<_Phase> phases;
  final Set<String> stages; // empty = every stage
  final Set<String> hiddenFor; // stages where it should not show
  const _Pattern(
    this.name,
    this.note,
    this.phases, {
    this.stages = const {},
    this.hiddenFor = const {},
  });
}

class _Phase {
  final String label;
  final int seconds;
  final bool? grow; // true = circle grows, false = shrinks, null = hold
  const _Phase(this.label, this.seconds, this.grow);
}

class _CalmPage extends StatefulWidget {
  final String? stage;
  const _CalmPage({required this.stage});

  @override
  State<_CalmPage> createState() => _CalmPageState();
}

class _CalmPageState extends State<_CalmPage> with SingleTickerProviderStateMixin {
  // Breath holds are left out during pregnancy.
  static const _patterns = <_Pattern>[
    _Pattern('Calm breathing', 'In for 4, out for 6. Good any time.', [
      _Phase('Breathe in', 4, true),
      _Phase('Breathe out', 6, false),
    ]),
    _Pattern('Belly breathing', 'No holds. Let your belly rise as you breathe in.', [
      _Phase('Breathe in', 4, true),
      _Phase('Breathe out', 8, false),
    ], stages: {LifeStages.pregnancy}),
    _Pattern('Cooling breath', 'A slow, steady breath that many find helps during a hot flash.', [
      _Phase('Breathe in slowly', 4, true),
      _Phase('Breathe out', 6, false),
    ], stages: {LifeStages.perimenopause, LifeStages.menopause}),
    _Pattern('Box breathing', 'Equal 4 counts. Good for steady focus.', [
      _Phase('Breathe in', 4, true),
      _Phase('Hold', 4, null),
      _Phase('Breathe out', 4, false),
      _Phase('Hold', 4, null),
    ], hiddenFor: {LifeStages.pregnancy}),
    _Pattern('4-7-8 for sleep', 'A slow pattern to wind down at night.', [
      _Phase('Breathe in', 4, true),
      _Phase('Hold', 7, null),
      _Phase('Breathe out', 8, false),
    ], hiddenFor: {LifeStages.pregnancy}),
  ];

  late final AnimationController _c;
  late final List<_Pattern> _visible;
  int _selected = 0;
  bool _running = false;
  String _label = 'Ready?';

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, value: 0);
    final stage = widget.stage;
    _visible = _patterns.where((p) {
      final shownHere = p.stages.isEmpty || (stage != null && p.stages.contains(stage));
      final hidden = stage != null && p.hiddenFor.contains(stage);
      return shownHere && !hidden;
    }).toList();
  }

  @override
  void dispose() {
    _running = false;
    _c.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _running = true;
      _label = 'Get comfortable';
    });
    await Future.delayed(const Duration(seconds: 1));
    while (_running && mounted) {
      for (final p in _visible[_selected].phases) {
        if (!_running || !mounted) return;
        setState(() => _label = p.label);
        HapticFeedback.lightImpact();
        if (p.grow == null) {
          await Future.delayed(Duration(seconds: p.seconds));
        } else {
          await _c.animateTo(
            p.grow! ? 1 : 0,
            duration: Duration(seconds: p.seconds),
            curve: Curves.easeInOut,
          );
        }
      }
    }
  }

  void _stop() {
    _c.stop();
    _c.animateTo(0, duration: const Duration(milliseconds: 600));
    setState(() {
      _running = false;
      _label = 'Ready?';
    });
  }

  Future<void> _callSupport() async {
    final ok = await launchUrl(Uri.parse('tel:14416'));
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone app.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pattern = _visible[_selected];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _visible.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Pill(
                      _visible[i].name,
                      selected: _selected == i,
                      onTap: _running ? null : () => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(pattern.note,
                style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                final maxSize = math.min(box.maxHeight, 240.0);
                final minSize = maxSize * 0.55;
                return Center(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) {
                      final size = minSize + (maxSize - minSize) * _c.value;
                      return Container(
                        width: size,
                        height: size,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kBlush,
                          border: Border.all(color: kWine, width: 3),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            _label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              color: kWine,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: kWine,
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: _running ? _stop : _start,
            icon: Icon(_running ? Icons.stop : Icons.play_arrow),
            label: Text(_running ? 'Stop' : 'Start'),
          ),
          if (widget.stage == LifeStages.postpartum) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _callSupport,
              icon: const Icon(Icons.phone_outlined, size: 18),
              label: const Text('Feeling low for 2 weeks or more? Call Tele MANAS 14416',
                  style: TextStyle(fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }
}