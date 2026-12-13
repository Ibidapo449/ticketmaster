import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Switches between featured and compact event layouts, remembering the choice.
class EventHeadingVisibility extends StatefulWidget {
  final Widget child;
  final Widget compactChild;
  const EventHeadingVisibility(
      {super.key, required this.child, required this.compactChild});

  @override
  State<EventHeadingVisibility> createState() => _EventHeadingVisibilityState();
}

class _EventHeadingVisibilityState extends State<EventHeadingVisibility> {
  static const _preferenceKey = 'my_events.heading_hidden';
  bool _hidden = true;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _hidden = prefs.getBool(_preferenceKey) ?? false;
      _loaded = true;
    });
  }

  Future<void> _toggle() async {
    final hidden = !_hidden;
    setState(() => _hidden = hidden);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_preferenceKey, hidden);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: _loaded ? _toggle : null,
        child: _hidden ? widget.compactChild : widget.child,
      );
}
