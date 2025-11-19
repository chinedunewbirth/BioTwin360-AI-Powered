class UserProfile {
  final String name;
  final int age; // years
  final String sex; // 'male' or 'female' or 'other'
  final double heightCm;
  final double weightKg;
  final bool smoker;
  final bool hasDiabetes;
  final bool consentGiven;

  const UserProfile({
    required this.name,
    required this.age,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.smoker,
    required this.hasDiabetes,
    required this.consentGiven,
  });

  UserProfile copyWith({
    String? name,
    int? age,
    String? sex,
    double? heightCm,
    double? weightKg,
    bool? smoker,
    bool? hasDiabetes,
    bool? consentGiven,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      smoker: smoker ?? this.smoker,
      hasDiabetes: hasDiabetes ?? this.hasDiabetes,
      consentGiven: consentGiven ?? this.consentGiven,
    );
  }

  double get bmi {
    final h = heightCm / 100.0;
    return weightKg / (h * h);
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'sex': sex,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'smoker': smoker,
    'hasDiabetes': hasDiabetes,
    'consentGiven': consentGiven,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] ?? 'You',
    age: (j['age'] ?? 30).toInt(),
    sex: j['sex'] ?? 'other',
    heightCm: (j['heightCm'] ?? 170).toDouble(),
    weightKg: (j['weightKg'] ?? 70).toDouble(),
    smoker: j['smoker'] ?? false,
    hasDiabetes: j['hasDiabetes'] ?? false,
    consentGiven: j['consentGiven'] ?? false,
  );
}
