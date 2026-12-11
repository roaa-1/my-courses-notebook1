enum EntryType {
  lectureNote('Lecture Note'),
  importantDate('Important Date'),
  announcement('Announcement'),
  resource('Resource'),
  generalNote('General Note');

  final String label;
  const EntryType(this.label);
}