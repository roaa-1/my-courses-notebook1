import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/entry.dart';
import '../models/entry_type.dart';
import '../providers/entry_provider.dart';
import '../widgets/entry_type_chip.dart';

class EntryFormScreen extends StatefulWidget {
  final String courseId;
  final Entry? entry; 

  const EntryFormScreen({super.key, required this.courseId, this.entry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  late EntryType _type;
  DateTime? _eventDate;
  bool _dateMissing = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _contentCtrl = TextEditingController(text: e?.content ?? '');
    _type = e?.type ?? EntryType.lectureNote;
    _eventDate = e?.eventDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _eventDate = picked;
        _dateMissing = false;
      });
    }
  }

  void _save() {
    final formValid = _formKey.currentState!.validate();

  
    final dateMissing = _type == EntryType.importantDate && _eventDate == null;
    setState(() => _dateMissing = dateMissing);

    if (!formValid || dateMissing) return;

    final provider = context.read<EntryProvider>();

    if (_isEditing) {
      provider.updateEntry(
        widget.entry!.copyWith(
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          type: _type,
          eventDate: _eventDate,
          clearEventDate: _eventDate == null,
        ),
      );
    } else {
      provider.addEntry(
        Entry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          courseId: widget.courseId,
          title: _titleCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
          type: _type,
          eventDate: _eventDate,
          createdAt: DateTime.now(),
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Entry updated' : 'Entry added')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, d MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Entry' : 'Add Entry'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title is required';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EntryType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final t in EntryType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Row(
                      children: [
                        Icon(t.icon, size: 20, color: t.color),
                        const SizedBox(width: 12),
                        Text(t.label),
                      ],
                    ),
                  ),
              ],
              onChanged: (t) {
                if (t != null) setState(() => _type = t);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contentCtrl,
              maxLines: 6,
              minLines: 4,
              decoration: const InputDecoration(
                labelText: 'Content',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Content is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: _type == EntryType.importantDate
                      ? 'Date (required)'
                      : 'Date (optional)',
                  border: const OutlineInputBorder(),
                  errorText: _dateMissing
                      ? 'Please pick a date for an important date'
                      : null,
                  prefixIcon: const Icon(Icons.event),
                  suffixIcon: _eventDate == null
                      ? null
                      : IconButton(
                          tooltip: 'Clear date',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _eventDate = null),
                        ),
                ),
                child: Text(
                  _eventDate == null
                      ? 'Tap to choose a date'
                      : dateFormat.format(_eventDate!),
                ),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(_isEditing ? 'Save changes' : 'Add entry'),
            ),
          ],
        ),
      ),
    );
  }
}