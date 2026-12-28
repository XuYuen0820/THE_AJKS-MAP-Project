// Path: lib/features/attendance_record/widgets/attendance_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;
import '../models/attendance_model.dart';
import '../viewmodels/attendance_viewmodel.dart';
import '../../../core/utils/app_colors.dart';

class AttendanceBottomSheet extends StatelessWidget {
  final AttendanceRecord record;
  final AttendanceViewModel viewModel;
  final bool canEdit;

  const AttendanceBottomSheet({
    super.key,
    required this.record,
    required this.viewModel,
    required this.canEdit,
  });

  Future<void> _launchWhatsApp(BuildContext context) async {
    String formatted = record.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (formatted.startsWith('0')) {
      formatted = '6$formatted';
    } else if (!formatted.startsWith('60')) {
      formatted = '60$formatted';
    }
    final url = Uri.parse('https://wa.me/$formatted');
    
    if (await url_launcher.canLaunchUrl(url)) {
      await url_launcher.launchUrl(url, mode: url_launcher.LaunchMode.externalApplication);
    }
  }

  Future<void> _launchSMS(BuildContext context) async {
    final url = Uri.parse('sms:${record.phoneNumber}');
    if (await url_launcher.canLaunchUrl(url)) {
      await url_launcher.launchUrl(url);
    }
  }

  void _handleToggle(BuildContext context) async {
    if (!canEdit) return;
    
    try {
      await viewModel.toggleAttendance(record);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record Success!'), backgroundColor: Color(0xFF16A34A)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final currentRecord = viewModel.allRecords.firstWhere(
          (r) => r.id == record.id, 
          orElse: () => record,
        );
        final isPresent = currentRecord.isPresent;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Seat ${currentRecord.seatNumber}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Text(
                currentRecord.name.toUpperCase(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
              ),
              Text(
                currentRecord.matricNumber,
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const Divider(height: 30),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Status', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B))),
                  Text(
                    isPresent ? 'PRESENT' : 'ABSENT',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isPresent ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              GestureDetector(
                onTap: () => _handleToggle(context),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isPresent ? Colors.transparent : const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            'ABSENT',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isPresent ? const Color(0xFFDC2626) : Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isPresent ? const Color(0xFF16A34A) : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            'PRESENT',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isPresent ? Colors.white : const Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              const Text('Contact Info', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _launchSMS(context),
                      icon: const Icon(Icons.sms_outlined, size: 18),
                      label: const Text('Call via SMS'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _launchWhatsApp(context),
                      icon: const Icon(Icons.chat_outlined, size: 18),
                      label: const Text('Call via WhatsApp'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}