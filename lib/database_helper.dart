// lib/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:student_info/student_model.dart';
import 'package:student_info/attendance_model.dart';
import 'package:student_info/grades_model.dart';


class DatabaseHelper {
  // Table names
  static const String tableStudents = 'students';
  static const String tableGrades = 'grades';
  static const String tableAttendance = 'attendance';

  // Column names - Students table
  static const String columnId = 'id';
  static const String columnRollNumber = 'rollNumber';
  static const String columnName = 'name';
  static const String columnEmail = 'email';
  static const String columnPhone = 'phone';
  static const String columnClassName = 'className';
  static const String columnAddress = 'address';
  static const String columnEnrollmentDate = 'enrollmentDate';

  // Column names - Grades table
  static const String columnStudentId = 'studentId';
  static const String columnSubject = 'subject';
  static const String columnMarks = 'marks';
  static const String columnTotalMarks = 'totalMarks';
  static const String columnSemester = 'semester';
  static const String columnDateGiven = 'dateGiven';

  // Column names - Attendance table
  static const String columnIsPresent = 'isPresent';
  static const String columnDate = 'date';
  static const String columnRemarks = 'remarks';

  static Database? _database;

  // Singleton pattern - ensures only one database instance
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  static Future<Database> _initDatabase() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'student_management.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  // Create all tables
  static Future<void> _createDatabase(Database db, int version) async {
    // Create Students table
    await db.execute('''
      CREATE TABLE $tableStudents(
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnRollNumber TEXT NOT NULL UNIQUE,
        $columnName TEXT NOT NULL,
        $columnEmail TEXT NOT NULL,
        $columnPhone TEXT NOT NULL,
        $columnClassName TEXT NOT NULL,
        $columnAddress TEXT NOT NULL,
        $columnEnrollmentDate TEXT NOT NULL
      )
    ''');

    // Create Grades table
    await db.execute('''
      CREATE TABLE $tableGrades(
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnStudentId INTEGER NOT NULL,
        $columnSubject TEXT NOT NULL,
        $columnMarks REAL NOT NULL,
        $columnTotalMarks REAL NOT NULL,
        $columnSemester TEXT NOT NULL,
        $columnDateGiven TEXT NOT NULL,
        FOREIGN KEY($columnStudentId) REFERENCES $tableStudents($columnId) ON DELETE CASCADE
      )
    ''');

    // Create Attendance table
    await db.execute('''
      CREATE TABLE $tableAttendance(
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnStudentId INTEGER NOT NULL,
        $columnIsPresent INTEGER NOT NULL,
        $columnDate TEXT NOT NULL,
        $columnRemarks TEXT,
        FOREIGN KEY($columnStudentId) REFERENCES $tableStudents($columnId) ON DELETE CASCADE
      )
    ''');

    print('Database created successfully');
  }

  // ==================== STUDENT OPERATIONS ====================

  // Insert a new student
  static Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(tableStudents, student.toMap());
  }

  // Get all students
  static Future<List<Student>> getAllStudents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableStudents);

    if (maps.isEmpty) {
      return [];
    }

    return List.generate(maps.length, (index) {
      return Student.fromMap(maps[index]);
    });
  }

  // Get student by ID
  static Future<Student?> getStudentById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableStudents,
      where: '$columnId = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  // Update student
  static Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      tableStudents,
      student.toMap(),
      where: '$columnId = ?',
      whereArgs: [student.id],
    );
  }

  // Delete student
  static Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      tableStudents,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // Search student by roll number
  static Future<Student?> getStudentByRollNumber(String rollNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableStudents,
      where: '$columnRollNumber = ?',
      whereArgs: [rollNumber],
    );

    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  // Get students by class
  static Future<List<Student>> getStudentsByClass(String className) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableStudents,
      where: '$columnClassName = ?',
      whereArgs: [className],
    );

    return List.generate(maps.length, (index) {
      return Student.fromMap(maps[index]);
    });
  }

  // ==================== GRADE OPERATIONS ====================

  // Insert a new grade
  static Future<int> insertGrade(Grade grade) async {
    final db = await database;
    return await db.insert(tableGrades, grade.toMap());
  }

  // Get all grades
  static Future<List<Grade>> getAllGrades() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableGrades);

    if (maps.isEmpty) {
      return [];
    }

    return List.generate(maps.length, (index) {
      return Grade.fromMap(maps[index]);
    });
  }

  // Get grades by student ID
  static Future<List<Grade>> getGradesByStudentId(int studentId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableGrades,
      where: '$columnStudentId = ?',
      whereArgs: [studentId],
    );

    return List.generate(maps.length, (index) {
      return Grade.fromMap(maps[index]);
    });
  }

  // Get grades by student ID and semester
  static Future<List<Grade>> getGradesByStudentAndSemester(
      int studentId,
      String semester,
      ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableGrades,
      where: '$columnStudentId = ? AND $columnSemester = ?',
      whereArgs: [studentId, semester],
    );

    return List.generate(maps.length, (index) {
      return Grade.fromMap(maps[index]);
    });
  }

  // Update grade
  static Future<int> updateGrade(Grade grade) async {
    final db = await database;
    return await db.update(
      tableGrades,
      grade.toMap(),
      where: '$columnId = ?',
      whereArgs: [grade.id],
    );
  }

  // Delete grade
  static Future<int> deleteGrade(int id) async {
    final db = await database;
    return await db.delete(
      tableGrades,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // Get average marks for a student
  static Future<double> getAverageMarks(int studentId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT AVG(marks) as average FROM $tableGrades WHERE $columnStudentId = ?',
      [studentId],
    );

    if (result.isNotEmpty && result.first['average'] != null) {
      return result.first['average'] as double;
    }
    return 0.0;
  }

  // ==================== ATTENDANCE OPERATIONS ====================

  // Insert attendance record
  static Future<int> insertAttendance(Attendance attendance) async {
    final db = await database;
    return await db.insert(tableAttendance, attendance.toMap());
  }

  // Get all attendance records
  static Future<List<Attendance>> getAllAttendance() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableAttendance);

    if (maps.isEmpty) {
      return [];
    }

    return List.generate(maps.length, (index) {
      return Attendance.fromMap(maps[index]);
    });
  }

  // Get attendance by student ID
  static Future<List<Attendance>> getAttendanceByStudentId(int studentId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableAttendance,
      where: '$columnStudentId = ?',
      whereArgs: [studentId],
      orderBy: '$columnDate DESC',
    );

    return List.generate(maps.length, (index) {
      return Attendance.fromMap(maps[index]);
    });
  }

  // Get attendance by date range
  static Future<List<Attendance>> getAttendanceByDateRange(
      int studentId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableAttendance,
      where: '$columnStudentId = ? AND $columnDate BETWEEN ? AND ?',
      whereArgs: [
        studentId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: '$columnDate DESC',
    );

    return List.generate(maps.length, (index) {
      return Attendance.fromMap(maps[index]);
    });
  }

  // Update attendance record
  static Future<int> updateAttendance(Attendance attendance) async {
    final db = await database;
    return await db.update(
      tableAttendance,
      attendance.toMap(),
      where: '$columnId = ?',
      whereArgs: [attendance.id],
    );
  }

  // Delete attendance record
  static Future<int> deleteAttendance(int id) async {
    final db = await database;
    return await db.delete(
      tableAttendance,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // Get attendance percentage for a student
  static Future<double> getAttendancePercentage(int studentId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total, SUM(CASE WHEN $columnIsPresent = 1 THEN 1 ELSE 0 END) as present FROM $tableAttendance WHERE $columnStudentId = ?',
      [studentId],
    );

    if (result.isNotEmpty) {
      int total = result.first['total'] as int? ?? 0;
      int present = result.first['present'] as int? ?? 0;

      if (total == 0) return 0.0;
      return (present / total) * 100;
    }
    return 0.0;
  }

  // ==================== DATABASE UTILITIES ====================

  // Delete entire database (useful for testing)
  static Future<void> deleteDatabase() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'student_management.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  // Close database
  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}