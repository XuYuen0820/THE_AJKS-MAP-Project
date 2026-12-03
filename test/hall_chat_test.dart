import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:map_app/core/models/staff_user.dart';
import 'package:map_app/features/collection_assignment/models/collection_area_assignment.dart';
import 'package:map_app/features/hall_chat/models/hall_chat_models.dart';
import 'package:map_app/features/hall_chat/services/hall_chat_service.dart';
import 'package:map_app/features/hall_chat/viewmodels/hall_chat_viewmodel.dart';
import 'package:map_app/features/hall_chat/views/hall_chat_view.dart';
import 'package:map_app/features/hall_chat/widgets/dashboard_exam_hall_card.dart';

class FakeHallChatService implements HallChatService {
  final StreamController<List<HallChatMessage>> _controller =
      StreamController<List<HallChatMessage>>.broadcast();
  final List<HallChatMessage> _messages = [];
  final ExamSessionInfo exam;
  final List<HallChatMember> members;

  FakeHallChatService({required this.exam, required this.members});

  void seedMessages(List<HallChatMessage> initial) {
    _messages
      ..clear()
      ..addAll(initial);
  }

  @override
  Future<List<ExamSessionInfo>> fetchAllExams() async => [exam];

  @override
  Future<List<ExamSessionInfo>> fetchAssignedExams(String staffId) async {
    return exam.assignedStaffIds.contains(staffId) ? [exam] : [];
  }

  @override
  Future<ExamSessionInfo> fetchExamSession(String examId) async => exam;

  @override
  Future<List<HallChatMember>> fetchAssignedMembers({
    required String examId,
    required List<String> assignedStaffIds,
  }) async {
    return members;
  }

  @override
  Stream<List<HallChatMessage>> streamMessages(String examId) async* {
    yield List<HallChatMessage>.from(_messages);
    yield* _controller.stream;
  }

  @override
  Stream<int> streamMessageCount(String examId) async* {
    yield _messages.length;
    yield* _controller.stream.map((list) => list.length);
  }

  @override
  Future<void> sendMessage({
    required String examId,
    required StaffUser sender,
    required String text,
    EmergencyTagType? emergencyTag,
  }) async {
    _messages.add(
      HallChatMessage(
        id: 'msg_${_messages.length + 1}',
        senderId: sender.staffId,
        senderName: sender.name,
        senderRole: sender.role,
        text: text,
        emergencyTag: emergencyTag,
        createdAt: DateTime(2026, 11, 25, 10, _messages.length),
      ),
    );
    _controller.add(List<HallChatMessage>.from(_messages));
  }

  @override
  Future<void> editMessage({
    required String examId,
    required String messageId,
    required String newText,
  }) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    final old = _messages[idx];
    _messages[idx] = HallChatMessage(
      id: old.id,
      senderId: old.senderId,
      senderName: old.senderName,
      senderRole: old.senderRole,
      text: newText,
      emergencyTag: old.emergencyTag,
      createdAt: old.createdAt,
      updatedAt: DateTime(2026, 11, 25, 10, 30),
      isEdited: true,
    );
    _controller.add(List<HallChatMessage>.from(_messages));
  }

  @override
  Future<void> deleteMessage({
    required String examId,
    required String messageId,
  }) async {
    _messages.removeWhere((m) => m.id == messageId);
    _controller.add(List<HallChatMessage>.from(_messages));
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  final sampleExam = ExamSessionInfo(
    examId: 'exam001',
    courseCode: 'SECJ 3553',
    courseName: 'Artificial Intelligence',
    date: '25 November 2026',
    time: '9.00 am - 12.00 pm',
    venue: 'BK5, Dewan Sultan Iskandar',
    section: '5, 6',
    seatStart: 1,
    seatEnd: 60,
    assignedStaffIds: ['lead001', 'staff001', 'staff002', 'assist001'],
  );

  final leadUser = StaffUser(
    docId: 'lead001',
    staffId: 'lead001',
    name: 'Dr. Ali',
    email: 'ali@utm.my',
    role: 'Lead Invigilator',
    faculty: 'FC',
  );

  final staffUser = StaffUser(
    docId: 'staff001',
    staffId: 'staff001',
    name: 'Dr. Noraini',
    email: 'noraini@utm.my',
    role: 'Invigilator',
    faculty: 'FC',
  );

  final unassignedUser = StaffUser(
    docId: 'other999',
    staffId: 'other999',
    name: 'En. Outsider',
    email: 'outsider@utm.my',
    role: 'Invigilator',
    faculty: 'FC',
  );

  group('EmergencyTagType template formatting', () {
    test('formats seat change template with student, seats, and reason', () {
      final text = EmergencyTagType.seat.formatTemplate({
        'studentName': 'Ahmad Faris',
        'fromSeat': 'S05',
        'toSeat': 'S11',
        'reason': 'desk unstable',
      });
      expect(
        text,
        'Seat Change: Ahmad Faris moved from seat S05 to S11 (desk unstable).',
      );
    });

    test('formats medical alert template', () {
      final text = EmergencyTagType.medical.formatTemplate({
        'studentName': 'Nurul',
        'seatOrSection': 'Sec 05, S12',
        'condition': 'feeling dizzy',
      });
      expect(
        text,
        'Medical Alert: Nurul at Sec 05, S12 — feeling dizzy.',
      );
    });

    test('formats extra script template', () {
      final text = EmergencyTagType.script.formatTemplate({
        'section': 'Sec 03',
        'quantity': '5',
      });
      expect(
        text,
        'Extra Script: Sec 03 requests 5 extra answer booklet(s).',
      );
    });

    test('formats network issue template', () {
      final text = EmergencyTagType.network.formatTemplate({
        'location': 'Main Door',
        'issue': 'Wi-Fi down',
      });
      expect(text, 'Network Issue at Main Door: Wi-Fi down.');
    });
  });

  group('HallChatView widget tests', () {
    testWidgets('blocks unassigned staff from viewing or sending messages', (
      tester,
    ) async {
      final service = FakeHallChatService(
        exam: sampleExam,
        members: [
          HallChatMember(user: leadUser),
          HallChatMember(user: staffUser),
        ],
      );
      addTearDown(service.dispose);

      final vm = HallChatViewModel(service);
      await tester.pumpWidget(
        MaterialApp(
          home: HallChatView(
            user: unassignedUser,
            examId: 'exam001',
            initialExam: sampleExam,
            viewModel: vm,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Assigned Hall Invigilators Only'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('renders messages, sends quick-tag, edits and deletes own message', (
      tester,
    ) async {
      final service = FakeHallChatService(
        exam: sampleExam,
        members: [
          HallChatMember(user: leadUser),
          HallChatMember(user: staffUser),
        ],
      );
      service.seedMessages([
        HallChatMessage(
          id: 'm1',
          senderId: 'lead001',
          senderName: 'Dr. Ali',
          senderRole: 'Lead Invigilator',
          text: 'Please verify attendance.',
          createdAt: DateTime(2026, 11, 25, 9, 0),
        ),
        HallChatMessage(
          id: 'm2',
          senderId: 'staff001',
          senderName: 'Dr. Noraini',
          senderRole: 'Invigilator',
          text: 'Section 01 verified.',
          createdAt: DateTime(2026, 11, 25, 9, 2),
        ),
      ]);
      addTearDown(service.dispose);

      final vm = HallChatViewModel(service);
      await tester.pumpWidget(
        MaterialApp(
          home: HallChatView(
            user: staffUser,
            examId: 'exam001',
            initialExam: sampleExam,
            viewModel: vm,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Please verify attendance.'), findsOneWidget);
      expect(find.text('Section 01 verified.'), findsOneWidget);
      expect(find.text('Lead Invigilator'), findsOneWidget);

      // Long-press other user's message should NOT open options
      await tester.longPress(find.text('Please verify attendance.'));
      await tester.pumpAndSettle();
      expect(find.text('Message Options'), findsNothing);

      // Long-press own message SHOULD open Edit / Delete options
      await tester.longPress(find.text('Section 01 verified.'));
      await tester.pumpAndSettle();
      expect(find.text('Message Options'), findsOneWidget);

      // Edit own message
      await tester.tap(find.text('Edit Message'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Section 01 verified — 10/10 present.',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(
        find.text('Section 01 verified — 10/10 present.'),
        findsOneWidget,
      );
      expect(find.text('(edited)'), findsOneWidget);

      // Delete own message
      await tester.longPress(find.text('Section 01 verified — 10/10 present.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Message'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Section 01 verified — 10/10 present.'), findsNothing);
    });

    testWidgets('opens quick-tag template sheet, formats fields, sends alert, and opens Channel Info', (
      tester,
    ) async {
      final service = FakeHallChatService(
        exam: sampleExam,
        members: [
          HallChatMember(user: leadUser),
          HallChatMember(user: staffUser),
        ],
      );
      addTearDown(service.dispose);

      final vm = HallChatViewModel(service);
      await tester.pumpWidget(
        MaterialApp(
          home: HallChatView(
            user: staffUser,
            examId: 'exam001',
            initialExam: sampleExam,
            viewModel: vm,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Seat Change quick-tag chip
      await tester.tap(find.text('🪑 Seat Change'));
      await tester.pumpAndSettle();

      expect(find.text('MESSAGE PREVIEW'), findsOneWidget);

      // Fill in From Seat & To Seat
      final formFields = find.byType(TextFormField);
      await tester.enterText(formFields.at(1), 'S05');
      await tester.enterText(formFields.at(2), 'S11');
      await tester.pump();

      await tester.tap(find.text('Send Alert Now'));
      await tester.pumpAndSettle();

      expect(
        find.text('Seat Change: Student moved from seat S05 to S11.'),
        findsOneWidget,
      );

      // Open Channel Info
      await tester.tap(find.byTooltip('Channel Info'));
      await tester.pumpAndSettle();

      expect(find.text('Channel Info'), findsOneWidget);
      expect(find.text('Invigilators (2)'), findsOneWidget);
      expect(find.text('Dr. Ali'), findsOneWidget);

      // Switch to Alerts Log tab
      await tester.tap(find.text('Alerts Log'));
      await tester.pumpAndSettle();
      expect(
        find.text('Seat Change: Student moved from seat S05 to S11.'),
        findsOneWidget,
      );

      // Switch to Hall SOP tab
      await tester.tap(find.text('Hall SOP'));
      await tester.pumpAndSettle();
      expect(find.text('UTM EXAM REGULATIONS & PLAN B SOP'), findsOneWidget);
    });

    testWidgets('DashboardExamHallCard restricts chat to assignedStaffIds', (
      tester,
    ) async {
      var chatTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  DashboardExamHallCard(
                    exam: sampleExam,
                    currentUser: staffUser,
                    assignedMembers: [
                      HallChatMember(user: leadUser),
                      HallChatMember(user: staffUser, assignedZoneLabel: 'S01–S20'),
                    ],
                    onCardTap: () {},
                    onChatTap: () => chatTapped = true,
                  ),
                  DashboardExamHallCard(
                    exam: sampleExam,
                    currentUser: unassignedUser,
                    assignedMembers: [HallChatMember(user: leadUser)],
                    onCardTap: () {},
                    onChatTap: null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 Assigned Invigilators'), findsOneWidget);
      expect(find.text('Dr. Noraini (You)'), findsOneWidget);
      expect(find.text('Chat Restricted'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chat_bubble_rounded));
      expect(chatTapped, isTrue);
    });
  });
}
