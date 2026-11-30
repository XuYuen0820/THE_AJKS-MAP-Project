class ScriptExamInfo {
  final String examId;
  final String courseCode;
  final String courseName;
  final String section;
  final String time;
  final String venue;

  ScriptExamInfo({
    required this.examId,
    required this.courseCode,
    required this.courseName,
    required this.section,
    required this.time,
    required this.venue,
  });

  factory ScriptExamInfo.fromMap(Map<String, dynamic> map, String docId) {
    return ScriptExamInfo(
      examId: (map['examID'] ?? docId).toString().trim(),
      courseCode: (map['courseCode'] ?? 'SECJ 3553').toString().trim(),
      courseName: (map['courseName'] ?? 'Artificial Intelligence')
          .toString()
          .trim(),
      section: (map['section'] ?? '5, 6').toString().trim(),
      time: (map['time'] ?? '9.00 am - 12.00 pm').toString().trim(),
      venue: (map['venue'] ?? 'Dewan Sultan Iskandar').toString().trim(),
    );
  }
}

class ScriptZoneAssignment {
  final String id;
  final String examId;
  final String courseCode;
  final int seatStart;
  final int seatEnd;
  final String collectorStaffId;
  final String collectorName;
  final String collectorRole;

  ScriptZoneAssignment({
    required this.id,
    required this.examId,
    required this.courseCode,
    required this.seatStart,
    required this.seatEnd,
    required this.collectorStaffId,
    required this.collectorName,
    required this.collectorRole,
  });

  String get formattedRange =>
      'S${seatStart.toString().padLeft(2, '0')}–S${seatEnd.toString().padLeft(2, '0')}';

  bool containsSeat(int seat) => seat >= seatStart && seat <= seatEnd;

  factory ScriptZoneAssignment.fromMap(Map<String, dynamic> map, String docId) {
    return ScriptZoneAssignment(
      id: docId,
      examId: (map['examID'] ?? '').toString().trim(),
      courseCode: (map['courseCode'] ?? '').toString().trim(),
      seatStart: (map['seatStart'] as num?)?.toInt() ?? 0,
      seatEnd: (map['seatEnd'] as num?)?.toInt() ?? 0,
      collectorStaffId: (map['collectorStaffID'] ?? '').toString().trim(),
      collectorName: (map['collectorName'] ?? '').toString().trim(),
      collectorRole: (map['collectorRole'] ?? '').toString().trim(),
    );
  }
}

class ScriptSeatStudent {
  final String docId;
  final String examId;
  final int seatNumber;
  final String matricNo;
  final String studentName;
  final String section;
  final String attendanceStatus;
  final bool scriptCollected;

  ScriptSeatStudent({
    required this.docId,
    required this.examId,
    required this.seatNumber,
    required this.matricNo,
    required this.studentName,
    required this.section,
    required this.attendanceStatus,
    required this.scriptCollected,
  });

  String get formattedSeat => 'S${seatNumber.toString().padLeft(2, '0')}';

  ScriptSeatStudent copyWith({bool? scriptCollected}) {
    return ScriptSeatStudent(
      docId: docId,
      examId: examId,
      seatNumber: seatNumber,
      matricNo: matricNo,
      studentName: studentName,
      section: section,
      attendanceStatus: attendanceStatus,
      scriptCollected: scriptCollected ?? this.scriptCollected,
    );
  }

  factory ScriptSeatStudent.fromMap(Map<String, dynamic> map, String docId) {
    return ScriptSeatStudent(
      docId: docId,
      examId: (map['examID'] ?? '').toString().trim(),
      seatNumber: (map['seatNumber'] as num?)?.toInt() ?? 0,
      matricNo: (map['matricNo'] ?? '').toString().trim(),
      studentName: (map['studentName'] ?? '').toString().trim(),
      section: (map['section'] ?? '').toString().trim(),
      attendanceStatus: (map['attendanceStatus'] ?? 'Absent').toString().trim(),
      scriptCollected: map['scriptCollected'] == true,
    );
  }
}
