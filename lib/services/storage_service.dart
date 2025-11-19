import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/vital.dart';

class StorageService {
  static const _kProfile = 'profile';
  static const _kVitals = 'vitals';

  final SharedPreferences prefs;
  StorageService(this.prefs);

  Future<void> saveProfile(UserProfile p) async {
    await prefs.setString(_kProfile, jsonEncode(p.toJson()));
  }

  UserProfile loadProfile() {
    final raw = prefs.getString(_kProfile);
    if (raw == null) {
      return const UserProfile(
        name: 'You',
        age: 30,
        sex: 'other',
        heightCm: 170,
        weightKg: 70,
        smoker: false,
        hasDiabetes: false,
        consentGiven: false,
      );
    }
    return UserProfile.fromJson(jsonDecode(raw));
  }

  Future<void> saveVitals(List<Vital> vitals) async {
    await prefs.setString(_kVitals, jsonEncode(vitals.map((e)=>e.toJson()).toList()));
  }

  List<Vital> loadVitals() {
    final raw = prefs.getString(_kVitals);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List);
    return list.map((e)=>Vital.fromJson(e)).toList();
  }
}
