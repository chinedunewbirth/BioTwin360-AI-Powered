import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/risk_gauge.dart';
import '../widgets/mini_line_chart.dart';
import '../models/vital.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final steps = app.vitals.where((v) => v.type == VitalType.steps).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final sleep = app.vitals
        .where((v) => v.type == VitalType.sleepHours)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return Scaffold(
      appBar: AppBar(title: const Text('Digital Twin')),
      drawer: const _MainDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome, ${app.profile.name}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const Text('Your preventive health risk today'),
                    const SizedBox(height: 8),
                    RiskGauge(value: app.risk),
                    Row(
                      children: [
                        Chip(
                            label: Text(
                                'BMI ${app.profile.bmi.toStringAsFixed(1)}')),
                        const SizedBox(width: 8),
                        if (!app.profile.consentGiven)
                          Chip(
                            label: const Text('Consent pending'),
                            backgroundColor: Colors.orange.withOpacity(0.2),
                          )
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: Card(
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: MiniLineChart(
                                points: steps.takeLast(14),
                                label: 'Steps (last 14d)')))),
                const SizedBox(width: 12),
                Expanded(
                    child: Card(
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: MiniLineChart(
                                points: sleep.takeLast(14),
                                label: 'Sleep (h)')))),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Recommendations',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (app.recs.isEmpty)
                      const Text('All good! Keep your healthy habits going.'),
                    for (final r in app.recs.take(4))
                      ListTile(
                        leading: Icon(r.priority == 1
                            ? Icons.priority_high
                            : Icons.check_circle_outline),
                        title: Text(r.title),
                        subtitle: Text(r.detail),
                      )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/vitals'),
        label: const Text('Log Vital'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class _MainDrawer extends StatelessWidget {
  const _MainDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
              child:
                  Text('Digital Twin Health', style: TextStyle(fontSize: 22))),
          ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pushReplacementNamed(context, '/')),
          ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () => Navigator.pushNamed(context, '/profile')),
          ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Vitals'),
              onTap: () => Navigator.pushNamed(context, '/vitals')),
          ListTile(
              leading: const Icon(Icons.insights),
              title: const Text('Insights'),
              onTap: () => Navigator.pushNamed(context, '/insights')),
          ListTile(
              leading: const Icon(Icons.verified_user),
              title: const Text('Consent & Privacy'),
              onTap: () => Navigator.pushNamed(context, '/consent')),
        ],
      ),
    );
  }
}

extension<T> on List<T> {
  List<T> takeLast(int n) {
    if (n <= 0) return <T>[];
    if (n >= length) return List<T>.from(this);
    return sublist(length - n);
  }
}
