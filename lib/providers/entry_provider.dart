import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/entry.dart';
import '../models/entry_type.dart';

class EntryProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Entry> _entries = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  EntryType? _typeFilter;
  bool _bookmarkedOnly = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  EntryType? get typeFilter => _typeFilter;
  bool get bookmarkedOnly => _bookmarkedOnly;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _supabase
          .from('notes')
          .select()
          .order('created_at', ascending: false);
      _entries = (data as List)
          .map((row) => Entry.fromJson(row as Map<String, dynamic>))
          .toList();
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

  Future<void> addEntry(Entry entry) async {
    final row = await _supabase
        .from('notes')
        .insert(entry.toInsertJson())
        .select()
        .single();
    _entries.insert(0, Entry.fromJson(row));
    notifyListeners();
  }

  Future<void> updateEntry(Entry updated) async {
    final row = await _supabase
        .from('notes')
        .update(updated.toInsertJson())
        .eq('id', updated.id)
        .select()
        .single();
    final i = _entries.indexWhere((e) => e.id == updated.id);
    if (i == -1) return;
    _entries[i] = Entry.fromJson(row);
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    await _supabase.from('notes').delete().eq('id', id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void deleteEntriesOfCourse(String courseId) {
    _entries.removeWhere((e) => e.courseId == courseId);
    notifyListeners();
  }

  Future<void> toggleBookmark(String id) async {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final newValue = !_entries[i].isBookmarked;
    await _supabase
        .from('notes')
        .update({'is_bookmarked': newValue})
        .eq('id', id);
    _entries[i] = _entries[i].copyWith(isBookmarked: newValue);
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

  void clear() {
    _entries = [];
    _error = null;
    _isLoading = false;
    clearFilters();
  }
}