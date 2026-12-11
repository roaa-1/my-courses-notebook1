import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/entry.dart';
import '../providers/course_provider.dart';
import '../providers/entry_provider.dart';
import '../widgets/empty_state.dart';
import 'entry_details_screen.dart';
import '../widgets/error_state.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _relativeLabel(DateTime date, DateTime today) {
  final a = DateTime.utc(date.year, date.month, date.day);
  final b = DateTime.utc(today.year, today.month, today.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff > 1) return 'In $diff days';
  return '${-diff} days ago';
}

class DatesScreen extends StatelessWidget {
  const DatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entryProvider = context.watch<EntryProvider>();
    final courseProvider = context.watch<CourseProvider>();

    final today = _dateOnly(DateTime.now());
    final all = entryProvider.importantDates; 

    final upcoming =
        all.where((e) => !_dateOnly(e.eventDate!).isBefore(today)).toList();
    final past = all
        .where((e) => _dateOnly(e.eventDate!).isBefore(today))
        .toList()
        .reversed
        .toList();

    Widget tileFor(Entry e) {
      final course = courseProvider.getById(e.courseId);
      return _DateTile(
        entry: e,
        courseName: course?.name ?? 'Unknown course',
        color: course != null ? Color(course.colorValue) : Colors.grey,
        relative: _relativeLabel(e.eventDate!, today),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EntryDetailsScreen(entryId: e.id),
          ),
        ),
      );
    }

    Widget body;
    if (entryProvider.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    }else if (entryProvider.error != null) {
      body = ErrorState(
        message: entryProvider.error!,
        onRetry: () => context.read<EntryProvider>().load(),
      );
    } else if (all.isEmpty) {
      body = const EmptyState(
        icon: Icons.event_busy,
        message: 'No important dates yet.\n'
            'Add a date to any entry and it will show up here.',
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          if (upcoming.isNotEmpty) ...[
            const _SectionHeader('Upcoming'),
            for (final e in upcoming) tileFor(e),
          ],
          if (past.isNotEmpty) ...[
            const _SectionHeader('Past'),
            for (final e in past) tileFor(e),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Important Dates')),
      body: body,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final Entry entry;
  final String courseName;
  final Color color;
  final String relative;
  final VoidCallback onTap;

  const _DateTile({
    required this.entry,
    required this.courseName,
    required this.color,
    required this.relative,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final date = entry.eventDate!;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('d').format(date),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                DateFormat('MMM').format(date).toUpperCase(),
                style: TextStyle(fontSize: 11, color: color),
              ),
            ],
          ),
        ),
        title: Text(
          entry.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '$courseName • ${entry.type.label}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          relative,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}