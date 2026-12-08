// ignore_for_file: unintended_html_in_doc_comment

import 'package:flutter/material.dart';
import 'package:herlife/screens/tabs/ask_tab.dart';
import 'package:herlife/screens/tabs/ui.dart';
import 'package:herlife/services/auth_service.dart';
import 'package:herlife/widgets/herlife_logo.dart';

/// The one header used by every tab, all on ONE line:
/// [HL logo] [title ..................] [Ask button]
///
/// The life stage is not shown here. It lives in Settings > Lifecycle Stage,
/// so showing it again would be a duplicate.
///
/// Home:   const HerLifeHeader()                      -> "Hi, Garima"
/// Others: const HerLifeHeader(title: 'Track')        -> "Track"
class HerLifeHeader extends StatefulWidget {
  /// null means Home: shows "Hi, <name>".
  final String? title;

  /// Old parameter, kept so screens you haven't updated yet still compile.
  /// It is treated as the title. Switch these to `title:` when you can.
  final String? subtitle;

  final bool showAsk;

  /// Add 1 to this number to make every header reload the name.
  static final ValueNotifier<int> reload = ValueNotifier<int>(0);

  const HerLifeHeader({
    super.key,
    this.title,
    this.subtitle,
    this.showAsk = true,
  });

  @override
  State<HerLifeHeader> createState() => _HerLifeHeaderState();
}

class _HerLifeHeaderState extends State<HerLifeHeader> {
  String? _name;

  // Only the Home header greets by name, so only it needs to load one.
  bool get _needsName => widget.title == null && widget.subtitle == null;

  @override
  void initState() {
    super.initState();
    _load();
    HerLifeHeader.reload.addListener(_load);
  }

  @override
  void dispose() {
    HerLifeHeader.reload.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!_needsName) return;
    final name = await AuthService.currentName();
    if (!mounted) return;
    setState(() => _name = name);
  }

  void _openAsk() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AskTab()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.title ?? widget.subtitle ?? 'Hi, ${_name ?? 'there'}';

    return Row(
      children: [
        const HerLifeLogoMark(size: 32),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: kWine,
            ),
          ),
        ),
        if (widget.showAsk) ...[
          const SizedBox(width: 8),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: _openAsk,
              borderRadius: BorderRadius.circular(14),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.chat_bubble_outline, color: kWine, size: 22),
              ),
            ),
          ),
        ],
      ],
    );
  }
}