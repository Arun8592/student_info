// lib/screens/student_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:student_info/student_model.dart';
import 'package:student_info/student_provider.dart';
import 'package:student_info/attendance_model.dart';
import 'package:student_info/grades_model.dart';
import 'package:student_info/add_grade_screen.dart';
import 'package:student_info/mark_attendance_screen.dart';
import 'attendance_screen.dart';
import 'grades_screen.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;

  const StudentDetailScreen({
    Key? key,
    required this.student,
  }) : super(key: key);

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late Future<List<Grade>> _gradesFuture;
  late Future<List<Attendance>> _attendanceFuture;
  late Future<double> _attendancePercentageFuture;
  late Future<double> _averageMarksFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final provider = context.read<StudentProvider>();
    _gradesFuture = provider.getStudentGrades(widget.student.id!);
    _attendanceFuture = provider.getStudentAttendance(widget.student.id!);
    _attendancePercentageFuture =
        provider.getStudentAttendancePercentage(widget.student.id!);
    _averageMarksFuture = provider.getStudentAverageMarks(widget.student.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStudentInfoCard(),
            const SizedBox(height: 24),
            _buildStatisticsSection(),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              GradesScreen(student: widget.student),
                        ),
                      ).then((_) => setState(() => _loadData()));
                    },
                    icon: const Icon(Icons.grade),
                    label: const Text('Grades'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AttendanceScreen(student: widget.student),
                        ),
                      ).then((_) => setState(() => _loadData()));
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Attendance'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            _buildGradesSection(),
            const SizedBox(height: 24),
            _buildAttendanceSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.blue,
                  child: Text(
                    widget.student.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.student.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Roll: ${widget.student.rollNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _buildInfoRow('Class', widget.student.className),
            _buildInfoRow('Email', widget.student.email),
            _buildInfoRow('Phone', widget.student.phone),
            _buildInfoRow('Address', widget.student.address),
            _buildInfoRow(
              'Enrollment Date',
              DateFormat('dd/MM/yyyy').format(widget.student.enrollmentDate),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FutureBuilder<double>(
                future: _averageMarksFuture,
                builder: (context, snapshot) {
                  String avgMarks =
                      snapshot.data?.toStringAsFixed(2) ?? '0.0';
                  return _buildStatCard(
                    'Average Marks',
                    avgMarks,
                    Colors.blue,
                    Icons.grade,
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FutureBuilder<double>(
                future: _attendancePercentageFuture,
                builder: (context, snapshot) {
                  String attendance =
                      snapshot.data?.toStringAsFixed(1) ?? '0.0';
                  return _buildStatCard(
                    'Attendance',
                    '$attendance%',
                    Colors.green,
                    Icons.check_circle,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      Color color,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Grades',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GradesScreen(student: widget.student),
                  ),
                ).then((_) => setState(() => _loadData()));
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Grade>>(
          future: _gradesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.data == null || snapshot.data!.isEmpty) {
              return _buildEmptyCard('No grades recorded');
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount:
              snapshot.data!.length > 3 ? 3 : snapshot.data!.length,
              itemBuilder: (context, index) {
                return _buildGradeCard(snapshot.data![index]);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildGradeCard(Grade grade) {
    Color gradeColor = _getGradeColor(grade.getGrade());
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: gradeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              grade.getGrade(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: gradeColor,
              ),
            ),
          ),
        ),
        title: Text(grade.subject),
        subtitle: Text(
          '${grade.marks}/${grade.totalMarks} (${grade.getPercentage().toStringAsFixed(1)}%)',
        ),
        trailing: Text(grade.semester, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _buildAttendanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Attendance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AttendanceScreen(student: widget.student),
                  ),
                ).then((_) => setState(() => _loadData()));
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Attendance>>(
          future: _attendanceFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.data == null || snapshot.data!.isEmpty) {
              return _buildEmptyCard('No attendance records');
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount:
              snapshot.data!.length > 5 ? 5 : snapshot.data!.length,
              itemBuilder: (context, index) {
                return _buildAttendanceCard(snapshot.data![index]);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(Attendance attendance) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: attendance.isPresent
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            attendance.isPresent ? Icons.check_circle : Icons.close,
            color: attendance.isPresent ? Colors.green : Colors.red,
          ),
        ),
        title: Text(DateFormat('EEE, dd MMM yyyy').format(attendance.date)),
        subtitle: Text(
          attendance.isPresent ? 'Present' : 'Absent',
          style: TextStyle(
            color: attendance.isPresent ? Colors.green : Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: attendance.remarks != null
            ? Text(attendance.remarks!, style: const TextStyle(fontSize: 12))
            : null,
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+':
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.blue;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}