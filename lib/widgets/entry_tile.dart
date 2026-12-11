import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/entry.dart';
import 'entry_type_chip.dart';

class EntryTile extends StatelessWidget {
  final Entry entry;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  const EntryTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy');
    final outline = Theme.of(context).colorScheme.outline;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: entry.isBookmarked
                        ? 'Remove bookmark'
                        : 'Add bookmark',
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      entry.isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: entry.isBookmarked ? Colors.amber[700] : outline,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  entry.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    EntryTypeChip(type: entry.type),
                    const Spacer(),
                    Icon(
                      entry.eventDate != null ? Icons.event : Icons.schedule,
                      size: 14,
                      color: outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateFormat.format(entry.eventDate ?? entry.createdAt),
                      style: TextStyle(fontSize: 12, color: outline),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}