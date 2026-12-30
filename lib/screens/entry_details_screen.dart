import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/course_provider.dart';
import '../providers/entry_provider.dart';
import '../widgets/ai_note_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_type_chip.dart';
import 'entry_form_screen.dart';

class EntryDetailsScreen extends StatelessWidget {
  final String entryId;

  const EntryDetailsScreen({super.key, required this.entryId});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This cannot be undone.'),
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
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      try {
        await context.read<EntryProvider>().deleteEntry(entryId);
        navigator.pop();
        messenger.showSnackBar(const SnackBar(content: Text('Entry deleted')));
      } catch (_) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not delete the entry.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = context.watch<EntryProvider>().getById(entryId);

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          message: 'This entry no longer exists.',
        ),
      );
    }

    final course = context.watch<CourseProvider>().getById(entry.courseId);
    final outline = Theme.of(context).colorScheme.outline;
    final fullDate = DateFormat('EEEE, d MMM yyyy');
    final createdFormat = DateFormat('d MMM yyyy, HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(course?.name ?? 'Entry'),
        backgroundColor: course != null ? Color(course.colorValue) : null,
        foregroundColor: course != null ? Colors.white : null,
        actions: [
          IconButton(
            tooltip: entry.isBookmarked ? 'Remove bookmark' : 'Add bookmark',
            icon: Icon(
              entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
            ),
            onPressed: () =>
                context.read<EntryProvider>().toggleBookmark(entry.id),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EntryFormScreen(
                  courseId: entry.courseId,
                  entry: entry,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entry.title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: EntryTypeChip(type: entry.type),
          ),
          const SizedBox(height: 16),
          if (entry.eventDate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.event, size: 18, color: entry.type.color),
                  const SizedBox(width: 8),
                  Text(
                    fullDate.format(entry.eventDate!),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Icon(Icons.schedule, size: 18, color: outline),
              const SizedBox(width: 8),
              Text(
                'Created ${createdFormat.format(entry.createdAt)}',
                style: TextStyle(color: outline),
              ),
            ],
          ),
          const Divider(height: 32),
          SelectableText(
            entry.content,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 16),
          AiNoteActions(entryId: entry.id),
          if (entry.attachmentPath != null &&
              entry.attachmentPath!.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Attachment',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            FutureBuilder<String>(
              future: Supabase.instance.client.storage
                  .from('attachments')
                  .createSignedUrl(entry.attachmentPath!, 3600),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Text(
                    'Could not load attachment.',
                    style: TextStyle(color: outline),
                  );
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Text(
                      'Could not display image.',
                      style: TextStyle(color: outline),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}