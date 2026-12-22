// Builds the history screen and connects its UI actions.

import 'package:flutter/material.dart';

import 'history_colors.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/app_button.dart';
import '../../models/sign.dart';
import '../../models/scan_history_entry.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.history,
    required this.urdu,
    required this.onOpenSign,
    required this.onRefresh, required this.error, required this.loading,
  });

  final List<ScanHistoryEntry> history;
  final bool urdu;
  final ValueChanged<Sign> onOpenSign;
  final VoidCallback onRefresh;
  final String? error;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrandHeader(),
        const SizedBox(height: 26),
        const Text('History', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        const Text('Recent scans', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (loading) const Center(child: CircularProgressIndicator()),
        if (error != null) Text(error!),
        if (!loading && error == null && history.isEmpty) const Text('No scans yet'),
        for (final entry in history)
          Card(
            color: HistoryColors.resultCard,
            child: ListTile(
              leading: Icon(entry.sign.icon),
              title: Text(urdu ? '${entry.sign.urdu} / ${entry.sign.english}' : '${entry.sign.english} / ${entry.sign.urdu}'),
              subtitle: Text(
                 '${TimeOfDay.fromDateTime(entry.time).format(context)} · ${entry.source == 'recorded_demo' ? 'Recorded demo' : 'Live camera'}',
              ),
              onTap: () => onOpenSign(entry.sign),
            ),
          ),
        const SizedBox(height: 12),
        AppButton(outlined: true, foregroundColor: HistoryColors.action, onPressed: onRefresh, label: 'Refresh history'),
      ],
    );
  }
}
