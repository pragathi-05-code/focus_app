import 'package:flutter/material.dart';

import '../../services/blocker_service.dart';

class BlockerScreen extends StatefulWidget {
  const BlockerScreen({super.key});

  @override
  State<BlockerScreen> createState() => _BlockerScreenState();
}

class _BlockerScreenState extends State<BlockerScreen>
    with WidgetsBindingObserver {
  bool _usage = false;
  bool _overlay = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final usage = await BlockerService.hasUsageAccess();
    final overlay = await BlockerService.hasOverlayPermission();
    if (mounted) {
      setState(() {
        _usage = usage;
        _overlay = overlay;
      });
    }
  }

  Widget _tile(String title, String why, bool granted, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(
          granted ? Icons.check_circle : Icons.error_outline,
          color: granted ? Colors.green : Colors.orange,
        ),
        title: Text(title),
        subtitle: Text(why),
        trailing: granted
            ? null
            : FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
                onPressed: onTap,
                child: const Text('Allow'),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('App blocker setup',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Focus App needs two permissions to block distracting apps. '
            'Your usage data stays on your phone.'),
        const SizedBox(height: 16),
        _tile(
          'Usage access',
          'Lets the app see which app is open right now.',
          _usage,
          BlockerService.openUsageAccessSettings,
        ),
        _tile(
          'Display over other apps',
          'Lets the app show a blocked screen on top.',
          _overlay,
          BlockerService.openOverlaySettings,
        ),
      ],
    );
  }
}