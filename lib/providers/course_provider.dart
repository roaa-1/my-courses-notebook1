import 'package:flutter/foundation.dart';
import '../data/mock_data.dart';
import '../models/course.dart';

class CourseProvider extends ChangeNotifier {
  List<Course> _courses = [];
  bool _isLoading = false;

  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? _error;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      _courses = List.of(MockData.courses);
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

  void addCourse(Course course) {
    _courses.add(course);
    notifyListeners();
  }

  void updateCourse(Course updated) {
    final i = _courses.indexWhere((c) => c.id == updated.id);
    if (i == -1) return;
    _courses[i] = updated;
    notifyListeners();
  }

  void deleteCourse(String id) {
    _courses.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}