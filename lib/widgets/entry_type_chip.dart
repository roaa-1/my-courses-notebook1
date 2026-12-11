import 'package:material_ui/material_ui.dart';
import '../models/entry_type.dart';

extension EntryTypeUi on EntryType {
  IconData get icon {
    switch (this) {
      case EntryType.lectureNote:
        return Icons.notes;
      case EntryType.importantDate:
        return Icons.event;
      case EntryType.announcement:
        return Icons.campaign;
      case EntryType.resource:
        return Icons.link;
      case EntryType.generalNote:
        return Icons.sticky_note_2;
    }
  }

  Color get color {
    switch (this) {
      case EntryType.lectureNote:
        return Colors.blue;
      case EntryType.importantDate:
        return Colors.red;
      case EntryType.announcement:
        return Colors.orange;
      case EntryType.resource:
        return Colors.green;
      case EntryType.generalNote:
        return Colors.blueGrey;
    }
  }
}

class EntryTypeChip extends StatelessWidget {
  final EntryType type;

  const EntryTypeChip({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: type.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(type.icon, size: 14, color: type.color),
          const SizedBox(width: 4),
          Text(
            type.label,
            style: TextStyle(
              fontSize: 12,
              color: type.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}