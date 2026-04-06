class Subject {
  final String id;
  final String name;
  final int credits;
  final String grade; // e.g., 'A', 'B+', etc.
  final double gradePoints;

  Subject({
    required this.id,
    required this.name,
    required this.credits,
    required this.grade,
    required this.gradePoints,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'credits': credits,
      'grade': grade,
      'gradePoints': gradePoints,
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      credits: map['credits'] ?? 0,
      grade: map['grade'] ?? '',
      gradePoints: (map['gradePoints'] ?? 0.0).toDouble(),
    );
  }
}

class Semester {
  final String id;
  final String name; // e.g., 'Semester 1'
  final List<Subject> subjects;
  final double semesterGPA;

  Semester({
    required this.id,
    required this.name,
    required this.subjects,
    required this.semesterGPA,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subjects': subjects.map((x) => x.toMap()).toList(),
      'semesterGPA': semesterGPA,
    };
  }

  factory Semester.fromMap(Map<String, dynamic> map) {
    return Semester(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      subjects: List<Subject>.from(
        (map['subjects'] ?? []).map((x) => Subject.fromMap(x)),
      ),
      semesterGPA: (map['semesterGPA'] ?? 0.0).toDouble(),
    );
  }
}
