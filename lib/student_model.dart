// lib/models/student_model.dart

class Student {
  final int? id;
  final String rollNumber;
  final String name;
  final String email;
  final String phone;
  final String className;
  final String address;
  final DateTime enrollmentDate;

  Student({
    this.id,
    required this.rollNumber,
    required this.name,
    required this.email,
    required this.phone,
    required this.className,
    required this.address,
    required this.enrollmentDate,
  });

  // Convert Student to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rollNumber': rollNumber,
      'name': name,
      'email': email,
      'phone': phone,
      'className': className,
      'address': address,
      'enrollmentDate': enrollmentDate.toIso8601String(),
    };
  }

  // Convert Map to Student from database
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      rollNumber: map['rollNumber'],
      name: map['name'],
      email: map['email'],
      phone: map['phone'],
      className: map['className'],
      address: map['address'],
      enrollmentDate: DateTime.parse(map['enrollmentDate']),
    );
  }

  // Copy with method for updates
  Student copyWith({
    int? id,
    String? rollNumber,
    String? name,
    String? email,
    String? phone,
    String? className,
    String? address,
    DateTime? enrollmentDate,
  }) {
    return Student(
      id: id ?? this.id,
      rollNumber: rollNumber ?? this.rollNumber,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      className: className ?? this.className,
      address: address ?? this.address,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
    );
  }

  @override
  String toString() {
    return 'Student(id: $id, name: $name, rollNumber: $rollNumber, className: $className)';
  }
}