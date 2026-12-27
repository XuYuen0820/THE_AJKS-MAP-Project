class ScriptExamInfo {
  final String examId;
  final String courseCode;
  final String courseName;
  final String section;
  final String time;
  final String venue;
  final int seatStart;
  final int seatEnd;
  final String hallType; // 'BT', 'MPK', or 'DK'
  final int seatRows;
  final int seatColumns;
  final List<int> aisleAfterRows;
  final List<int> aisleAfterColumns;
  final String status; // 'ongoing' or 'upcoming'
  final bool canAssignSeats;
  final Map<String, String> sectionInvigilators;

  ScriptExamInfo({
    required this.examId,
    required this.courseCode,
    required this.courseName,
    required this.section,
    required this.time,
    required this.venue,
    this.seatStart = 1,
    this.seatEnd = 60,
    this.hallType = 'BT',
    this.seatRows = 10,
    this.seatColumns = 6,
    this.aisleAfterRows = const [5],
    this.aisleAfterColumns = const [1, 3],
    this.status = 'upcoming',
    this.canAssignSeats = false,
    this.sectionInvigilators = const {},
  });

  factory ScriptExamInfo.fromMap(Map<String, dynamic> map, String docId) {
    final venue = (map['venue'] ?? 'Dewan Sultan Iskandar').toString().trim();
    final rawHallType = (map['hallType'] ?? '').toString().trim().toUpperCase();
    final venueUpper = venue.toUpperCase();

    final inferredHallType = rawHallType.isNotEmpty
        ? rawHallType
        : venueUpper.contains('DK')
        ? 'DK'
        : venueUpper.contains('MPK')
        ? 'MPK'
        : 'BT';

    final defaultRows = inferredHallType == 'DK' ? 20 : 10;
    final defaultCols = inferredHallType == 'DK'
        ? 15
        : inferredHallType == 'MPK'
        ? 7
        : 6;
    final defaultAisles = inferredHallType == 'DK'
        ? const [5, 10, 15]
        : const [5];
    final defaultColAisles = inferredHallType == 'DK'
        ? const [4, 9]
        : inferredHallType == 'MPK'
        ? const [1, 4]
        : const [1, 3];

    final seatRows = (map['seatRows'] as num?)?.toInt() ?? defaultRows;
    final seatColumns = (map['seatColumns'] as num?)?.toInt() ?? defaultCols;
    final aisleAfterRows =
        (map['aisleAfterRows'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        defaultAisles;
    final aisleAfterColumns =
        (map['aisleAfterColumns'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        defaultColAisles;

    final status =
        (map['status'] ?? (docId == 'exam003' ? 'ongoing' : 'upcoming'))
            .toString()
            .trim()
            .toLowerCase();
    final canAssignSeats = map['canAssignSeats'] == true || status == 'ongoing';

    final rawSectionInvigilators = map['sectionInvigilators'];
    final Map<String, String> sectionInvigilators = {};
    if (rawSectionInvigilators is Map) {
      rawSectionInvigilators.forEach((key, value) {
        if (value != null && value.toString().trim().isNotEmpty) {
          sectionInvigilators[key.toString().trim()] = value.toString().trim();
        }
      });
    }

    return ScriptExamInfo(
      examId: (map['examID'] ?? docId).toString().trim(),
      courseCode: (map['courseCode'] ?? 'SECJ 3553').toString().trim(),
      courseName: (map['courseName'] ?? 'Artificial Intelligence')
          .toString()
          .trim(),
      section: (map['section'] ?? '5, 6').toString().trim(),
      time: (map['time'] ?? '9.00 am - 12.00 pm').toString().trim(),
      venue: venue,
      seatStart: (map['seatStart'] as num?)?.toInt() ?? 1,
      seatEnd: (map['seatEnd'] as num?)?.toInt() ?? (seatRows * seatColumns),
      hallType: inferredHallType,
      seatRows: seatRows,
      seatColumns: seatColumns,
      aisleAfterRows: aisleAfterRows,
      aisleAfterColumns: aisleAfterColumns,
      status: status,
      canAssignSeats: canAssignSeats,
      sectionInvigilators: sectionInvigilators,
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
