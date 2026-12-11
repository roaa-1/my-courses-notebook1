import '../models/course.dart';
import '../models/entry.dart';
import '../models/entry_type.dart';

class MockData {
  static final List<Course> courses = [
    const Course(
      id: 'c1',
      name: 'Mobile Application Development',
      code: 'COMP438',
      instructor: 'Dr. Ahmad',
      description: 'Flutter, state management and Supabase.',
      colorValue: 0xFF3F51B5, 
    ),
    const Course(
      id: 'c2',
      name: 'Database Systems',
      code: 'COMP333',
      instructor: 'Dr. Sara',
      description: 'SQL, normalization and transactions.',
      colorValue: 0xFF009688, 
    ),
    const Course(
      id: 'c3',
      name: 'Software Engineering',
      code: 'COMP350',
      instructor: 'Dr. Omar',
      colorValue: 0xFFFF9800, 
    ),
  ];

  static final List<Entry> entries = [
    Entry(
      id: 'e1',
      courseId: 'c1',
      title: 'Widgets basics',
      content: 'Everything is a widget. Stateless vs Stateful.',
      type: EntryType.lectureNote,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      isBookmarked: true,
    ),
    Entry(
      id: 'e2',
      courseId: 'c1',
      title: 'Phase 1 deadline',
      content: 'Submit the Flutter app with the source code.',
      type: EntryType.importantDate,
      eventDate: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Entry(
      id: 'e3',
      courseId: 'c1',
      title: 'Provider documentation',
      content: 'Official docs for the provider package.',
      type: EntryType.resource,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Entry(
      id: 'e4',
      courseId: 'c2',
      title: 'Normal forms',
      content: '1NF, 2NF, 3NF and BCNF with examples.',
      type: EntryType.lectureNote,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    Entry(
      id: 'e5',
      courseId: 'c2',
      title: 'Lab session moved',
      content: 'Next lab is moved to Wednesday.',
      type: EntryType.announcement,
      eventDate: DateTime.now().add(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isBookmarked: true,
    ),
    Entry(
      id: 'e6',
      courseId: 'c3',
      title: 'Agile vs Waterfall',
      content: 'Main differences and when to use each.',
      type: EntryType.generalNote,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    Entry(
      id: 'e7',
      courseId: 'c3',
      title: 'Project proposal due',
      content: 'Team proposal document, max 3 pages.',
      type: EntryType.importantDate,
      eventDate: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];
}