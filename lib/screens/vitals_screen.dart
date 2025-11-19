import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/vital.dart';

class VitalsScreen extends StatefulWidget {
  const VitalsScreen({super.key});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  VitalType type = VitalType.steps;
  final TextEditingController valueCtrl = TextEditingController();

  @override
  void dispose() {
    valueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Vitals')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<VitalType>(
                    initialValue: type,
                    items: VitalType.values
                        .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e.name)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => type = v ?? VitalType.steps),
                    decoration: const InputDecoration(labelText: 'Type'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: valueCtrl,
                    decoration: const InputDecoration(labelText: 'Value'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final val = double.tryParse(valueCtrl.text);
                    if (val == null) return;
                    app.addVital(Vital(
                        type: type, value: val, timestamp: DateTime.now()));
                    valueCtrl.clear();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                )
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: app.vitals.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final v = app.vitals[i];
                  return ListTile(
                    leading: const Icon(Icons.monitor_heart),
                    title: Text(
                        '${v.type.name}  •  ${v.value.toStringAsFixed(1)}'),
                    subtitle: Text(v.timestamp.toLocal().toString()),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          context.read<AppState>().removeVitalAt(i),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
