// Path: lib/features/collection_assignment/models/collection_area_assignment.dart
class ExamSessionInfo {
  final String examId;
  final String courseCode;
  final String courseName;
  final String date;
  final String time;
  final String venue;
  final String section;
  final int seatStart;
  final int seatEnd;
  final String hallType; // 'BT', 'MPK', or 'DK'
  final int seatRows;
  final int seatColumns;
  final List<int> aisleAfterRows;
  final List<int> aisleAfterColumns;
  final String status; // 'ongoing' or 'upcoming'
  final bool canAssignSeats;
  final List<String> assignedStaffIds;
  final Map<String, String> sectionInvigilators;

  ExamSessionInfo({
    required this.examId,
    required this.courseCode,
    required this.courseName,
    this.date = '',
    required this.time,
    required this.venue,
    required this.section,
    this.seatStart = 1,
    this.seatEnd = 60,
    this.hallType = 'BT',
    this.seatRows = 10,
    this.seatColumns = 6,
    this.aisleAfterRows = const [5],
    this.aisleAfterColumns = const [1, 3],
    this.status = 'upcoming',
    this.canAssignSeats = false,
    this.assignedStaffIds = const [],
    this.sectionInvigilators = const {},
  });

  factory ExamSessionInfo.fromMap(Map<String, dynamic> map, String docId) {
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

    return ExamSessionInfo(
      examId: (map['examID'] ?? docId).toString().trim(),
      courseCode: (map['courseCode'] ?? '').toString().trim(),
      courseName: (map['courseName'] ?? '').toString().trim(),
      date: (map['date'] ?? '').toString().trim(),
      time: (map['time'] ?? '').toString().trim(),
      venue: venue,
      section: (map['section'] ?? '').toString().trim(),
      seatStart: (map['seatStart'] as num?)?.toInt() ?? 1,
      seatEnd: (map['seatEnd'] as num?)?.toInt() ?? (seatRows * seatColumns),
      hallType: inferredHallType,
      seatRows: seatRows,
      seatColumns: seatColumns,
      aisleAfterRows: aisleAfterRows,
      aisleAfterColumns: aisleAfterColumns,
      status: status,
      canAssignSeats: canAssignSeats,
      assignedStaffIds: List<String>.from(map['assignedStaffIDs'] ?? []),
      sectionInvigilators: sectionInvigilators,
    );
  }
}

class SeatStudent {
  final String docId;
  final String examId;
  final int seatNumber;
  final String matricNo;
  final String studentName;
  final String section;
  final String attendanceStatus;
  final bool scriptCollected;

  SeatStudent({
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

  SeatStudent copyWith({bool? scriptCollected}) {
    return SeatStudent(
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

  factory SeatStudent.fromMap(Map<String, dynamic> map, String docId) {
    return SeatStudent(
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

class CollectionAreaAssignment {
  final String id;
  final String examId;
  final String courseCode;
  final int seatStart;
  final int seatEnd;
  final String collectorStaffId;
  final String collectorName;
  final String collectorRole;
  final String assignedByStaffId;
  final String updatedAt;

  CollectionAreaAssignment({
    required this.id,
    required this.examId,
    required this.courseCode,
    required this.seatStart,
    required this.seatEnd,
    required this.collectorStaffId,
    required this.collectorName,
    required this.collectorRole,
    required this.assignedByStaffId,
    required this.updatedAt,
  });

  String get formattedRange =>
      'S${seatStart.toString().padLeft(2, '0')}–S${seatEnd.toString().padLeft(2, '0')}';

  bool containsSeat(int seat) => seat >= seatStart && seat <= seatEnd;

  factory CollectionAreaAssignment.fromMap(
    Map<String, dynamic> map,
    String docId,
  ) {
    return CollectionAreaAssignment(
      id: docId,
      examId: (map['examID'] ?? '').toString().trim(),
      courseCode: (map['courseCode'] ?? '').toString().trim(),
      seatStart: (map['seatStart'] as num?)?.toInt() ?? 0,
      seatEnd: (map['seatEnd'] as num?)?.toInt() ?? 0,
      collectorStaffId: (map['collectorStaffID'] ?? '').toString().trim(),
      collectorName: (map['collectorName'] ?? '').toString().trim(),
      collectorRole: (map['collectorRole'] ?? '').toString().trim(),
      assignedByStaffId: (map['assignedByStaffID'] ?? '').toString().trim(),
      updatedAt: (map['updatedAt'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'examID': examId,
      'courseCode': courseCode,
      'seatStart': seatStart,
      'seatEnd': seatEnd,
      'collectorStaffID': collectorStaffId,
      'collectorName': collectorName,
      'collectorRole': collectorRole,
      'assignedByStaffID': assignedByStaffId,
      'updatedAt': updatedAt,
    };
  }
}
