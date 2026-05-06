// lib/attendance_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:student_info/attendance_model.dart';
import 'package:student_info/student_model.dart';
import 'package:student_info/student_provider.dart';
import 'package:student_info/mark_attendance_screen.dart';

class AttendanceScreen extends StatefulWidget {
  final Student? student; // nullable — tests construct AttendanceScreen()

  const AttendanceScreen({Key? key, this.student}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Future<List<Attendance>> _attendanceFuture;
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    if (widget.student == null) {
      _attendanceFuture = Future.value([]);
      _statsFuture = Future.value(
          {'total': 0, 'present': 0, 'absent': 0, 'percentage': 0.0});
    } else {
      final provider = context.read<StudentProvider>();
      _attendanceFuture =
          provider.getStudentAttendance(widget.student!.id!);
      _statsFuture = _calculateStats();
    }
    setState(() {});
  }

  Future<Map<String, dynamic>> _calculateStats() async {
    final provider = context.read<StudentProvider>();
    final attendance =
    await provider.getStudentAttendance(widget.student!.id!);

    int total = attendance.length;
    int present = attendance.where((a) => a.isPresent).length;
    int absent = total - present;
    double percentage = total == 0 ? 0.0 : (present / total) * 100;

    return {
      'total': total,
      'present': present,
      'absent': absent,
      'percentage': percentage,
    };
  }

  void _deleteAttendance(int attendanceId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attendance'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await context
                  .read<StudentProvider>()
                  .deleteAttendance(attendanceId);
              Navigator.pop(context);
              _loadData();
            },
            child:
            const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Color _getPercentageColor(double percentage) {
    if (percentage >= 75) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.student != null
              ? '${widget.student!.name} - Attendance'
              : 'Attendance',
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Stats card
          FutureBuilder<Map<String, dynamic>>(
            future: _statsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                );
              }
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No attendance data'),
                );
              }

              final stats = snapshot.data!;
              final percentage = stats['percentage'] as double;
              final total = stats['total'] as int;
              final present = stats['present'] as int;
              final absent = stats['absent'] as int;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Text('Attendance',
                                        style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12)),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${percentage.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color:
                                        _getPercentageColor(percentage),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _getPercentageColor(percentage),
                                      width: 8,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Text('$present/$total',
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight:
                                                FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        const Text('Days',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: percentage / 100,
                                minHeight: 10,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    _getPercentageColor(percentage)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(
                              icon: Icons.check_circle,
                              label: 'Present',
                              value: '$present',
                              color: Colors.green),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatBox(
                              icon: Icons.cancel,
                              label: 'Absent',
                              value: '$absent',
                              color: Colors.red),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatBox(
                              icon: Icons.calendar_month,
                              label: 'Total',
                              value: '$total',
                              color: Colors.blue),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Records list
          Expanded(
            child: FutureBuilder<List<Attendance>>(
              future: _attendanceFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_available,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No attendance records',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 16)),
                      ],
                    ),
                  );
                }

                final attendance = snapshot.data!;
                return ListView.builder(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: attendance.length,
                  itemBuilder: (context, index) {
                    final record = attendance[index];
                    final dateFormat = DateFormat('MMM dd, yyyy');
                    final dayFormat = DateFormat('EEEE');

                    return Dismissible(
                      key: Key(record.id.toString()),
                      onDismissed: (direction) {
                        _deleteAttendance(record.id!);
                      },
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child:
                        const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: record.isPresent
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                child: Icon(
                                  record.isPresent
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(dateFormat.format(record.date),
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(dayFormat.format(record.date),
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600])),
                                    if (record.remarks != null &&
                                        record.remarks!.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        'Note: ${record.remarks}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.orange[700],
                                            fontStyle: FontStyle.italic),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: record.isPresent
                                      ? Colors.green[100]
                                      : Colors.red[100],
                                  borderRadius:
                                  BorderRadius.circular(20),
                                ),
                                child: Text(
                                  record.isPresent ? 'Present' : 'Absent',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: record.isPresent
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.student != null
          ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MarkAttendanceScreen(student: widget.student!),
            ),
          ).then((_) => _loadData());
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      )
          : null,
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style:
                TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}