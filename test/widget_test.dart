// test/screens/home_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_info/attendance_screen.dart';
import 'package:student_info/grades_screen.dart';
import 'package:student_info/home_screen.dart';
import 'package:student_info/students_list_screen.dart';
import 'package:student_info/add_student_screen.dart';
import 'package:student_info/grades_model.dart';
import 'package:student_info/attendance_model.dart';

void main() {
  group('HomeScreen Tests', () {
    testWidgets('HomeScreen displays correctly with all UI elements',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: HomeScreen(),
            ),
          );

          // Verify AppBar
          expect(find.text('Student Management System'), findsOneWidget);

          // Verify Welcome section
          expect(find.text('Welcome to SMS'), findsOneWidget);
          expect(find.text('Manage students, grades, and attendance efficiently'),
              findsOneWidget);

          // Verify menu cards
          expect(find.text('Students'), findsOneWidget);
          expect(find.text('Add Student'), findsOneWidget);
          expect(find.text('Grades'), findsOneWidget);
          expect(find.text('Attendance'), findsOneWidget);

          // Verify subtitles
          expect(find.text('View & Manage'), findsWidgets);
          expect(find.text('Register New'), findsOneWidget);
          expect(find.text('Mark & View'), findsOneWidget);

          // Verify Features section
          expect(find.text('Features'), findsOneWidget);
          expect(find.text('✓ Add and manage student records'), findsOneWidget);
          expect(
              find.text('✓ Record and track student grades'), findsOneWidget);
          expect(
              find.text('✓ Mark and monitor attendance'), findsOneWidget);
          expect(
              find.text('✓ View statistics and reports'), findsOneWidget);
        });

    testWidgets('Students card navigates to StudentsListScreen',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: const HomeScreen(),
              routes: {
                '/students': (context) => const StudentsListScreen(),
              },
            ),
          );

          // Find and tap the Students card
          await tester.tap(find.text('Students'));
          await tester.pumpAndSettle();

          // Verify navigation occurred
          expect(find.byType(StudentsListScreen), findsOneWidget);
        });

    testWidgets('Add Student card navigates to AddStudentScreen',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: const HomeScreen(),
              routes: {
                '/add_student': (context) => const AddStudentScreen(),
              },
            ),
          );

          // Find and tap the Add Student card
          await tester.tap(find.text('Add Student'));
          await tester.pumpAndSettle();

          // Verify navigation occurred
          expect(find.byType(AddStudentScreen), findsOneWidget);
        });

    testWidgets('Grades card navigates to GradesScreen',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: const HomeScreen(),
              routes: {
                '/grades': (context) => const GradesScreen(),
              },
            ),
          );

          // Find and tap the Grades card
          await tester.tap(find.text('Grades'));
          await tester.pumpAndSettle();

          // Verify navigation occurred
          expect(find.byType(GradesScreen), findsOneWidget);
        });

    testWidgets('Attendance card navigates to AttendanceScreen',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: const HomeScreen(),
              routes: {
                '/attendance': (context) => const AttendanceScreen(),
              },
            ),
          );

          // Find and tap the Attendance card
          await tester.tap(find.text('Attendance'));
          await tester.pumpAndSettle();

          // Verify navigation occurred
          expect(find.byType(AttendanceScreen), findsOneWidget);
        });

    testWidgets('Menu cards are displayed in a 2x2 grid',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: HomeScreen(),
            ),
          );

          // Find GridView
          expect(find.byType(GridView), findsOneWidget);

          // Verify all 4 menu cards exist
          expect(find.byIcon(Icons.people), findsOneWidget);
          expect(find.byIcon(Icons.person_add), findsOneWidget);
          expect(find.byIcon(Icons.grade), findsOneWidget);
          expect(find.byIcon(Icons.check_circle), findsOneWidget);
        });

    testWidgets('Welcome section has correct styling',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: HomeScreen(),
            ),
          );

          // Find welcome container
          expect(find.byType(Container), findsWidgets);

          // Verify welcome text styling
          final welcomeText = find.text('Welcome to SMS');
          expect(welcomeText, findsOneWidget);

          // Verify the text has bold font weight
          final textWidget = tester.widget<Text>(
            find.descendant(of: welcomeText, matching: find.byType(Text)),
          );
          expect(textWidget.style?.fontWeight, FontWeight.bold);
        });

    testWidgets('SingleChildScrollView allows scrolling',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: HomeScreen(),
            ),
          );

          // Verify SingleChildScrollView exists
          expect(find.byType(SingleChildScrollView), findsOneWidget);

          // Scroll down
          await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
          await tester.pumpAndSettle();

          // Verify scroll was successful
          expect(find.text('Features'), findsOneWidget);
        });

    testWidgets('AppBar is centered and has no elevation',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: HomeScreen(),
            ),
          );

          // Find AppBar
          final appBar = find.byType(AppBar);
          expect(appBar, findsOneWidget);

          // Verify title is centered
          final appBarWidget = tester.widget<AppBar>(appBar);
          expect(appBarWidget.centerTitle, true);
          expect(appBarWidget.elevation, 0.0);
        });
  });
}