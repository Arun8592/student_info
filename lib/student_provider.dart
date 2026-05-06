// lib/providers/student_provider.dart

import 'package:flutter/material.dart';
import 'package:student_info/student_model.dart';
import 'package:student_info/attendance_model.dart';
import 'package:student_info/database_helper.dart';
import 'package:student_info/grades_model.dart';

class StudentProvider extends ChangeNotifier {
  List<Student> _students = [];
  List<Grade> _grades = [];
  List<Attendance> _attendanceRecords = [];

  // Getters
  List<Student> get students => _students;
  List<Grade> get grades => _grades;
  List<Attendance> get attendanceRecords => _attendanceRecords;

  // Initialize data from database
  Future<void> loadStudents() async {
    _students = await DatabaseHelper.getAllStudents();
    notifyListeners();
  }

  Future<void> loadGrades() async {
    _grades = await DatabaseHelper.getAllGrades();
    notifyListeners();
  }

  Future<void> loadAttendance() async {
    _attendanceRecords = await DatabaseHelper.getAllAttendance();
    notifyListeners();
  }

  // Student operations
  Future<bool> addStudent(Student student) async {
    try {
      int id = await DatabaseHelper.insertStudent(student);
      Student newStudent = student.copyWith(id: id);
      _students.add(newStudent);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding student: $e');
      return false;
    }
  }

  Future<bool> updateStudent(Student student) async {
    try {
      await DatabaseHelper.updateStudent(student);
      int index = _students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        _students[index] = student;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating student: $e');
      return false;
    }
  }

  Future<bool> deleteStudent(int id) async {
    try {
      await DatabaseHelper.deleteStudent(id);
      _students.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting student: $e');
      return false;
    }
  }

  // Grade operations
  Future<bool> addGrade(Grade grade) async {
    try {
      int id = await DatabaseHelper.insertGrade(grade);
      Grade newGrade = grade.copyWith(id: id);
      _grades.add(newGrade);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding grade: $e');
      return false;
    }
  }

  Future<bool> updateGrade(Grade grade) async {
    try {
      await DatabaseHelper.updateGrade(grade);
      int index = _grades.indexWhere((g) => g.id == grade.id);
      if (index != -1) {
        _grades[index] = grade;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating grade: $e');
      return false;
    }
  }

  Future<bool> deleteGrade(int id) async {
    try {
      await DatabaseHelper.deleteGrade(id);
      _grades.removeWhere((g) => g.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting grade: $e');
      return false;
    }
  }

  Future<List<Grade>> getStudentGrades(int studentId) async {
    return await DatabaseHelper.getGradesByStudentId(studentId);
  }

  Future<double> getStudentAverageMarks(int studentId) async {
    return await DatabaseHelper.getAverageMarks(studentId);
  }

  // Attendance operations
  Future<bool> addAttendance(Attendance attendance) async {
    try {
      int id = await DatabaseHelper.insertAttendance(attendance);
      Attendance newAttendance = attendance.copyWith(id: id);
      _attendanceRecords.add(newAttendance);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error adding attendance: $e');
      return false;
    }
  }

  Future<bool> updateAttendance(Attendance attendance) async {
    try {
      await DatabaseHelper.updateAttendance(attendance);
      int index = _attendanceRecords.indexWhere((a) => a.id == attendance.id);
      if (index != -1) {
        _attendanceRecords[index] = attendance;
        notifyListeners();
      }
      return true;
    } catch (e) {
      print('Error updating attendance: $e');
      return false;
    }
  }

  Future<bool> deleteAttendance(int id) async {
    try {
      await DatabaseHelper.deleteAttendance(id);
      _attendanceRecords.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting attendance: $e');
      return false;
    }
  }

  Future<List<Attendance>> getStudentAttendance(int studentId) async {
    return await DatabaseHelper.getAttendanceByStudentId(studentId);
  }

  Future<double> getStudentAttendancePercentage(int studentId) async {
    return await DatabaseHelper.getAttendancePercentage(studentId);
  }
}