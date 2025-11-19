import '../models/user_profile.dart';
import '../models/vital.dart';
import '../models/recommendation.dart';
import 'dart:math';

class AIService {
  /// Returns a risk score 0..100 based on a simple interpretable model.
  static double computeRisk(UserProfile p, List<Vital> vitals) {
    double score = 10.0;
    // BMI
    final bmi = p.bmi;
    if (bmi < 18.5) {
      score += 5;
    } else if (bmi < 25)
      score += 2;
    else if (bmi < 30)
      score += 12;
    else
      score += 20;

    // Smoking & diabetes
    if (p.smoker) score += 15;
    if (p.hasDiabetes) score += 18;
    if (p.age > 45) score += min(25, (p.age - 45) * 0.7);

    // Blood pressure (latest)
    final sbp = _latest(vitals, VitalType.systolicBP);
    final dbp = _latest(vitals, VitalType.diastolicBP);
    if (sbp != null && dbp != null) {
      if (sbp > 180 || dbp > 120) {
        score += 25;
      } else if (sbp >= 140 || dbp >= 90)
        score += 18;
      else if (sbp >= 130 || dbp >= 80)
        score += 10;
      else
        score += 3;
    }

    // Activity trend (steps last 7 days)
    final steps = vitals.where((v) => v.type == VitalType.steps).toList();
    steps.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    if (steps.isNotEmpty) {
      final last = steps.takeLast(7);
      if (last.length >= 2) {
        final avgFirst = last
                .sublist(0, (last.length / 2).floor())
                .fold<double>(0, (s, v) => s + v.value) /
            max(1, (last.length / 2).floor());
        final avgLast = last
                .sublist((last.length / 2).floor())
                .fold<double>(0, (s, v) => s + v.value) /
            max(1, (last.length - (last.length / 2).floor()));
        if (avgLast < avgFirst * 0.8) {
          score += 10; // declining activity
        } else if (avgLast > avgFirst * 1.2) score -= 5; // improving
      }
      final avgSteps =
          last.fold<double>(0, (s, v) => s + v.value) / last.length;
      if (avgSteps < 4000) {
        score += 10;
      } else if (avgSteps < 8000)
        score += 4;
      else
        score -= 4;
    }

    // Sleep (last 7)
    final sleep = vitals.where((v) => v.type == VitalType.sleepHours).toList();
    sleep.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    if (sleep.isNotEmpty) {
      final last = sleep.takeLast(7);
      final avg = last.fold<double>(0, (s, v) => s + v.value) / last.length;
      if (avg < 6) {
        score += 8;
      } else if (avg > 9)
        score += 4;
      else
        score -= 2;
    }

    return score.clamp(0, 100);
  }

  static List<Recommendation> recommendations(
      UserProfile p, List<Vital> vitals) {
    final recs = <Recommendation>[];
    final risk = computeRisk(p, vitals);

    if (risk >= 70) {
      recs.add(Recommendation(
        title: 'Book a GP review',
        detail:
            'Your current risk is high. Please arrange a clinical review to check blood pressure, weight, and metabolic markers within 2 weeks.',
        priority: 1,
      ));
    }

    // Weight related
    final bmi = p.bmi;
    if (bmi >= 25 && bmi < 30) {
      recs.add(Recommendation(
        title: 'Target 5–7% weight reduction',
        detail:
            'Introduce a 300–500 kcal/day deficit and aim for 150 min/week of moderate activity.',
        priority: 2,
      ));
    } else if (bmi >= 30) {
      recs.add(Recommendation(
        title: 'Intensive lifestyle support',
        detail:
            'Consider referral to weight management services and set up weekly check‑ins.',
        priority: 1,
      ));
    }

    // BP
    final sbp = _latest(vitals, VitalType.systolicBP);
    final dbp = _latest(vitals, VitalType.diastolicBP);
    if (sbp != null && dbp != null && (sbp >= 130 || dbp >= 80)) {
      recs.add(Recommendation(
        title: 'Home BP monitoring',
        detail:
            'Measure BP twice daily for 7 days. Reduce sodium, minimise alcohol, and increase physical activity.',
        priority: 1,
      ));
    }

    // Activity
    final steps = vitals.where((v) => v.type == VitalType.steps).toList();
    if (steps.isNotEmpty) {
      final last7 = steps..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final avg = last7.take(7).fold<double>(0, (s, v) => s + v.value) /
          (last7.take(7).length);
      if (avg < 6000) {
        recs.add(Recommendation(
          title: 'Gradual step-up plan',
          detail:
              'Add +1000 steps per day each week until you reach 8k–10k on average.',
          priority: 2,
        ));
      }
    }

    if (p.smoker) {
      recs.add(Recommendation(
        title: 'Smoking cessation support',
        detail:
            'Set a quit date in the next 30 days. Consider NRT and behavioural support.',
        priority: 1,
      ));
    }

    return recs;
  }

  static double? _latest(List<Vital> vitals, VitalType t) {
    final filt = vitals.where((v) => v.type == t).toList();
    filt.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return filt.isNotEmpty ? filt.first.value : null;
  }
}

extension<T> on List<T> {
  List<T> takeLast(int n) {
    if (n <= 0) return <T>[];
    if (n >= length) return List<T>.from(this);
    return sublist(length - n);
  }
}
