import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';

class CourseFormScreen extends StatefulWidget {
  final Course? course; 

  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  static const _colors = [
    0xFF3F51B5,
    0xFF009688,
    0xFFFF9800,
    0xFFE91E63,
    0xFF9C27B0,
    0xFF4CAF50,
    0xFF795548,
    0xFF607D8B,
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _instructorCtrl;
  late final TextEditingController _descCtrl;
  late int _colorValue;

  bool get _isEditing => widget.course != null;

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _codeCtrl = TextEditingController(text: c?.code ?? '');
    _instructorCtrl = TextEditingController(text: c?.instructor ?? '');
    _descCtrl = TextEditingController(text: c?.description ?? '');
    _colorValue = c?.colorValue ?? _colors.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _instructorCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _saving = true;

    final provider = context.read<CourseProvider>();

    try {
    if (_isEditing) {
      await provider.updateCourse(
        widget.course!.copyWith(
          name: _nameCtrl.text.trim(),
          code: _codeCtrl.text.trim(),
          instructor: _instructorCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          colorValue: _colorValue,
        ),
      );
    } else {
      await provider.addCourse(
        Course(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: _nameCtrl.text.trim(),
          code: _codeCtrl.text.trim(),
          instructor: _instructorCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          colorValue: _colorValue,
        ),
      );
    }
    } catch (_) {
      _saving = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the course.')),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Course updated' : 'Course added')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Course' : 'Add Course'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Course name',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final err = _required(v, 'Course name');
                if (err != null) return err;
                if (v!.trim().length < 3) {
                  return 'Name must be at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeCtrl,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Course code (e.g. COMP438)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _required(v, 'Course code'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _instructorCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Instructor',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _required(v, 'Instructor'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text('Color', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final value in _colors)
                  GestureDetector(
                    onTap: () => setState(() => _colorValue = value),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(value),
                      child: _colorValue == value
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(_isEditing ? 'Save changes' : 'Add course'),
            ),
          ],
        ),
      ),
    );
  }
}