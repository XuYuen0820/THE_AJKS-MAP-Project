// Path: lib/core/utils/section_label_helper.dart
String formatSectionWithVenue(String section, String hallType) {
  final clean = section.trim();
  final padded = clean.padLeft(2, '0');
  switch (hallType.toUpperCase()) {
    case 'BT':
      return 'SEC $padded - ${clean == '6' ? 'BT 2' : 'BT 1'}';
    case 'MPK':
      return 'SEC $padded - ${clean == '2' ? 'MPK 2' : 'MPK 1'}';
    case 'DK':
    default:
      return 'SEC $padded - DK 1';
  }
}
