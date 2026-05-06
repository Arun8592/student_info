// lib/models/grade_model.dart

class Grade {
  final int? id;
  final int studentId;
  final String subject;
  final double marks;
  final double totalMarks;
  final String semester;
  final DateTime dateGiven;

  Grade({
    this.id,
    required this.studentId,
    required this.subject,
    required this.marks,
    required this.totalMarks,
    required this.semester,
    required this.dateGiven,
  });

  // Calculate percentage
  double getPercentage() {
    return (marks / totalMarks) * 100;
  }

  // Get grade letter
  String getGrade() {
    double percentage = getPercentage();
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }

  // Convert Grade to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'subject': subject,
      'marks': marks,
      'totalMarks': totalMarks,
      'semester': semester,
      'dateGiven': dateGiven.toIso8601String(),
    };
  }

  // Convert Map to Grade from database
  factory Grade.fromMap(Map<String, dynamic> map) {
    return Grade(
      id: map['id'],
      studentId: map['studentId'],
      subject: map['subject'],
      marks: map['marks'],
      totalMarks: map['totalMarks'],
      semester: map['semester'],
      dateGiven: DateTime.parse(map['dateGiven']),
    );
  }

  // Copy with method for updates
  Grade copyWith({
    int? id,
    int? studentId,
    String? subject,
    double? marks,
    double? totalMarks,
    String? semester,
    DateTime? dateGiven,
  }) {
    return Grade(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      subject: subject ?? this.subject,
      marks: marks ?? this.marks,
      totalMarks: totalMarks ?? this.totalMarks,
      semester: semester ?? this.semester,
      dateGiven: dateGiven ?? this.dateGiven,
    );
  }

  @override
  String toString() {
    return 'Grade(subject: $subject, marks: $marks, grade: ${getGrade()})';
  }
}