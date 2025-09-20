import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
import '../models/timetable.dart';
import '../models/teacher.dart';
import '../models/course.dart';
import '../models/room.dart';
import '../models/timeslot.dart';

class ExportService {
  Future<String> exportToPdf({
    required Timetable timetable,
    required List<Teacher> teachers,
    required List<Course> courses,
    required List<Room> rooms,
  }) async {
    final pdf = pw.Document();
    
    // Add title page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'University Timetable',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Generated on ${DateTime.now().toString().substring(0, 16)}',
                  style: const pw.TextStyle(
                    fontSize: 16,
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Container(
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Summary',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildPdfSummaryItem('Teachers', teachers.length.toString()),
                          _buildPdfSummaryItem('Courses', courses.length.toString()),
                          _buildPdfSummaryItem('Rooms', rooms.length.toString()),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildPdfSummaryItem('Classes', timetable.timeSlots.length.toString()),
                          _buildPdfSummaryItem('Conflicts', timetable.getConflicts().length.toString()),
                          _buildPdfSummaryItem('Fitness', '${timetable.fitness.toStringAsFixed(1)}/100'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    
    // Add timetable pages for each day
    for (int day = 0; day < 5; day++) {
      final daySlots = timetable.getTimeSlotsForDay(day);
      
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'Timetable for ${TimeSlot.dayNames[day]}',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Expanded(
                  child: pw.Table(
                    border: pw.TableBorder.all(),
                    columnWidths: {
                      0: const pw.FixedColumnWidth(80),
                      for (int i = 1; i <= rooms.length; i++)
                        i: const pw.FlexColumnWidth(),
                    },
                    children: [
                      // Header row with room names
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(
                          color: PdfColors.grey200,
                        ),
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              'Time',
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          ...rooms.map((room) => pw.Padding(
                                padding: const pw.EdgeInsets.all(8),
                                child: pw.Text(
                                  room.name,
                                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                                  textAlign: pw.TextAlign.center,
                                ),
                              )),
                        ],
                      ),
                      
                      // Time slots
                      for (int period = 0; period < 8; period++)
                        pw.TableRow(
                          children: [
                            // Time label
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                TimeSlot.periodTimes[period],
                                textAlign: pw.TextAlign.center,
                              ),
                            ),
                            
                            // Room cells
                            ...rooms.map((room) {
                              final slot = daySlots.firstWhere(
                                (slot) => slot.period == period && slot.roomId == room.id,
                                orElse: () => TimeSlot(
                                  id: '',
                                  day: -1,
                                  period: -1,
                                  courseId: '',
                                  teacherId: '',
                                  roomId: '',
                                ),
                              );
                              
                              if (slot.day == -1) {
                                return pw.Container(
                                  padding: const pw.EdgeInsets.all(8),
                                  height: 60,
                                );
                              }
                              
                              final course = courses.firstWhere((c) => c.id == slot.courseId);
                              final teacher = teachers.firstWhere((t) => t.id == slot.teacherId);
                              
                              return pw.Container(
                                padding: const pw.EdgeInsets.all(8),
                                height: 60,
                                child: pw.Column(
                                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                                  children: [
                                    pw.Text(
                                      course.name,
                                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                                    ),
                                    pw.SizedBox(height: 4),
                                    pw.Text(course.code),
                                    pw.SizedBox(height: 4),
                                    pw.Text(teacher.name),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    }
    
    // Add teacher schedules
    for (final teacher in teachers) {
      final teacherSlots = timetable.getTimeSlotsForTeacher(teacher.id);
      
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    'Schedule for ${teacher.name}',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('Department: ${teacher.department}'),
                pw.Text('Email: ${teacher.email}'),
                pw.Text('Subjects: ${teacher.subjects.join(", ")}'),
                pw.SizedBox(height: 20),
                pw.Table(
                  border: pw.TableBorder.all(),
                  columnWidths: {
                    0: const pw.FixedColumnWidth(80),
                    for (int i = 1; i <= 5; i++)
                      i: const pw.FlexColumnWidth(),
                  },
                  children: [
                    // Header row with day names
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Time',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        ...TimeSlot.dayNames.map((day) => pw.Padding(
                              padding: const pw.EdgeInsets.all(8),
                              child: pw.Text(
                                day,
                                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                                textAlign: pw.TextAlign.center,
                              ),
                            )),
                      ],
                    ),
                    
                    // Time slots
                    for (int period = 0; period < 8; period++)
                      pw.TableRow(
                        children: [
                          // Time label
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8),
                            child: pw.Text(
                              TimeSlot.periodTimes[period],
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          
                          // Day cells
                          ...List.generate(5, (day) {
                            final slot = teacherSlots.firstWhere(
                              (slot) => slot.day == day && slot.period == period,
                              orElse: () => TimeSlot(
                                id: '',
                                day: -1,
                                period: -1,
                                courseId: '',
                                teacherId: '',
                                roomId: '',
                              ),
                            );
                            
                            if (slot.day == -1) {
                              return pw.Container(
                                padding: const pw.EdgeInsets.all(8),
                                height: 50,
                              );
                            }
                            
                            final course = courses.firstWhere((c) => c.id == slot.courseId);
                            final room = rooms.firstWhere((r) => r.id == slot.roomId);
                            
                            return pw.Container(
                              padding: const pw.EdgeInsets.all(8),
                              height: 50,
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(
                                    course.name,
                                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                                  ),
                                  pw.SizedBox(height: 4),
                                  pw.Text(room.name),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }
    
    // Save the PDF
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/timetable.pdf');
    await file.writeAsBytes(await pdf.save());
    
    return file.path;
  }

  pw.Widget _buildPdfSummaryItem(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      width: 100,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(label),
        ],
      ),
    );
  }

  Future<String> exportToExcel({
    required Timetable timetable,
    required List<Teacher> teachers,
    required List<Course> courses,
    required List<Room> rooms,
  }) async {
    final excel = Excel.createExcel();
    
    // Remove the default sheet
    excel.delete('Sheet1');
    
    // Create summary sheet
    final summarySheet = excel['Summary'];
    
    // Add title
    summarySheet.cell(CellIndex.indexByString('A1')).value = 'University Timetable' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('A2')).value = 'Generated on ${DateTime.now().toString().substring(0, 16)}' as CellValue?;
    
    // Add summary data
    summarySheet.cell(CellIndex.indexByString('A4')).value = 'Teachers' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B4')).value = teachers.length as CellValue?;
    
    summarySheet.cell(CellIndex.indexByString('A5')).value = 'Courses' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B5')).value = courses.length as CellValue?;
    
    summarySheet.cell(CellIndex.indexByString('A6')).value = 'Rooms' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B6')).value = rooms.length as CellValue?;
    
    summarySheet.cell(CellIndex.indexByString('A7')).value = 'Classes' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B7')).value = timetable.timeSlots.length as CellValue?;
    
    summarySheet.cell(CellIndex.indexByString('A8')).value = 'Conflicts' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B8')).value = timetable.getConflicts().length as CellValue?;
    
    summarySheet.cell(CellIndex.indexByString('A9')).value = 'Fitness' as CellValue?;
    summarySheet.cell(CellIndex.indexByString('B9')).value = '${timetable.fitness.toStringAsFixed(1)}/100' as CellValue?;
    
    // Create day sheets
    for (int day = 0; day < 5; day++) {
      final dayName = TimeSlot.dayNames[day];
      final daySheet = excel[dayName];
      final daySlots = timetable.getTimeSlotsForDay(day);
      
      // Add header row
      daySheet.cell(CellIndex.indexByString('A1')).value = 'Time' as CellValue?;
      for (int i = 0; i < rooms.length; i++) {
        daySheet.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: 0)).value = rooms[i].name as CellValue?;
      }
      
      // Add time slots
      for (int period = 0; period < 8; period++) {
        daySheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: period + 1)).value = TimeSlot.periodTimes[period] as CellValue?;
        
        for (int roomIndex = 0; roomIndex < rooms.length; roomIndex++) {
          final room = rooms[roomIndex];
          final slot = daySlots.firstWhere(
            (slot) => slot.period == period && slot.roomId == room.id,
            orElse: () => TimeSlot(
              id: '',
              day: -1,
              period: -1,
              courseId: '',
              teacherId: '',
              roomId: '',
            ),
          );
          
          if (slot.day != -1) {
            final course = courses.firstWhere((c) => c.id == slot.courseId);
            final teacher = teachers.firstWhere((t) => t.id == slot.teacherId);
            
            daySheet.cell(CellIndex.indexByColumnRow(columnIndex: roomIndex + 1, rowIndex: period + 1)).value = 
                '${course.name} (${course.code})\n${teacher.name}' as CellValue?;
          }
        }
      }
    }
    
    // Create teacher sheets
    for (final teacher in teachers) {
      final teacherSheet = excel[teacher.name.split(' ')[0]]; // Use first name as sheet name
      final teacherSlots = timetable.getTimeSlotsForTeacher(teacher.id);
      
      // Add teacher info
      teacherSheet.cell(CellIndex.indexByString('A1')).value = teacher.name as CellValue?;
      teacherSheet.cell(CellIndex.indexByString('A2')).value = teacher.department as CellValue?;
      teacherSheet.cell(CellIndex.indexByString('A3')).value = teacher.email as CellValue?;
      
      // Add header row
      teacherSheet.cell(CellIndex.indexByString('A5')).value = 'Time' as CellValue?;
      for (int i = 0; i < 5; i++) {
        teacherSheet.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: 4)).value = TimeSlot.dayNames[i] as CellValue?;
      }
      
      // Add time slots
      for (int period = 0; period < 8; period++) {
        teacherSheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: period + 5)).value = TimeSlot.periodTimes[period] as CellValue?;
        
        for (int day = 0; day < 5; day++) {
          final slot = teacherSlots.firstWhere(
            (slot) => slot.day == day && slot.period == period,
            orElse: () => TimeSlot(
              id: '',
              day: -1,
              period: -1,
              courseId: '',
              teacherId: '',
              roomId: '',
            ),
          );
          
          if (slot.day != -1) {
            final course = courses.firstWhere((c) => c.id == slot.courseId);
            final room = rooms.firstWhere((r) => r.id == slot.roomId);
            
            teacherSheet.cell(CellIndex.indexByColumnRow(columnIndex: day + 1, rowIndex: period + 5)).value = 
                '${course.name} (${course.code})\n${room.name}' as CellValue?;
          }
        }
      }
    }
    
    // Save the Excel file
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/timetable.xlsx');
    await file.writeAsBytes(excel.encode()!);
    
    return file.path;
  }

  Future<String> exportToCsv({
    required Timetable timetable,
    required List<Teacher> teachers,
    required List<Course> courses,
    required List<Room> rooms,
  }) async {
    final buffer = StringBuffer();
    
    // Write header
    buffer.writeln('Day,Period,Time,Course,Code,Teacher,Room');
    
    // Write data
    for (final slot in timetable.timeSlots) {
      final day = TimeSlot.dayNames[slot.day];
      final time = TimeSlot.periodTimes[slot.period];
      final course = courses.firstWhere((c) => c.id == slot.courseId);
      final teacher = teachers.firstWhere((t) => t.id == slot.teacherId);
      final room = rooms.firstWhere((r) => r.id == slot.roomId);
      
      buffer.writeln('$day,${slot.period + 1},$time,${course.name},${course.code},${teacher.name},${room.name}');
    }
    
    // Save the CSV file
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/timetable.csv');
    await file.writeAsString(buffer.toString());
    
    return file.path;
  }
}
