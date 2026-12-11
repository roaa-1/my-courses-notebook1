import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/entry_type.dart';
import '../providers/course_provider.dart';
import '../providers/entry_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_tile.dart';
import '../widgets/entry_type_chip.dart';
import 'entry_form_screen.dart';
import 'entry_details_screen.dart';
import '../widgets/error_state.dart';

class CourseNotebookScreen extends StatefulWidget {
  final String courseId;

  const CourseNotebookScreen({super.key, required this.courseId});

  @override
  State<CourseNotebookScreen> createState() => _CourseNotebookScreenState();
}

class _CourseNotebookScreenState extends State<CourseNotebookScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openEntryForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(courseId: widget.courseId),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final course = context.watch<CourseProvider>().getById(widget.courseId);
    final entries = context.watch<EntryProvider>();

    if (course == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline,
          message: 'This course no longer exists.',
        ),
      );
    }

    final list = entries.entriesForCourse(course.id);
    final total = entries.countForCourse(course.id);
    final hasActiveFilter = entries.searchQuery.isNotEmpty ||
        entries.typeFilter != null ||
        entries.bookmarkedOnly;

    Widget content;
    if (entries.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (entries.error != null) {
      content = ErrorState(
        message: entries.error!,
        onRetry: () => context.read<EntryProvider>().load(),
      );
    } else if (total == 0) {
      content = const EmptyState(
        icon: Icons.note_add_outlined,
        message: 'No entries yet.\nTap + to add your first note.',
      );
    } else if (list.isEmpty) {
      content = const EmptyState(
        icon: Icons.search_off,
        message: 'No entries match your search or filters.',
      );
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 88),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final entry = list[i];
          return EntryTile(
            entry: entry,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EntryDetailsScreen(entryId: entry.id),
              ),
            ),
            onToggleBookmark: () =>
                context.read<EntryProvider>().toggleBookmark(entry.id),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(course.name),
        backgroundColor: Color(course.colorValue),
        foregroundColor: Colors.white,
        actions: [
          if (hasActiveFilter)
            IconButton(
              tooltip: 'Clear filters',
              icon: const Icon(Icons.filter_alt_off),
              onPressed: () {
                _searchCtrl.clear();
                context.read<EntryProvider>().clearFilters();
              },
            ),
        ],
      ),
      body: Column(
        children: [
 
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  context.read<EntryProvider>().setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Search title or content',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<EntryProvider>().setSearchQuery('');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),


          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(
                      entries.bookmarkedOnly
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      size: 18,
                    ),
                    label: const Text('Bookmarked'),
                    selected: entries.bookmarkedOnly,
                    onSelected: (v) =>
                        context.read<EntryProvider>().setBookmarkedOnly(v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: entries.typeFilter == null,
                    onSelected: (_) =>
                        context.read<EntryProvider>().setTypeFilter(null),
                  ),
                ),
                for (final type in EntryType.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(type.icon, size: 18, color: type.color),
                      label: Text(type.label),
                      selected: entries.typeFilter == type,
                      onSelected: (_) =>
                          context.read<EntryProvider>().setTypeFilter(type),
                    ),
                  ),
              ],
            ),
          ),

          Expanded(child: content),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEntryForm,
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
    );
  }
}