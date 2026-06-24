import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/scan_history.dart';

class HistoryService {
  Future<List<ScanHistory>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(AppConstants.historyKey);

    if (data == null || data.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(data) as List<dynamic>;
    return jsonList
        .map((e) => ScanHistory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHistory(ScanHistory entry) async {
    final history = await getHistory();
    history.insert(0, entry);
    await _persist(history);
  }

  Future<void> deleteHistory(String id) async {
    final history = await getHistory();
    history.removeWhere((e) => e.id == id);
    await _persist(history);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.historyKey);
  }

  Future<void> _persist(List<ScanHistory> history) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(AppConstants.historyKey, encoded);
  }
}
