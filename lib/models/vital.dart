enum VitalType { heartRate, systolicBP, diastolicBP, steps, sleepHours, glucose }

class Vital {
  final VitalType type;
  final double value;
  final DateTime timestamp;

  Vital({required this.type, required this.value, required this.timestamp});

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'value': value,
    'timestamp': timestamp.toIso8601String(),
  };

  factory Vital.fromJson(Map<String, dynamic> j) => Vital(
    type: VitalType.values.firstWhere((e) => e.name == j['type'], orElse: () => VitalType.heartRate),
    value: (j['value'] as num).toDouble(),
    timestamp: DateTime.parse(j['timestamp']),
  );
}
