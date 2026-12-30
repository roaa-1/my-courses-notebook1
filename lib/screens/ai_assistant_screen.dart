import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/course_provider.dart';
import '../providers/entry_provider.dart';
import 'entry_details_screen.dart';

class _Message {
  final String text;
  final bool fromUser;
  final List<String> sources;

  const _Message(this.text, {required this.fromUser, this.sources = const []});
}

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [];
  bool _thinking = false;
  String? _courseId; // null = all courses

  static const _suggestions = [
    'Summarize my notes',
    'What is due this week?',
    'Explain a topic from my course',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _thinking) return;

    setState(() {
      _messages.add(_Message(text, fromUser: true));
      _thinking = true;
    });
    _ctrl.clear();
    _scrollToEnd();

    try {
      final response = await Supabase.instance.client.functions.invoke(
        'ai-assistant',
        body: {
          'mode': 'ask',
          'question': text,
          if (_courseId != null &&
              context.read<CourseProvider>().getById(_courseId!) != null)
            'courseId': _courseId,
        },
      );

      if (!mounted) return;

      final data = response.data;
      String replyText = 'تعذّر الحصول على إجابة.';

      if (data is Map && data['answer'] != null) {
        replyText = data['answer'].toString();
      } else if (data is Map && data['error'] != null) {
        replyText = 'خطأ من المساعد: ${data['error']}';
      }

      setState(() {
        _messages.add(_Message(
          replyText,
          fromUser: false,
          sources: data is Map && data['source_ids'] is List
              ? (data['source_ids'] as List)
                  .map((e) => e.toString())
                  .toSet()
                  .toList()
              : const [],
        ));
        _thinking = false;
      });
    } on FunctionException catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(_Message(
          'حدث خطأ أثناء الاتصال بالخادم (${e.status}): ${e.details ?? e.reasonPhrase ?? 'خطأ غير معروف'}',
          fromUser: false,
        ));
        _thinking = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(_Message(
          'حدث خطأ غير متوقع: $e',
          fromUser: false,
        ));
        _thinking = false;
      });
    }

    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final courses = context.watch<CourseProvider>().courses;
    final selected = courses.any((c) => c.id == _courseId) ? _courseId : null;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Assistant')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String?>(
              isExpanded: true,
              value: selected,
              items: [
                const DropdownMenuItem<String?>(
                    value: null, child: Text('All courses')),
                for (final c in courses)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _courseId = v),
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome,
                              size: 56, color: scheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            'Ask me about your courses',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final s in _suggestions)
                                ActionChip(
                                  label: Text(s),
                                  onPressed: () => _send(s),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_thinking ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length) {
                        return const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }
                      final m = _messages[i];
                      return Align(
                        alignment: m.fromUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          decoration: BoxDecoration(
                            color: m.fromUser
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                textDirection:
                                    RegExp(r'[\u0600-\u06FF]').hasMatch(m.text)
                                        ? TextDirection.rtl
                                        : TextDirection.ltr,
                              ),
                              for (final id in m.sources)
                                if (context.read<EntryProvider>().getById(id) !=
                                    null)
                                  ActionChip(
                                    avatar: const Icon(
                                        Icons.description_outlined,
                                        size: 18),
                                    label: Text(context
                                        .read<EntryProvider>()
                                        .getById(id)!
                                        .title),
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EntryDetailsScreen(entryId: id),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    onPressed: _thinking ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}