// Path: lib/features/attendance_record/models/attendance_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum AttendanceStatus { present, absent }

class AttendanceRecord {
  final String id;
  final String name;
  final String matricNumber;
  final String phoneNumber;
  final String section;
  final int rawSeatNumber;
  final AttendanceStatus status;
  final DateTime? updatedAt;

  AttendanceRecord({
    required this.id,
    required this.name,
    required this.matricNumber,
    required this.phoneNumber,
    required this.section,
    required this.rawSeatNumber,
    required this.status,
    this.updatedAt,
  });

  bool get isPresent => status == AttendanceStatus.present;

  String get seatNumber => 'S${rawSeatNumber.toString().padLeft(2, '0')}';

  AttendanceRecord copyWith({
    String? id,
    String? name,
    String? matricNumber,
    String? phoneNumber,
    String? section,
    int? rawSeatNumber,
    AttendanceStatus? status,
    DateTime? updatedAt,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      matricNumber: matricNumber ?? this.matricNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      section: section ?? this.section,
      rawSeatNumber: rawSeatNumber ?? this.rawSeatNumber,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static AttendanceRecord fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final statusStr = data['attendanceStatus'] as String? ?? 'Absent';

    return AttendanceRecord(
      id: doc.id,
      name: data['studentName'] ?? 'Unknown',
      matricNumber: data['matricNo'] ?? '-',
      phoneNumber: data['phoneNumber'] ?? '',
      section: data['section']?.toString() ?? '-',
      rawSeatNumber: (data['seatNumber'] as num?)?.toInt() ?? 0,
      status: statusStr.toLowerCase() == 'present'
          ? AttendanceStatus.present
          : AttendanceStatus.absent,
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
