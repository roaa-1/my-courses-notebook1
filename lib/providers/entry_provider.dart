import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/entry.dart';
import '../models/entry_type.dart';

class EntryProvider extends ChangeNotifier {
  List<Entry> _entries = [];
  bool _isLoading = false;
  String? _error;
  String? get error => _error;

  String _searchQuery = '';
  EntryType? _typeFilter;
  bool _bookmarkedOnly = false;

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  EntryType? get typeFilter => _typeFilter;
  bool get bookmarkedOnly => _bookmarkedOnly;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      _entries = List.of(MockData.entries);
    } catch (e) {
      _error = 'Could not load your entries. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }




  List<Entry> entriesForCourse(String courseId) {
    final q = _searchQuery.trim().toLowerCase();
    final result = _entries.where((e) {
      if (e.courseId != courseId) return false;
      if (_typeFilter != null && e.type != _typeFilter) return false;
      if (_bookmarkedOnly && !e.isBookmarked) return false;
      if (q.isNotEmpty &&
          !e.title.toLowerCase().contains(q) &&
          !e.content.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }


  List<Entry> get importantDates {
    final result = _entries.where((e) => e.eventDate != null).toList();
    result.sort((a, b) => a.eventDate!.compareTo(b.eventDate!));
    return result;
  }

  Entry? getById(String id) {
    for (final e in _entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  int countForCourse(String courseId) =>
      _entries.where((e) => e.courseId == courseId).length;
  int get totalCount => _entries.length;

  int get bookmarkedCount => _entries.where((e) => e.isBookmarked).length;


  void addEntry(Entry entry) {
    _entries.add(entry);
    notifyListeners();
  }

  void updateEntry(Entry updated) {
    final i = _entries.indexWhere((e) => e.id == updated.id);
    if (i == -1) return;
    _entries[i] = updated;
    notifyListeners();
  }

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void deleteEntriesOfCourse(String courseId) {
    _entries.removeWhere((e) => e.courseId == courseId);
    notifyListeners();
  }

  void toggleBookmark(String id) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i == -1) return;
    _entries[i] =
        _entries[i].copyWith(isBookmarked: !_entries[i].isBookmarked);
    notifyListeners();
  }



  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setTypeFilter(EntryType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setBookmarkedOnly(bool value) {
    _bookmarkedOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _typeFilter = null;
    _bookmarkedOnly = false;
    notifyListeners();
  }
}