import 'package:flutter/material.dart';
import 'package:herlife/core/stages.dart';
import 'package:herlife/models/api_models.dart';
import 'package:herlife/screens/tabs/ui.dart';
import 'package:herlife/services/education_service.dart';
import 'package:herlife/services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({super.key});

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  /// Chip order. Categories the backend sends that are not listed here
  /// still show, after these.
  static const _categoryOrder = [
    'Periods',
    'PCOS',
    'Conditions',
    'Pregnancy',
    'After birth',
    'Menopause',
    'Growing up',
  ];

  /// Which categories go in "For you" for each life stage.
  static const _stageCategories = <String, List<String>>{
    LifeStages.adolescence: ['Growing up', 'Periods'],
    LifeStages.menstruation: ['Periods', 'Conditions'],
    LifeStages.pregnancy: ['Pregnancy'],
    LifeStages.postpartum: ['After birth'],
    LifeStages.perimenopause: ['Menopause'],
    LifeStages.menopause: ['Menopause'],
  };

  String _tag = 'All';
  String _query = '';
  bool _isLoading = true;
  List<EducationResponse> _articles = [];
  List<String> _forYouCategories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final stage = LifeStages.normalize(
      ProfileService.cachedProfile?.lifecycleStage ??
          prefs.getString('lifecycle_stage'),
    );
    final hasPcos = prefs.getString('pcos_status') == 'yes';

    // Fetch every article. "For you" is worked out here, so she can
    // still read about other stages and conditions.
    final fetched = await EducationService.getArticles(lifecycleStage: null);

    if (!mounted) return;
    setState(() {
      _articles = fetched;
      _forYouCategories = {
        if (hasPcos) 'PCOS',
        ...?_stageCategories[stage],
      }.toList();
      _isLoading = false;
    });
  }

  // ---------- Helpers ----------

  List<String> get _tags {
    final present = _articles.map((a) => a.category).toSet();
    return [
      'All',
      for (final c in _categoryOrder)
        if (present.contains(c)) c,
      for (final c in present)
        if (!_categoryOrder.contains(c) && c.isNotEmpty) c,
    ];
  }

  List<EducationResponse> get _forYou {
    final list = <EducationResponse>[];
    for (final category in _forYouCategories) {
      list.addAll(_articles.where((a) => a.category == category));
    }
    return list.take(6).toList();
  }

  int _minutes(EducationResponse a) {
    final words = a.content.split(RegExp(r'\s+')).length;
    final m = (words / 180).ceil();
    return m < 1 ? 1 : m;
  }

  IconData _icon(String category) {
    switch (category) {
      case 'Periods':
        return Icons.water_drop_outlined;
      case 'PCOS':
        return Icons.spa_outlined;
      case 'Conditions':
        return Icons.healing_outlined;
      case 'Pregnancy':
        return Icons.pregnant_woman;
      case 'After birth':
        return Icons.child_friendly_outlined;
      case 'Menopause':
        return Icons.timelapse;
      case 'Growing up':
        return Icons.emoji_nature_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  // ---------- Article reader ----------

  /// A block's first line is a heading when the block has more lines,
  /// and the first line is short, not a bullet, and has no full stop.
  bool _isHeading(List<String> lines) {
    final first = lines.first.trim();
    return lines.length > 1 &&
        !first.startsWith('- ') &&
        !first.endsWith('.') &&
        first.length < 45;
  }

  List<Widget> _body(String content) {
    final widgets = <Widget>[];
    for (final block in content.split(RegExp(r'\n\s*\n'))) {
      final lines =
          block.split('\n').where((l) => l.trim().isNotEmpty).toList();
      if (lines.isEmpty) continue;

      var rest = lines;
      if (_isHeading(lines)) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(lines.first.trim(),
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: kWine)),
        ));
        rest = lines.sublist(1);
      } else {
        widgets.add(const SizedBox(height: 10));
      }

      for (final raw in rest) {
        final line = raw.trim();
        if (line.startsWith('- ')) {
          widgets.add(Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 7, right: 10),
                child: Icon(Icons.circle, size: 6, color: kWine),
              ),
              Expanded(
                child: Text(line.substring(2),
                    style: const TextStyle(fontSize: 14, height: 1.5)),
              ),
            ]),
          ));
        } else {
          widgets.add(Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(line, style: const TextStyle(fontSize: 14, height: 1.5)),
          ));
        }
      }
    }
    return widgets;
  }

  Widget _tagChip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: kBlush,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12, color: kWine, fontWeight: FontWeight.bold)),
      );

  void _openArticle(EducationResponse article) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(children: [
              if (article.category.isNotEmpty) ...[
                _tagChip(article.category),
                const SizedBox(width: 8),
              ],
              Text('${_minutes(article)} min read',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
            const SizedBox(height: 12),
            Text(article.title,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: kWine)),
            if (article.summary != null && article.summary!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(article.summary!,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87)),
            ],
            ..._body(article.content),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 6),
            if (article.sourceName != null && article.sourceName!.isNotEmpty)
              Text('Based on guidance from ${article.sourceName}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 4),
            const Text('General information, not a diagnosis.',
                style: TextStyle(fontSize: 12, color: Colors.black45)),
          ],
        ),
      ),
    );
  }

  // ---------- Cards ----------

  Widget _forYouCard(EducationResponse a) {
    return SizedBox(
      width: 230,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openArticle(a),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(_icon(a.category), color: kWine, size: 18),
                  const SizedBox(width: 6),
                  Text('${_minutes(a)} min',
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54)),
                ]),
                const SizedBox(height: 8),
                Text(a.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                if (a.summary != null)
                  Text(a.summary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _listCard(EducationResponse a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => _openArticle(a),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: kBlush,
            child: Icon(_icon(a.category), color: kWine, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  '${a.category.isEmpty ? 'General' : a.category} · ${_minutes(a)} min read',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.black38),
        ]),
      ),
    );
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final shown = _articles.where((a) {
      final tagOk = _tag == 'All' || a.category == _tag;
      final queryOk = q.isEmpty ||
          a.title.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q) ||
          (a.summary?.toLowerCase().contains(q) ?? false) ||
          a.content.toLowerCase().contains(q);
      return tagOk && queryOk;
    }).toList();

    final forYou = _forYou;
    final showForYou = !_isLoading && q.isEmpty && _tag == 'All' && forYou.isNotEmpty;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: kWine,
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search periods, PCOS, pregnancy…',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final tag in _tags)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pill(
                        tag,
                        selected: _tag == tag,
                        onTap: () => setState(() => _tag = tag),
                      ),
                    ),
                ]),
              ),
              if (showForYou) ...[
                const SizedBox(height: 20),
                const Text('For you',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: forYou.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => _forYouCard(forYou[i]),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (!_isLoading && _articles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _tag == 'All' && q.isEmpty
                        ? 'All articles'
                        : '${shown.length} ${shown.length == 1 ? 'article' : 'articles'}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: CircularProgressIndicator(color: kWine)),
                )
              else if (_articles.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text('Could not load articles. Pull down to try again.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54)),
                  ),
                )
              else if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text('Nothing matches. Try another word.',
                        style: TextStyle(color: Colors.black54)),
                  ),
                )
              else
                for (final a in shown) _listCard(a),
            ],
          ),
        ),
      ),
    );
  }
}