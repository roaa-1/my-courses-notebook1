import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../providers/entry_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import 'course_form_screen.dart';
import 'course_notebook_screen.dart';
import '../widgets/error_state.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text(
          'Delete "${course.name}" and all its entries? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final entries = context.read<EntryProvider>();
      final courses = context.read<CourseProvider>();
      final messenger = ScaffoldMessenger.of(context);
      try {
        await courses.deleteCourse(course.id);
        entries.deleteEntriesOfCourse(course.id);
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not delete the course.')),
        );
      }
    }
  }


    void _openForm(BuildContext context, [Course? course]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseFormScreen(course: course)),
    );
  }

  void _openNotebook(BuildContext context, Course course) {
    context.read<EntryProvider>().clearFilters();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseNotebookScreen(courseId: course.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final entryProvider = context.watch<EntryProvider>();

    Widget body;
    if (courseProvider.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (courseProvider.error != null) {
      body = ErrorState(
        message: courseProvider.error!,
        onRetry: () => context.read<CourseProvider>().load(),
      );
    } else if (courseProvider.courses.isEmpty) {
      body = const EmptyState(
        icon: Icons.menu_book_outlined,
        message: 'No courses yet.\nTap + to add your first course.',
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        itemCount: courseProvider.courses.length,
        itemBuilder: (context, i) {
          final course = courseProvider.courses[i];
          return CourseCard(
            course: course,
            entryCount: entryProvider.countForCourse(course.id),
            onTap: () => _openNotebook(context, course),
            onEdit: () => _openForm(context, course),
            onDelete: () => _confirmDelete(context, course),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Courses')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add course'),
      ),
    );
  }
}