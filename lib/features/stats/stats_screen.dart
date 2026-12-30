import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  int _streak(Set<DateTime> days) {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  Widget _card(String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final since = DateTime.now().subtract(const Duration(days: 60));
    final stream = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('sessions')
        .where('endedAt', isGreaterThan: Timestamp.fromDate(since))
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final perDay = <DateTime, int>{};
        for (final doc in snap.data!.docs) {
          final data = doc.data();
          final t = (data['endedAt'] as Timestamp).toDate();
          final key = DateTime(t.year, t.month, t.day);
          perDay[key] = (perDay[key] ?? 0) + (data['minutes'] as num).toInt();
        }

        final last7 = List.generate(
            7, (i) => DateTime(today.year, today.month, today.day - (6 - i)));
        final maxMin =
            last7.map((d) => perDay[d] ?? 0).fold<int>(1, (a, b) => b > a ? b : a);
        final week = last7.fold<int>(0, (sum, d) => sum + (perDay[d] ?? 0));

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _card('Today', '${perDay[today] ?? 0} min'),
                _card('This week', '$week min'),
                _card('Streak', '${_streak(perDay.keys.toSet())} days'),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Last 7 days',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: last7.map((d) {
                  final m = perDay[d] ?? 0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('$m', style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 4),
                        Container(
                          height: 100 * m / maxMin,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(_days[d.weekday - 1],
                            style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}