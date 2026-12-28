// Path: lib/features/hall_chat/viewmodels/hall_chat_viewmodel.dart
import 'package:flutter/foundation.dart';

import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';
import '../services/hall_chat_service.dart';

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class HallChatViewModel extends ChangeNotifier {
  final HallChatService _service;

  HallChatViewModel(this._service);

  late StaffUser currentUser;
  ExamSessionInfo? exam;
  List<HallChatMember> members = [];

  bool isLoadingMeta = false;
  bool isSending = false;
  String? errorMessage;

  String searchQuery = '';
  bool isSearchOpen = false;
  EmergencyTagType? attachedTag;

  bool get isUserAssigned {
    final currentExam = exam;
    if (currentExam == null) return false;
    return currentExam.assignedStaffIds.contains(currentUser.staffId);
  }

  Future<void> init({
    required StaffUser user,
    required String examId,
    ExamSessionInfo? initialExam,
  }) async {
    currentUser = user;
    exam = initialExam;
    isLoadingMeta = true;
    errorMessage = null;
    notifyListeners();

    try {
      final loadedExam = initialExam ?? await _service.fetchExamSession(examId);
      exam = loadedExam;
      members = await _service.fetchAssignedMembers(
        examId: loadedExam.examId,
        assignedStaffIds: loadedExam.assignedStaffIds,
      );
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingMeta = false;
      notifyListeners();
    }
  }

  Stream<List<HallChatMessage>> get messagesStream {
    final targetExamId = exam?.examId ?? '';
    if (targetExamId.isEmpty) {
      return const Stream.empty();
    }
    return _service.streamMessages(targetExamId);
  }

  void toggleSearch() {
    isSearchOpen = !isSearchOpen;
    if (!isSearchOpen) {
      searchQuery = '';
    }
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setAttachedTag(EmergencyTagType? tag) {
    attachedTag = tag;
    notifyListeners();
  }

  List<HallChatMessage> filterMessages(List<HallChatMessage> allMessages) {
    if (searchQuery.isEmpty) return allMessages;
    return allMessages.where((msg) {
      final tagLabel = msg.emergencyTag?.label.toLowerCase() ?? '';
      return msg.text.toLowerCase().contains(searchQuery) ||
          msg.senderName.toLowerCase().contains(searchQuery) ||
          msg.senderRole.toLowerCase().contains(searchQuery) ||
          tagLabel.contains(searchQuery);
    }).toList();
  }

  Future<bool> sendMessage(
    String text, {
    EmergencyTagType? overrideTag,
  }) async {
    final targetExam = exam;
    if (targetExam == null || !isUserAssigned) {
      errorMessage = 'Only assigned hall invigilators can send messages.';
      notifyListeners();
      return false;
    }

    isSending = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.sendMessage(
        examId: targetExam.examId,
        sender: currentUser,
        text: text,
        emergencyTag: overrideTag ?? attachedTag,
      );
      attachedTag = null;
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  Future<bool> editMessage(String messageId, String newText) async {
    final targetExam = exam;
    if (targetExam == null || !isUserAssigned) return false;

    errorMessage = null;
    try {
      await _service.editMessage(
        examId: targetExam.examId,
        messageId: messageId,
        newText: newText,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMessage(String messageId) async {
    final targetExam = exam;
    if (targetExam == null || !isUserAssigned) return false;

    errorMessage = null;
    try {
      await _service.deleteMessage(
        examId: targetExam.examId,
        messageId: messageId,
      );
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  String memberNamesSummary() {
    if (members.isEmpty) return 'Loading hall staff...';
    return members.map((m) {
      if (m.user.staffId == currentUser.staffId) return 'You';
      return m.user.name;
    }).join(', ');
  }
}
