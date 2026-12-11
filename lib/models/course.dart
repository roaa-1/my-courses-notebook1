class Course {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final String description;
  final int colorValue; 

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    this.description = '',
    required this.colorValue,
  });

  Course copyWith({
    String? name,
    String? code,
    String? instructor,
    String? description,
    int? colorValue,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      instructor: instructor ?? this.instructor,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        name: json['name'] as String,
        code: json['code'] as String,
        instructor: json['instructor'] as String,
        description: (json['description'] ?? '') as String,
        colorValue: json['color_value'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'instructor': instructor,
        'description': description,
        'color_value': colorValue,
      };
}