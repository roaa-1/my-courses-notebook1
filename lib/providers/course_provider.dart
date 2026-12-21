import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/course.dart';

class CourseProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _supabase
          .from('courses')
          .select()
          .order('created_at', ascending: false);
      _courses = (data as List)
          .map((row) => Course.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = 'Could not load your courses. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Course? getById(String id) {
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> addCourse(Course course) async {
    final row = await _supabase
        .from('courses')
        .insert(course.toInsertJson())
        .select()
        .single();
    _courses.insert(0, Course.fromJson(row));
    notifyListeners();
  }

  Future<void> updateCourse(Course updated) async {
    final row = await _supabase
        .from('courses')
        .update(updated.toInsertJson())
        .eq('id', updated.id)
        .select()
        .single();
    final i = _courses.indexWhere((c) => c.id == updated.id);
    if (i == -1) return;
    _courses[i] = Course.fromJson(row);
    notifyListeners();
  }

  Future<void> deleteCourse(String id) async {
    await _supabase.from('courses').delete().eq('id', id);
    _courses.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void clear() {
    _courses = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}