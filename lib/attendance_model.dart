// lib/models/attendance_model.dart

class Attendance {
  final int? id;
  final int studentId;
  final bool isPresent;
  final DateTime date;
  final String? remarks;

  Attendance({
    this.id,
    required this.studentId,
    required this.isPresent,
    required this.date,
    this.remarks,
  });

  // Convert Attendance to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'isPresent': isPresent ? 1 : 0,
      'date': date.toIso8601String(),
      'remarks': remarks,
    };
  }

  // Convert Map to Attendance from database
  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'],
      studentId: map['studentId'],
      isPresent: map['isPresent'] == 1,
      date: DateTime.parse(map['date']),
      remarks: map['remarks'],
    );
  }

  // Copy with method for updates
  Attendance copyWith({
    int? id,
    int? studentId,
    bool? isPresent,
    DateTime? date,
    String? remarks,
  }) {
    return Attendance(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      isPresent: isPresent ?? this.isPresent,
      date: date ?? this.date,
      remarks: remarks ?? this.remarks,
    );
  }

  @override
  String toString() {
    return 'Attendance(studentId: $studentId, isPresent: $isPresent, date: $date)';
  }
}