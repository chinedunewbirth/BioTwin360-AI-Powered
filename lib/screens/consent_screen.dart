import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Consent & Privacy')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Data Use', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Your data is stored locally on-device in this sample app. '
                'If you enable consent, analytics will be computed to personalise insights. '
                'No data is sent anywhere in this demo.'),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('I consent to personalised analytics'),
              value: app.profile.consentGiven,
              onChanged: (v)=>app.toggleConsent(v),
            ),
            const SizedBox(height: 8),
            const Text('You may revoke consent at any time. This will reset analytics features.'),
          ],
        ),
      ),
    );
  }
}
