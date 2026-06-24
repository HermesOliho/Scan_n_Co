import 'package:flutter/foundation.dart';
import '../models/scan_history.dart';
import '../services/history_service.dart';

class ScanHistoryProvider extends ChangeNotifier {
  final HistoryService _service = HistoryService();
  List<ScanHistory> _history = [];
  bool _isLoading = false;
  String _filter = 'Tous';

  List<ScanHistory> get history {
    if (_filter == 'Tous') return _history;
    return _history.where((e) => e.type == _filter).toList();
  }

  List<ScanHistory> get allHistory => _history;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    _history = await _service.getHistory();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEntry(ScanHistory entry) async {
    await _service.saveHistory(entry);
    await loadHistory();
  }

  Future<void> removeEntry(String id) async {
    await _service.deleteHistory(id);
    await loadHistory();
  }

  Future<void> clearAll() async {
    await _service.clearHistory();
    await loadHistory();
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }
}
