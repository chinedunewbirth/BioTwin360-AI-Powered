import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/vitals_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/consent_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await AppState.initialize();
  runApp(DigitalTwinApp(appState: appState));
}

class DigitalTwinApp extends StatelessWidget {
  final AppState appState;
  const DigitalTwinApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp(
        title: 'Digital Twin Health',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/vitals': (_) => const VitalsScreen(),
          '/insights': (_) => const InsightsScreen(),
          '/consent': (_) => const ConsentScreen(),
        },
      ),
    );
  }
}
