import 'package:flutter/material.dart';
import 'package:herlife/core/health_facts.dart';
import 'package:herlife/core/tab_nav.dart';
import 'package:herlife/main.dart' show CheckInScreen;
import 'package:herlife/screens/tabs/ask_tab.dart';
import 'package:herlife/screens/tabs/ui.dart';
import 'package:herlife/widgets/herlife_header.dart';
import 'package:herlife/widgets/pcos_card.dart';

/// Where she is in her cycle, with one short tip for each area.
/// Phases are estimates from logged dates, never a diagnosis.
class _Phase {
  final String label;
  final IconData icon;
  final String move;
  final String eat;
  final String calm;
  const _Phase(this.label, this.icon, this.move, this.eat, this.calm);
}

const _pPeriod = _Phase(
  'Period days',
  Icons.water_drop_outlined,
  'Gentle stretching or a slow walk can ease cramps.',
  'Add iron-rich foods like lentils and leafy greens.',
  'Warmth on your belly and an early night can help.',
);
const _pFollicular = _Phase(
  'Energy rising (estimated)',
  Icons.trending_up,
  'Energy often rises now. Good for strength work.',
  'Protein and colourful veg keep energy steady.',
  'A short walk outside can reset your mind.',
);
const _pMid = _Phase(
  'Mid-cycle (estimated)',
  Icons.wb_sunny_outlined,
  'Brisk walking or cycling often feels good now.',
  'Drink water and add fibre-rich foods.',
  'Try a 3-minute breathing break.',
);
const _pLuteal = _Phase(
  'Winding down (estimated)',
  Icons.nights_stay_outlined,
  'Restorative yoga or a gentle walk can help.',
  'Banana, pumpkin seeds and whole grains may ease PMS.',
  'Wind down early and go easy on evening caffeine.',
);
const _pLate = _Phase(
  'Past your usual length',
  Icons.schedule,
  'Keep moving in whatever way feels good.',
  'Regular meals and plenty of water help.',
  'Stress, sleep and travel can shift a cycle.',
);
const _pNone = _Phase(
  'Getting started',
  Icons.auto_awesome_outlined,
  'Short walks and stretching are a gentle start.',
  'A balanced plate with iron and calcium is a good base.',
  'Try a short breathing exercise in Wellness.',
);

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  HerData? d;
  bool _failed = false;
  bool _factOpen = false;

  static const _short = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _load();
    TabNav.index.addListener(_onTab);
  }

  @override
  void dispose() {
    TabNav.index.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() {
    if (TabNav.index.value == 0) _load();
  }

  Future<void> _load() async {
    try {
      final data = await HerData.load();
      if (!mounted) return;
      setState(() {
        d = data;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      if (d == null) {
        setState(() => _failed = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't refresh. Showing saved data.")),
        );
      }
    }
  }

  Future<void> _logPeriod() async {
    final data = d;
    if (data == null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: data.today,
      firstDate: DateTime(2000),
      lastDate: data.today,
    );
    if (picked == null) return;
    await HerData.addPeriod(picked);
    _load();
  }

  Future<void> _checkIn() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckInScreen()),
    );
    _load();
  }

  void _openAsk() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AskTab()),
    );
  }

  // ---------- helpers ----------
  String _day(DateTime x) => '${x.day} ${_short[x.month - 1]}';
  String _key(DateTime x) => DateTime(x.year, x.month, x.day).toIso8601String();

  /// End of a period. If she hasn't set one, assume 5 days (same as before).
  DateTime _end(HerData d, DateTime s) =>
      d.ends[s.toIso8601String()] ?? DateTime(s.year, s.month, s.day + 4);

  int? _periodDay(HerData d) {
    final last = d.last;
    if (last == null) return null;
    final end = _end(d, last);
    if (!d.today.isBefore(last) && !d.today.isAfter(end)) {
      return d.today.difference(last).inDays + 1;
    }
    return null;
  }

  _Phase _phase(HerData d, int? periodDay, int cycle) {
    if (periodDay != null) return _pPeriod;
    if (d.cycleDay <= 0) return _pNone;
    if (d.cycleDay > cycle) return _pLate;
    final f = d.cycleDay / cycle;
    if (f < 0.45) return _pFollicular;
    if (f < 0.6) return _pMid;
    return _pLuteal;
  }

  // ---------- sections ----------
  Widget _hero(HerData d, int cycle, int? periodDay, _Phase phase) {
    final today = d.today;
    final has = d.cycleDay > 0;

    String headline;
    String sub;
    if (periodDay != null) {
      headline = 'Period day $periodDay';
      sub = 'Be gentle with yourself today';
    } else if (d.next != null) {
      final toNext = d.next!.difference(today).inDays;
      if (toNext > 0) {
        headline = 'Next period around ${_day(d.next!)}';
        sub = 'In about $toNext days';
      } else if (toNext == 0) {
        headline = 'Next period around today';
        sub = 'Could arrive any day now';
      } else {
        headline = 'Period may be a little late';
        sub = 'Predicted ${-toNext} days ago. That can happen.';
      }
    } else {
      headline = 'Log your first period';
      sub = 'Tap Log period to get started';
    }

    final progress = has ? (d.cycleDay / cycle).clamp(0.0, 1.0).toDouble() : 0.0;

    return _Card(
      gradient: const LinearGradient(
        colors: [Colors.white, Color(0xFFFFE9EC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: kBlush,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(phase.icon, size: 14, color: kWine),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              phase.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: kWine,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      headline,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: kWine,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      sub,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.white,
                          color: kWine,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          has ? 'Day ${d.cycleDay}' : '--',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kWine,
                          ),
                        ),
                        if (has)
                          Text(
                            d.cycleDay > cycle ? 'usual $cycle' : 'of $cycle',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.black54),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Daily fact is collapsed by default to keep the card short.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _factOpen = !_factOpen),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, color: kWine, size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Did you know?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: kWine,
                    ),
                  ),
                  Icon(
                    _factOpen ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: kWine,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _factOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                HealthFacts.forToday(d.stage, today),
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quick(IconData icon, String label, VoidCallback onTap,
      {bool done = false}) {
    return Expanded(
      child: _Card(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Column(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: done ? kWine : kBlush,
              child: Icon(icon, color: done ? Colors.white : kWine, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  /// The only check-in entry point on Home. Shows a tick once done.
  Widget _quickRow(HerData d) {
    // ASSUMPTION: d.mood is today's mood. If it is the latest mood ever,
    // add a `checkedInToday` getter to HerData and use that instead.
    final checkedIn = d.mood != null;
    return Row(
      children: [
        _quick(Icons.water_drop_outlined, 'Log period', _logPeriod),
        const SizedBox(width: 10),
        _quick(
          checkedIn ? Icons.check : Icons.edit_calendar_outlined,
          'Check-in',
          _checkIn,
          done: checkedIn,
        ),
        const SizedBox(width: 10),
        _quick(Icons.spa_outlined, 'Calm', () => TabNav.index.value = 2),
      ],
    );
  }

  /// One card: this week (Monday to Sunday) plus a one-line pattern.
  Widget _week(HerData d) {
    final today = d.today;
    final monday =
        DateTime(today.year, today.month, today.day - (today.weekday - 1));

    final periodDays = <String>{};
    for (final s in d.periods) {
      var c = DateTime(s.year, s.month, s.day);
      final e = _end(d, s);
      while (!c.isAfter(e)) {
        periodDays.add(_key(c));
        c = DateTime(c.year, c.month, c.day + 1);
      }
    }
    final next = d.next == null
        ? null
        : DateTime(d.next!.year, d.next!.month, d.next!.day);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your week',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final x = DateTime(monday.year, monday.month, monday.day + i);
              final isPeriod = periodDays.contains(_key(x));
              final isPred = !isPeriod &&
                  next != null &&
                  x.difference(next).inDays.abs() <= 2;
              final isToday = x == today;
              return Column(
                children: [
                  Text(_letters[i],
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 6),
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isPeriod
                          ? kWine
                          : (isPred ? kBlush : const Color(0xFFF7F2F2)),
                      border: isToday
                          ? Border.all(color: kWine, width: 2)
                          : null,
                    ),
                    child: Text(
                      '${x.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color: isPeriod ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.circle, size: 10, color: kWine),
              SizedBox(width: 6),
              Text('Period', style: TextStyle(fontSize: 12)),
              SizedBox(width: 16),
              Icon(Icons.circle, size: 10, color: kBlush),
              SizedBox(width: 6),
              Text('Predicted', style: TextStyle(fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _pattern(d),
        ],
      ),
    );
  }

  Widget _pattern(HerData d) {
    final lengths = d.lengths;
    if (lengths.length < 3) {
      final left = 3 - lengths.length;
      return _PatternBlock(
        text: 'Log $left more ${left == 1 ? 'cycle' : 'cycles'} to unlock '
            'your pattern.',
        progress: lengths.length / 3,
        why: 'We need at least 3 cycles before calling anything a pattern. '
            'With fewer, the numbers can mislead.',
      );
    }
    final lo = lengths.reduce((a, b) => a < b ? a : b);
    final hi = lengths.reduce((a, b) => a > b ? a : b);
    final text = (hi - lo) <= 7
        ? 'Cycles of $lo to $hi days. Fairly consistent.'
        : 'Cycles of $lo to $hi days. They vary quite a bit.';
    return _PatternBlock(
      text: text,
      why: 'Based only on the period dates you logged. Awareness only, not a '
          'diagnosis. If something worries you, talk to a doctor.',
    );
  }

  Widget _feelingOff() {
    return _Card(
      onTap: _openAsk,
      color: kBlush,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: const Row(
        children: [
          Icon(Icons.favorite_border, color: kWine),
          SizedBox(width: 12),
          Expanded(
            child: Text('Feeling off?',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
          Icon(Icons.chevron_right, color: kWine),
        ],
      ),
    );
  }

  List<Widget> _content(HerData d) {
    final cycle = d.avg > 0 ? d.avg.round() : 28;
    final periodDay = _periodDay(d);
    final phase = _phase(d, periodDay, cycle);
    const gap = SizedBox(height: 14);

    return [
      _hero(d, cycle, periodDay, phase),
      gap,
      _quickRow(d),
      gap,
      _week(d),
      gap,
      _TipCard(phase: phase),
      gap,
      const PcosCard(),
      _feelingOff(),
    ];
  }

  List<Widget> _loading() => const [
        _Pulse(height: 170),
        SizedBox(height: 14),
        _Pulse(height: 80),
        SizedBox(height: 14),
        _Pulse(height: 170),
        SizedBox(height: 14),
        _Pulse(height: 110),
      ];

  List<Widget> _error() => [
        _Card(
          color: const Color(0xFFFFF4E5),
          child: Row(
            children: [
              const Icon(Icons.cloud_off, color: kWine),
              const SizedBox(width: 12),
              const Expanded(
                child: Text("Couldn't load your data. Check the server and try again."),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _failed = false);
                  _load();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final data = d;
    final List<Widget> body = data != null
        ? _content(data)
        : (_failed ? _error() : _loading());

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // The nav bar already sits below the list, so only a small
            // bottom gap is needed (was 110, which left empty space).
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const HerLifeHeader(),
              const SizedBox(height: 16),
              ...body,
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Small widgets used only on Home
// =====================================================================

class _Card extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsets padding;

  const _Card({
    required this.child,
    this.onTap,
    this.color,
    this.gradient,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Colors.white) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kWine.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: padding,
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}

/// Today's tip with a Move / Eat / Calm switcher.
class _TipCard extends StatefulWidget {
  final _Phase phase;
  const _TipCard({required this.phase});

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.phase;
    final tips = [p.move, p.eat, p.calm];
    const names = ['Move', 'Eat', 'Calm'];
    const icons = [
      Icons.self_improvement,
      Icons.restaurant_outlined,
      Icons.spa_outlined
    ];

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_outlined, color: kWine),
              SizedBox(width: 8),
              Text("Today's tip",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(3, (i) {
              final on = i == _i;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _i = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: on ? kWine : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: on ? kWine : const Color(0xFFF1D6DA)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icons[i],
                            size: 15, color: on ? Colors.white : kWine),
                        const SizedBox(width: 5),
                        Text(
                          names[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: on ? Colors.white : kWine,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              tips[_i],
              key: ValueKey(_i),
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-line pattern with an optional progress bar and a
/// "Why am I seeing this?" panel. Lives inside the week card.
class _PatternBlock extends StatefulWidget {
  final String text;
  final String why;
  final double? progress;
  const _PatternBlock({
    required this.text,
    required this.why,
    this.progress,
  });

  @override
  State<_PatternBlock> createState() => _PatternBlockState();
}

class _PatternBlockState extends State<_PatternBlock> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.insights_outlined, color: kWine, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.text,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
            ),
          ],
        ),
        if (widget.progress != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: widget.progress,
              minHeight: 8,
              backgroundColor: kBlush,
              color: kWine,
            ),
          ),
        ],
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  'Why am I seeing this?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kWine.withValues(alpha: 0.9),
                  ),
                ),
                Icon(_open ? Icons.expand_less : Icons.expand_more,
                    size: 18, color: kWine),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState:
              _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(widget.why,
                style: const TextStyle(fontSize: 12.5, color: Colors.black54)),
          ),
        ),
      ],
    );
  }
}

/// Pulsing grey placeholder while Home loads (no extra package).
class _Pulse extends StatefulWidget {
  final double height;
  const _Pulse({required this.height});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(
              const Color(0xFFF0E8E8), const Color(0xFFFBF5F5), _c.value),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}