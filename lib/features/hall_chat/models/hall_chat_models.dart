import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/models/staff_user.dart';

enum EmergencyTagType {
  seat,
  medical,
  script,
  network;

  String get id => name;

  String get label {
    switch (this) {
      case EmergencyTagType.seat:
        return 'Seat Change';
      case EmergencyTagType.medical:
        return 'Medical Alert';
      case EmergencyTagType.script:
        return 'Extra Script';
      case EmergencyTagType.network:
        return 'Network Issue';
    }
  }

  String get emoji {
    switch (this) {
      case EmergencyTagType.seat:
        return '🪑';
      case EmergencyTagType.medical:
        return '🚨';
      case EmergencyTagType.script:
        return '📄';
      case EmergencyTagType.network:
        return '📶';
    }
  }

  String get displayLabel => '$emoji $label';

  Color get backgroundColor {
    switch (this) {
      case EmergencyTagType.seat:
        return const Color(0xFFFEF3C7);
      case EmergencyTagType.medical:
        return const Color(0xFFFFE4E6);
      case EmergencyTagType.script:
        return const Color(0xFFE0E7FF);
      case EmergencyTagType.network:
        return const Color(0xFFE0F2FE);
    }
  }

  Color get textColor {
    switch (this) {
      case EmergencyTagType.seat:
        return const Color(0xFF92400E);
      case EmergencyTagType.medical:
        return const Color(0xFF9F1239);
      case EmergencyTagType.script:
        return const Color(0xFF312E81);
      case EmergencyTagType.network:
        return const Color(0xFF075985);
    }
  }

  Color get borderColor {
    switch (this) {
      case EmergencyTagType.seat:
        return const Color(0xFFFCD34D);
      case EmergencyTagType.medical:
        return const Color(0xFFFDA4AF);
      case EmergencyTagType.script:
        return const Color(0xFFA5B4FC);
      case EmergencyTagType.network:
        return const Color(0xFF7DD3FC);
    }
  }

  List<QuickTagFieldSpec> get fields {
    switch (this) {
      case EmergencyTagType.seat:
        return const [
          QuickTagFieldSpec(
            key: 'studentName',
            label: 'Student Name (optional)',
            hint: 'e.g. Ahmad Faris',
          ),
          QuickTagFieldSpec(
            key: 'fromSeat',
            label: 'From Seat',
            hint: 'e.g. S05',
            required: true,
          ),
          QuickTagFieldSpec(
            key: 'toSeat',
            label: 'To Spare Seat',
            hint: 'e.g. S11',
            required: true,
          ),
          QuickTagFieldSpec(
            key: 'reason',
            label: 'Reason (optional)',
            hint: 'e.g. desk stability issue',
          ),
        ];
      case EmergencyTagType.medical:
        return const [
          QuickTagFieldSpec(
            key: 'studentName',
            label: 'Student Name (optional)',
            hint: 'e.g. Nurul Aina',
          ),
          QuickTagFieldSpec(
            key: 'seatOrSection',
            label: 'Seat / Section',
            hint: 'e.g. Sec 05, Seat S12',
            required: true,
          ),
          QuickTagFieldSpec(
            key: 'condition',
            label: 'Condition / Assistance Needed',
            hint: 'e.g. feeling dizzy, requesting medical escort',
            required: true,
          ),
        ];
      case EmergencyTagType.script:
        return const [
          QuickTagFieldSpec(
            key: 'section',
            label: 'Section / Zone',
            hint: 'e.g. Sec 03 (S21–S40)',
            required: true,
          ),
          QuickTagFieldSpec(
            key: 'quantity',
            label: 'Booklets / Scripts Needed',
            hint: 'e.g. 5',
            required: true,
            keyboardType: TextInputType.number,
          ),
          QuickTagFieldSpec(
            key: 'note',
            label: 'Extra Note (optional)',
            hint: 'e.g. urgent for candidate at S28',
          ),
        ];
      case EmergencyTagType.network:
        return const [
          QuickTagFieldSpec(
            key: 'location',
            label: 'Location / Entrance',
            hint: 'e.g. Hall DSI Main Door',
            required: true,
          ),
          QuickTagFieldSpec(
            key: 'issue',
            label: 'Network / QR Issue',
            hint: 'e.g. Wi-Fi fluctuating; activating Plan B manual check-in',
            required: true,
          ),
        ];
    }
  }

  /// Formats the structured quick-tag fields into a concise incident message.
  String formatTemplate(Map<String, String> values) {
    String clean(String key) => (values[key] ?? '').trim();

    switch (this) {
      case EmergencyTagType.seat:
        final student = clean('studentName');
        final fromSeat = clean('fromSeat');
        final toSeat = clean('toSeat');
        final reason = clean('reason');
        final subject = student.isNotEmpty ? student : 'Student';
        final base =
            'Seat Change: $subject moved from seat ${fromSeat.isNotEmpty ? fromSeat : "—"} to ${toSeat.isNotEmpty ? toSeat : "—"}';
        return reason.isNotEmpty ? '$base ($reason).' : '$base.';

      case EmergencyTagType.medical:
        final student = clean('studentName');
        final location = clean('seatOrSection');
        final condition = clean('condition');
        final subject = student.isNotEmpty ? student : 'Student';
        final locText = location.isNotEmpty ? ' at $location' : '';
        final condText = condition.isNotEmpty
            ? ' — $condition'
            : ' — requesting medical escort';
        return 'Medical Alert: $subject$locText$condText.';

      case EmergencyTagType.script:
        final section = clean('section');
        final qty = clean('quantity');
        final note = clean('note');
        final secText = section.isNotEmpty ? section : 'Hall zone';
        final qtyText = qty.isNotEmpty ? qty : 'extra';
        final base =
            'Extra Script: $secText requests $qtyText extra answer booklet(s)';
        return note.isNotEmpty ? '$base ($note).' : '$base.';

      case EmergencyTagType.network:
        final location = clean('location');
        final issue = clean('issue');
        final locText = location.isNotEmpty ? ' at $location' : '';
        final issueText = issue.isNotEmpty
            ? issue
            : 'Wi-Fi fluctuating; activating Plan B manual check-in';
        return 'Network Issue$locText: $issueText.';
    }
  }

  static EmergencyTagType? fromId(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim().toLowerCase();
    for (final value in EmergencyTagType.values) {
      if (value.name == clean) return value;
    }
    return null;
  }
}

class QuickTagFieldSpec {
  final String key;
  final String label;
  final String hint;
  final bool required;
  final TextInputType keyboardType;

  const QuickTagFieldSpec({
    required this.key,
    required this.label,
    required this.hint,
    this.required = false,
    this.keyboardType = TextInputType.text,
  });
}

class HallChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String text;
  final EmergencyTagType? emergencyTag;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  HallChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    this.emergencyTag,
    required this.createdAt,
    this.updatedAt,
    this.isEdited = false,
  });

  factory HallChatMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return HallChatMessage.fromMap(data, doc.id);
  }

  factory HallChatMessage.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseTime(dynamic value, {DateTime? fallback}) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value) ?? fallback ?? DateTime.now();
      }
      return fallback ?? DateTime.now();
    }

    return HallChatMessage(
      id: docId,
      senderId: (map['senderId'] ?? '').toString().trim(),
      senderName: (map['senderName'] ?? 'Invigilator').toString().trim(),
      senderRole: (map['senderRole'] ?? 'Invigilator').toString().trim(),
      text: (map['text'] ?? '').toString(),
      emergencyTag: EmergencyTagType.fromId(map['emergencyTag']?.toString()),
      createdAt: parseTime(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? parseTime(map['updatedAt']) : null,
      isEdited: map['isEdited'] == true,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'text': text,
      'emergencyTag': emergencyTag?.id,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': null,
      'isEdited': false,
    };
  }
}

class HallChatMember {
  final StaffUser user;
  final String? assignedZoneLabel;

  const HallChatMember({
    required this.user,
    this.assignedZoneLabel,
  });
}
