class Recommendation {
  final String title;
  final String detail;
  final int priority; // 1 high, 2 medium, 3 low

  Recommendation({required this.title, required this.detail, this.priority = 2});
}
