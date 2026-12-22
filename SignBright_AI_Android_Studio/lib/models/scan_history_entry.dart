// Data definition or helper for scan history entry.

import 'sign.dart';

class ScanHistoryEntry {
  const ScanHistoryEntry({required this.sign, required this.time, this.source = "live_camera"});
  final Sign sign;
  final DateTime time;
  final String source;
}
