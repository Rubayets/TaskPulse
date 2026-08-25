import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class JournalProvider with ChangeNotifier {
  Map<String, String> _entries = {};
  final StorageService _storageService = StorageService();

  Map<String, String> get entries => _entries;

  Future<void> loadJournal() async {
    _entries = await _storageService.loadJournal();
    notifyListeners();
  }

  String getEntryForDate(DateTime date) {
    final dateKey = date.toIso8601String().substring(0, 10);
    return _entries[dateKey] ?? '';
  }

  void saveEntry(DateTime date, String text) {
    final dateKey = date.toIso8601String().substring(0, 10);
    if (text.trim().isEmpty) {
      _entries.remove(dateKey);
    } else {
      _entries[dateKey] = text.trim();
    }
    _storageService.saveJournal(_entries);
    notifyListeners();
  }

  void injectDummyJournalData() {
    final now = DateTime.now();
    final dummyEntries = {
      now.subtract(const Duration(days: 1)).toIso8601String().substring(0, 10): "Had a pretty solid day today. Finished all my habits and even read an extra chapter of my book. Feeling good about this routine!",
      now.subtract(const Duration(days: 2)).toIso8601String().substring(0, 10): "Missed my morning stretch, but managed to catch up on everything else. The pomodoro timer really helped me focus during deep work.",
      now.subtract(const Duration(days: 3)).toIso8601String().substring(0, 10): "Starting to feel the momentum! I'm really glad I started tracking this.",
    };
    
    _entries.addAll(dummyEntries);
    _storageService.saveJournal(_entries);
    notifyListeners();
  }

  void clearJournal() {
    _entries.clear();
    _storageService.saveJournal(_entries);
    notifyListeners();
  }
}
