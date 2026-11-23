import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

final screeningHistoryProvider =
    StateNotifierProvider<ScreeningHistoryNotifier, List<ScreeningResult>>(
  (ref) => ScreeningHistoryNotifier(),
);

/// Persists screening metadata & case IDs locally.
///
/// Privacy rule: Raw skin images are NEVER saved in local history.
class ScreeningHistoryNotifier extends StateNotifier<List<ScreeningResult>> {
  ScreeningHistoryNotifier() : super(const []) {
    load();
  }

  static const _storageKey = 'screening_history_v1';
  static const _maxEntries = 30;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? const [];
    final parsed = <ScreeningResult>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          parsed.add(ScreeningResult.fromStorageJson(decoded));
        }
      } catch (_) {
        // Ignore malformed legacy entries safely
      }
    }
    parsed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = parsed;
  }

  Future<void> addResult(ScreeningResult result) async {
    final updated = [result, ...state].take(_maxEntries).toList();
    state = updated;
    await _persist(updated);
  }

  Future<void> updateDoctorReview(
    String localId,
    DoctorReviewStatus review,
  ) async {
    final updated = state
        .map((item) =>
            item.localId == localId ? item.copyWith(doctorReview: review) : item)
        .toList();
    state = updated;
    await _persist(updated);
  }

  Future<void> clearAll() async {
    state = const [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _persist(List<ScreeningResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        items.map((item) => jsonEncode(item.toStorageJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}
