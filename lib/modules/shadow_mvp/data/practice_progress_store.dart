import '../../../data/local/shared_prefs/storage.dart';

class PracticeProgressStore {
  PracticeProgressStore._();

  static Map<String, int> get completedCounts =>
      Storage.shadowMvpCompletedCounts;

  static int completedCountFor(String passageId) =>
      completedCounts[passageId] ?? 0;

  static bool isCompleted(String passageId) => completedCountFor(passageId) > 0;

  static int get totalCompletedPassages =>
      completedCounts.values.where((count) => count > 0).length;

  static String? get lastPassageId => Storage.shadowMvpLastPassageId;

  static int get totalPracticeSeconds => Storage.shadowMvpTotalPracticeSeconds;

  static int get totalPracticeMinutes {
    final seconds = totalPracticeSeconds;
    if (seconds <= 0) return 0;
    return (seconds / 60).ceil();
  }

  static Future<void> recordCompletion({
    required String passageId,
    required int durationSeconds,
    DateTime? now,
  }) async {
    final current = Map<String, int>.from(Storage.shadowMvpCompletedCounts);
    current[passageId] = (current[passageId] ?? 0) + 1;
    await Storage.setShadowMvpCompletedCounts(current);
    await Storage.setShadowMvpLastPassageId(passageId);

    final safeSeconds = durationSeconds < 0 ? 0 : durationSeconds;
    if (safeSeconds > 0) {
      await Storage.setShadowMvpTotalPracticeSeconds(
        Storage.shadowMvpTotalPracticeSeconds + safeSeconds,
      );
    }

    final today = _dateKey(now ?? DateTime.now());
    final dates = Storage.echoPracticeDates.toSet()..add(today);
    final sorted = dates.toList()..sort();
    await Storage.setEchoPracticeDates(sorted);
  }

  static int currentStreak({DateTime? now}) {
    final dates = Storage.echoPracticeDates.toSet();
    if (dates.isEmpty) return 0;

    final reference = now ?? DateTime.now();
    var cursor = DateTime(reference.year, reference.month, reference.day);
    if (!dates.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!dates.contains(_dateKey(cursor))) return 0;
    }

    var streak = 0;
    while (dates.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
