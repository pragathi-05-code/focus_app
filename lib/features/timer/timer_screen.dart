import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/focus_session.dart';
import '../../services/session_service.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final _subjects = ['Maths', 'DSA', 'AI/ML', 'Other'];
  String _subject = 'DSA';
  int _minutes = 25;
  int _secondsLeft = 25 * 60;
  Timer? _timer;
  bool get _running => _timer != null;

  void _start() {
    _secondsLeft = _minutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        _finish(completed: true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
    setState(() {});
  }

  Future<void> _finish({required bool completed}) async {
    _timer?.cancel();
    _timer = null;
    final studied = completed ? _minutes : ((_minutes * 60 - _secondsLeft) ~/ 60);
    setState(() => _secondsLeft = _minutes * 60);
    if (studied < 1) return;
    await SessionService.save(FocusSession(
      subject: _subject,
      minutes: studied,
      endedAt: DateTime.now(),
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved $studied min of $_subject')),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

   @override
  Widget build(BuildContext context) {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: _secondsLeft / (_minutes * 60),
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                    ),
                  ),
                  Text('$m:$s',
                      style: const TextStyle(
                          fontSize: 52, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: _subjects
                  .map((e) => ChoiceChip(
                        label: Text(e),
                        selected: _subject == e,
                        onSelected:
                            _running ? null : (_) => setState(() => _subject = e),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [15, 25, 45, 60]
                  .map((e) => ChoiceChip(
                        label: Text('$e min'),
                        selected: _minutes == e,
                        onSelected: _running
                            ? null
                            : (_) => setState(() {
                                  _minutes = e;
                                  _secondsLeft = e * 60;
                                }),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 28),
            _running
                ? FilledButton(
                    onPressed: () => _finish(completed: false),
                    child: const Text('Stop and save'),
                  )
                : FilledButton(
                    onPressed: _start, child: const Text('Start focus')),
          ],
        ),
      ),
    );
  }
}