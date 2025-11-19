import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/vital.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../models/recommendation.dart';

class AppState extends ChangeNotifier {
  late StorageService storage;
  late UserProfile profile;
  List<Vital> vitals = [];
  double risk = 0;
  List<Recommendation> recs = [];

  AppState();

  static Future<AppState> initialize() async {
    final st = AppState();
    final prefs = await SharedPreferences.getInstance();
    st.storage = StorageService(prefs);
    st.profile = st.storage.loadProfile();
    st.vitals = st.storage.loadVitals();
    st._recompute();
    if (st.vitals.isEmpty) {
      st._seedDemoData();
    }
    return st;
  }

  void updateProfile(UserProfile p) {
    profile = p;
    storage.saveProfile(p);
    _recompute();
  }

  void addVital(Vital v) {
    vitals.add(v);
    vitals.sort((a,b)=>a.timestamp.compareTo(b.timestamp));
    storage.saveVitals(vitals);
    _recompute();
  }

  void removeVitalAt(int index) {
    vitals.removeAt(index);
    storage.saveVitals(vitals);
    _recompute();
  }

  void toggleConsent(bool value) {
    profile = profile.copyWith(consentGiven: value);
    storage.saveProfile(profile);
    notifyListeners();
  }

  void _recompute() {
    risk = AIService.computeRisk(profile, vitals);
    recs = AIService.recommendations(profile, vitals);
    notifyListeners();
  }

  void _seedDemoData() {
    final now = DateTime.now();
    for (int i = 0; i < 14; i++) {
      addVital(Vital(type: VitalType.steps, value: 4000 + (i*250) % 3000, timestamp: now.subtract(Duration(days: 14 - i))));
      addVital(Vital(type: VitalType.sleepHours, value: 6 + (i % 3).toDouble(), timestamp: now.subtract(Duration(days: 14 - i))));
    }
    addVital(Vital(type: VitalType.systolicBP, value: 134, timestamp: now.subtract(const Duration(days: 1))));
    addVital(Vital(type: VitalType.diastolicBP, value: 86, timestamp: now.subtract(const Duration(days: 1))));
  }
}
