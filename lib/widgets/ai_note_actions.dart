import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/entry_provider.dart';

/// Summarize / organize a note with AI. The note changes only after approval.
class AiNoteActions extends StatefulWidget {
  final String entryId;

  const AiNoteActions({super.key, required this.entryId});

  @override
  State<AiNoteActions> createState() => _AiNoteActionsState();
}

class _AiNoteActionsState extends State<AiNoteActions> {
  bool _loading = false;

  void _show(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  TextDirection _direction(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text)
          ? TextDirection.rtl
          : TextDirection.ltr;

  Future<void> _run(String action) async {
    setState(() => _loading = true);
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'ai-assistant',
        body: {
          'mode': 'summarize',
          'action': action,
          'entryId': widget.entryId,
        },
      );
      if (!mounted) return;

      final data = response.data;
      if (data is! Map || data['ok'] != true) {
        _show(data is Map && data['answer'] != null
            ? data['answer'].toString()
            : 'The AI request failed. Please try again.');
        return;
      }
      await _review(data['answer'].toString());
    } catch (_) {
      if (mounted) _show('The AI request failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _review(String result) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Review AI result'),
        content: SingleChildScrollView(
          child: SelectableText(result, textDirection: _direction(result)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Replace note'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;

    final provider = context.read<EntryProvider>();
    final entry = provider.getById(widget.entryId);
    if (entry == null) return;
    try {
      await provider.updateEntry(entry.copyWith(content: result));
      if (mounted) _show('Note updated');
    } catch (_) {
      if (mounted) _show('Could not save the note. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Wrap(
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => _run('summarize'),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Summarize'),
        ),
        OutlinedButton.icon(
          onPressed: () => _run('organize'),
          icon: const Icon(Icons.format_list_bulleted),
          label: const Text('Organize'),
        ),
      ],
    );
  }
}