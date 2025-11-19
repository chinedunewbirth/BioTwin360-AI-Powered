import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/vital.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final bpSys = app.vitals.where((v)=>v.type==VitalType.systolicBP).toList()..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    final steps = app.vitals.where((v)=>v.type==VitalType.steps).toList()..sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    final sleep = app.vitals.where((v)=>v.type==VitalType.sleepHours).toList()..sort((a,b)=>a.timestamp.compareTo(b.timestamp));

    double avg(List<Vital> xs) => xs.isEmpty ? 0 : xs.map((e)=>e.value).reduce((a,b)=>a+b) / xs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(child: ListTile(
              leading: const Icon(Icons.health_and_safety_outlined),
              title: Text('Current risk: ${app.risk.toStringAsFixed(0)} / 100'),
              subtitle: const Text('Based on BMI, BP and lifestyle trends'),
            )),
            const SizedBox(height: 8),
            Card(child: ListTile(
              leading: const Icon(Icons.directions_walk),
              title: Text('Avg steps (14d): ${avg(steps.takeLast(14)).toStringAsFixed(0)}'),
            )),
            Card(child: ListTile(
              leading: const Icon(Icons.bedtime),
              title: Text('Avg sleep (14d): ${avg(sleep.takeLast(14)).toStringAsFixed(1)} h'),
            )),
            Card(child: ListTile(
              leading: const Icon(Icons.bloodtype),
              title: Text('Latest SBP: ${bpSys.isEmpty ? 'N/A' : bpSys.last.value.toStringAsFixed(0)} mmHg'),
            )),
            const SizedBox(height: 12),
            Text('All recommendations', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final r in app.recs)
              Card(child: ListTile(
                leading: Icon(r.priority==1 ? Icons.priority_high : Icons.check),
                title: Text(r.title),
                subtitle: Text(r.detail),
              )),
          ],
        ),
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
