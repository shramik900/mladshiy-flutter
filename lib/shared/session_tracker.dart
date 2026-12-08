import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks foreground use locally. No account, analytics SDK or network calls.
class SessionTracker extends StatefulWidget {
  const SessionTracker({super.key, required this.child});

  final Widget child;

  @override
  State<SessionTracker> createState() => _SessionTrackerState();
}

class _SessionTrackerState extends State<SessionTracker> with WidgetsBindingObserver {
  DateTime? _resumedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resumedAt = DateTime.now();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resumedAt ??= DateTime.now();
    } else {
      _saveElapsed();
    }
  }

  String _dayStamp(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${year}-${month}-${day}';
  }

  Future<void> _saveElapsed() async {
    final started = _resumedAt;
    if (started == null) return;
    _resumedAt = null;
    final now = DateTime.now();
    final elapsed = now.difference(started).inSeconds;
    if (elapsed < 1) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      final key = 'daily_${_dayStamp(started)}_seconds';
      await preferences.setInt(key, (preferences.getInt(key) ?? 0) + elapsed);
    } catch (_) {
      // Session tracking is optional; it must never block the child app.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _saveElapsed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
