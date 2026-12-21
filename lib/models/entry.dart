import 'entry_type.dart';

class Entry {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final EntryType type;
  final DateTime? eventDate;
  final DateTime createdAt;
  final bool isBookmarked;
  final String? attachmentPath;

  const Entry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    this.eventDate,
    required this.createdAt,
    this.isBookmarked = false,
    this.attachmentPath,
  });

  Entry copyWith({
    String? title,
    String? content,
    EntryType? type,
    DateTime? eventDate,
    bool clearEventDate = false,
    bool? isBookmarked,
    String? attachmentPath,
    bool clearAttachment = false,
  }) {
    return Entry(
      id: id,
      courseId: courseId,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      eventDate: clearEventDate ? null : (eventDate ?? this.eventDate),
      createdAt: createdAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      attachmentPath:
          clearAttachment ? null : (attachmentPath ?? this.attachmentPath),
    );
  }

  factory Entry.fromJson(Map<String, dynamic> json) => Entry(
        id: json['id'] as String,
        courseId: json['course_id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        type: EntryType.values.byName(json['category'] as String),
        eventDate: json['event_date'] != null
            ? DateTime.parse(json['event_date'] as String)
            : null,
        createdAt: DateTime.parse(json['created_at'] as String),
        isBookmarked: (json['is_bookmarked'] ?? false) as bool,
        attachmentPath: json['attachment_path'] as String?,
      );

  Map<String, dynamic> toInsertJson() => {
        'course_id': courseId,
        'title': title,
        'content': content,
        'category': type.name,
        'event_date': eventDate?.toIso8601String(),
        'is_bookmarked': isBookmarked,
        'attachment_path': attachmentPath,
      };
}