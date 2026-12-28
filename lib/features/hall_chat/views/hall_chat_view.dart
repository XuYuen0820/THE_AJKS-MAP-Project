// Path: lib/features/hall_chat/views/hall_chat_view.dart
import 'package:flutter/material.dart';

import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';
import '../viewmodels/hall_chat_viewmodel.dart';
import '../widgets/quick_tag_template_sheet.dart';
import 'channel_info_view.dart';

class HallChatView extends StatefulWidget {
  final StaffUser user;
  final String examId;
  final ExamSessionInfo? initialExam;
  final HallChatViewModel viewModel;

  const HallChatView({
    super.key,
    required this.user,
    required this.examId,
    required this.viewModel,
    this.initialExam,
  });

  @override
  State<HallChatView> createState() => _HallChatViewState();
}

class _HallChatViewState extends State<HallChatView> {
  final TextEditingController _composerController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    widget.viewModel.init(
      user: widget.user,
      examId: widget.examId,
      initialExam: widget.initialExam,
    );
  }

  @override
  void dispose() {
    _composerController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _hallBadgeCode(String venue) {
    final upper = venue.toUpperCase();
    if (upper.contains('DSI') || upper.contains('DEWAN SULTAN ISKANDAR')) {
      return 'DSI';
    }
    final words = venue.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return 'HALL';
    return words.first.replaceAll(',', '').toUpperCase();
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  Color _roleBgColor(String role) {
    final lower = role.trim().toLowerCase();
    if (lower == 'lead invigilator') return const Color(0xFFFEF3C7);
    if (lower == 'assistant invigilator') return const Color(0xFFCCFBF1);
    return const Color(0xFFE0E7FF);
  }

  Color _roleTextColor(String role) {
    final lower = role.trim().toLowerCase();
    if (lower == 'lead invigilator') return const Color(0xFF92400E);
    if (lower == 'assistant invigilator') return const Color(0xFF115E59);
    return const Color(0xFF312E81);
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFDC2626)
            : const Color(0xFF1E1B4B),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openChannelInfo({int initialTabIndex = 0}) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ChannelInfoView(
          viewModel: widget.viewModel,
          initialTabIndex: initialTabIndex,
        ),
      ),
    );
    if (result == 'trigger_sos' && mounted) {
      await _openQuickTagTemplate(EmergencyTagType.medical);
    }
  }

  Future<void> _openQuickTagTemplate(EmergencyTagType tag) async {
    final result = await showModalBottomSheet<QuickTagTemplateResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickTagTemplateSheet(tag: tag),
    );

    if (result == null || !mounted) return;

    if (result.sendImmediately) {
      final ok = await widget.viewModel.sendMessage(
        result.formattedText,
        overrideTag: result.tag,
      );
      if (ok) {
        _showSnack('${result.tag.displayLabel} sent to hall channel');
        _scrollToBottom();
      } else if (widget.viewModel.errorMessage != null) {
        _showSnack(widget.viewModel.errorMessage!, isError: true);
      }
    } else {
      widget.viewModel.setAttachedTag(result.tag);
      _composerController.text = result.formattedText;
      _composerController.selection = TextSelection.fromPosition(
        TextPosition(offset: _composerController.text.length),
      );
    }
  }

  Future<void> _handleSend() async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;

    final ok = await widget.viewModel.sendMessage(text);
    if (!mounted) return;
    if (ok) {
      _composerController.clear();
      _scrollToBottom();
    } else if (widget.viewModel.errorMessage != null) {
      _showSnack(widget.viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _openMessageOptions(HallChatMessage msg) async {
    if (msg.senderId != widget.user.staffId) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(12),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFE0E7FF)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Message Options',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const Divider(height: 1),
                ListTile(
                  onTap: () => Navigator.pop(ctx, 'edit'),
                  leading: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: Color(0xFF4338CA),
                    ),
                  ),
                  title: const Text(
                    'Edit Message',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E1B4B),
                    ),
                  ),
                ),
                ListTile(
                  onTap: () => Navigator.pop(ctx, 'delete'),
                  leading: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4E6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: Color(0xFFBE123C),
                    ),
                  ),
                  title: const Text(
                    'Delete Message',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFBE123C),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _showEditDialog(msg);
    } else if (action == 'delete') {
      await _confirmDelete(msg);
    }
  }

  Future<void> _showEditDialog(HallChatMessage msg) async {
    final updatedText = await showDialog<String>(
      context: context,
      builder: (_) => _EditMessageDialog(initialText: msg.text),
    );

    if (updatedText == null || updatedText.isEmpty || updatedText == msg.text) {
      return;
    }

    final ok = await widget.viewModel.editMessage(msg.id, updatedText);
    if (ok) {
      _showSnack('Message updated');
    } else if (widget.viewModel.errorMessage != null) {
      _showSnack(widget.viewModel.errorMessage!, isError: true);
    }
  }

  Future<void> _confirmDelete(HallChatMessage msg) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Message?',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will remove the message from the hall channel for all assigned invigilators.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await widget.viewModel.deleteMessage(msg.id);
      if (ok) {
        _showSnack('Message deleted');
      } else if (widget.viewModel.errorMessage != null) {
        _showSnack(widget.viewModel.errorMessage!, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final exam = widget.viewModel.exam;
        final hallCode = _hallBadgeCode(exam?.venue ?? 'DSI');
        final channelTitle = exam != null
            ? '${exam.courseCode} • Hall $hallCode Channel'
            : 'In-App Hall Chat';

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFF1E1B4B),
            foregroundColor: Colors.white,
            elevation: 0,
            titleSpacing: 0,
            title: InkWell(
              onTap: () => _openChannelInfo(initialTabIndex: 0),
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF7E22CE)],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          hallCode,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFF34D399),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF1E1B4B),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          channelTitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          widget.viewModel.memberNamesSummary(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFFC7D2FE),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: widget.viewModel.toggleSearch,
                icon: Icon(
                  widget.viewModel.isSearchOpen
                      ? Icons.search_off_rounded
                      : Icons.search_rounded,
                  size: 20,
                ),
                tooltip: 'Search in chat',
              ),
              IconButton(
                onPressed: () => _openChannelInfo(initialTabIndex: 0),
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                tooltip: 'Channel Info',
              ),
            ],
          ),
          body: widget.viewModel.isLoadingMeta && exam == null
              ? const Center(child: CircularProgressIndicator())
              : !widget.viewModel.isUserAssigned
                  ? _buildAccessRestricted(exam)
                  : Column(
                      children: [
                        if (widget.viewModel.isSearchOpen)
                          Container(
                            color: const Color(0xFF1E1B4B),
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: widget.viewModel.updateSearchQuery,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Search alerts, invigilators, or seat numbers...',
                                hintStyle: const TextStyle(
                                  color: Color(0xFFA5B4FC),
                                  fontSize: 12,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: Color(0xFFA5B4FC),
                                  size: 18,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    widget.viewModel.toggleSearch();
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFFA5B4FC),
                                    size: 18,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.12),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),

                        // Pinned Notice Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(color: Color(0xFFE0E7FF)),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0E7FF),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '📌',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'PINNED HALL CHANNEL NOTICE',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF312E81),
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Text(
                                      'Exam ${exam?.time ?? ''} • Long-press or tap ⋮ on your message to Edit / Delete',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _openChannelInfo(initialTabIndex: 2),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'SOP →',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF4338CA),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Real-time Messages Viewport
                        Expanded(
                          child: StreamBuilder<List<HallChatMessage>>(
                            stream: widget.viewModel.messagesStream,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      'Unable to load messages: ${snapshot.error}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              if (snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final allMessages = snapshot.data ?? [];
                              if (allMessages.length > _lastMessageCount) {
                                _lastMessageCount = allMessages.length;
                                _scrollToBottom();
                              }

                              final filtered = widget.viewModel.filterMessages(
                                allMessages,
                              );

                              return ListView(
                                controller: _scrollController,
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  14,
                                ),
                                children: [
                                  Center(
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEEF2FF),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: const Color(0xFFC7D2FE),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF6366F1),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Live Stream: exams/${exam?.examId ?? widget.examId}/messages',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF3730A3),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (filtered.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 40),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFE0E7FF),
                                            ),
                                          ),
                                          child: Text(
                                            widget.viewModel.searchQuery.isEmpty
                                                ? 'No messages yet. Send a hall update or quick alert below.'
                                                : 'No matching messages found in Hall $hallCode channel.',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF64748B),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  else
                                    ...filtered.map(_buildMessageBubble),
                                ],
                              );
                            },
                          ),
                        ),

                        // Bottom Quick-Tags & Composer
                        _buildComposer(),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildAccessRestricted(ExamSessionInfo? exam) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFECDD3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 40,
                color: Color(0xFFBE123C),
              ),
              const SizedBox(height: 10),
              const Text(
                'Assigned Hall Invigilators Only',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your staff ID (${widget.user.staffId}) is not listed in ${exam?.courseCode ?? widget.examId} assigned invigilators.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(HallChatMessage msg) {
    final isMine = msg.senderId == widget.user.staffId;
    final tag = msg.emergencyTag;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isMine ? () => _openMessageOptions(msg) : null,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: EdgeInsets.only(
            bottom: 10,
            left: isMine ? 36 : 0,
            right: isMine ? 0 : 36,
          ),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          decoration: BoxDecoration(
            color: isMine ? const Color(0xFFEDE9FE) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(isMine ? 16 : 4),
              topRight: Radius.circular(isMine ? 4 : 16),
              bottomLeft: const Radius.circular(16),
              bottomRight: const Radius.circular(16),
            ),
            border: Border.all(
              color: isMine
                  ? const Color(0xFFC4B5FD)
                  : const Color(0xFFE2E8F0),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isMine ? 'You • ${msg.senderRole}' : msg.senderName,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: isMine
                                ? const Color(0xFF312E81)
                                : msg.senderRole.toLowerCase() ==
                                      'lead invigilator'
                                    ? const Color(0xFF92400E)
                                    : const Color(0xFF1E293B),
                          ),
                        ),
                        if (!isMine)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: _roleBgColor(msg.senderRole),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              msg.senderRole,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: _roleTextColor(msg.senderRole),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isMine) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _openMessageOptions(msg),
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: 16,
                          color: Color(0xFF4338CA),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (tag != null) ...[
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: tag.backgroundColor,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tag.borderColor),
                  ),
                  child: Text(
                    tag.displayLabel,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: tag.textColor,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 5),
              Text(
                msg.text,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w500,
                  height: 1.38,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (msg.isEdited) ...[
                    Text(
                      '(edited)',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: isMine
                            ? const Color(0xFF6366F1)
                            : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    _formatTime(msg.createdAt),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: isMine
                          ? const Color(0xFF4338CA)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                  if (isMine) ...[
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.done_all_rounded,
                      size: 13,
                      color: Color(0xFF4338CA),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComposer() {
    final attachedTag = widget.viewModel.attachedTag;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E7FF))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emergency Quick-Tags Strip
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: EmergencyTagType.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final tag = EmergencyTagType.values[index];
                final isSelected = attachedTag == tag;
                return ActionChip(
                  onPressed: () => _openQuickTagTemplate(tag),
                  backgroundColor: isSelected
                      ? const Color(0xFF312E81)
                      : const Color(0xFFEEF2FF),
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF1E1B4B)
                        : const Color(0xFFC7D2FE),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  label: Text(
                    tag.displayLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF312E81),
                    ),
                  ),
                );
              },
            ),
          ),

          if (attachedTag != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFC7D2FE)),
              ),
              child: Row(
                children: [
                  const Text(
                    'EMERGENCY TAG ATTACHED:',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3730A3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      attachedTag.displayLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => widget.viewModel.setAttachedTag(null),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Color(0xFF4338CA),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFC7D2FE)),
                  ),
                  child: TextField(
                    controller: _composerController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _handleSend(),
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText:
                          'Type hall update or tap a quick alert above...',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                height: 44,
                child: ElevatedButton(
                  onPressed: widget.viewModel.isSending ? null : _handleSend,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4338CA),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: widget.viewModel.isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditMessageDialog extends StatefulWidget {
  final String initialText;

  const _EditMessageDialog({required this.initialText});

  @override
  State<_EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<_EditMessageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Color(0xFF312E81),
            child: Icon(Icons.edit_rounded, size: 14, color: Colors.white),
          ),
          SizedBox(width: 8),
          Text(
            'Edit Hall Message',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ],
      ),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        autofocus: true,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFEEF2FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFC7D2FE)),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4338CA),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Save Changes',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
