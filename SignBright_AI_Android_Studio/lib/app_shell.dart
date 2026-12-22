// Owns navigation, permission flow, current language and inference result handling.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models/scan_history_entry.dart';
import 'models/sign.dart';
import 'services/paksign_api.dart';
import 'screens/camera_permission/camera_permission_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/result/result_screen.dart';
import 'screens/sign_details/sign_details_screen.dart';
import 'screens/sign_library/sign_library_screen.dart';
import 'widgets/content_area.dart';
import 'widgets/signbright_navigation.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  bool urdu = false;
  String query = '';
  bool practiceLibrary = false;
  bool openingScan = false;
  bool permissionExplained = false;
  List<ScanHistoryEntry> history = [];

  bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool loadingHistory = false;
  String? historyError;
  bool demoBusy = false;

  Future<void> _loadHistory() async {
    if (loadingHistory) return;
    setState(() {
      loadingHistory = true;
      historyError = null;
    });
    try {
      final entries = await pakSignApi.history();
      if (mounted) setState(() => history = entries);
    } catch (error) {
      if (mounted) setState(() => historyError = error.toString());
    } finally {
      if (mounted) setState(() => loadingHistory = false);
    }
  }

  void _message(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void chooseTab(int index) {
    if (index == 1) {
      startScan();
    } else {
      setState(() {
        tab = index;
        practiceLibrary = false;
      });
      if (index == 3) _loadHistory();
    }
  }

  void _openLibrary({bool practice = false}) => setState(() {
    practiceLibrary = practice;
    tab = 2;
  });

  Future<void> startScan([Sign? practice]) async {
    if (!isAndroid) {
      _message('Open the app on an Android phone for live scanning.');
      return;
    }
    if (openingScan) return;
    openingScan = true;
    try {
      if (!permissionExplained) {
        final proceed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (routeContext) => CameraPermissionScreen(
            onContinue: () => Navigator.pop(routeContext, true),
          )),
        );
        if (!mounted || proceed != true) return;
        permissionExplained = true;
      }
      _message('Record one short sign. Prediction runs on your phone.');
      final sign = await pakSignApi.recordAndPredict(context);
      if (!mounted) return;
      if (practice != null && sign.label != practice.label) {
        _message('Detected ${sign.english}. Try ${practice.english} again.');
        return;
      }
      openingScan = false;
      await _showResult(sign);
    } catch (error) {
      _message(error.toString());
    } finally {
      openingScan = false;
    }
  }

  Future<void> _recordedDemo({bool save = false}) async {
    if (demoBusy) return;
    demoBusy = true;
    try {
      final sign = await pakSignApi.demo(save: save);
      if (mounted) await _showResult(sign, sample: true);
    } catch (error) {
      _message(error.toString());
    } finally {
      demoBusy = false;
    }
  }

  Future<void> _showResult(Sign sign, {bool sample = false}) async {
    final action = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (routeContext) => ResultScreen(
        sign: sign,
        urdu: urdu,
        sample: sample,
        onScanAgain: () => Navigator.pop(routeContext, 1),
        onFinish: () => Navigator.pop(routeContext),
        onNavigate: (index) => Navigator.pop(routeContext, index),
      )),
    );
    if (mounted && action != null) chooseTab(action);
  }

  Future<void> showSign(Sign sign) async {
    if (practiceLibrary) {
      await startScan(sign);
      return;
    }
    final action = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (routeContext) => SignDetailsScreen(
        sign: sign, urdu: urdu,
        onPreview: () => Navigator.pop(routeContext, 'preview'),
      )),
    );
    if (!mounted) return;
    if (action == 'practice') await startScan(sign);
    if (action == 'preview') await _showResult(sign, sample: true);
  }

  @override
  Widget build(BuildContext context) {
    final content = switch (tab) {
      2 => SignLibraryScreen(
        query: query,
        practice: practiceLibrary,
        onSearchChanged: (value) => setState(() => query = value),
        onOpenSign: showSign,
      ),
      3 => HistoryScreen(
        history: history, urdu: urdu,
        onOpenSign: (sign) => _showResult(sign), onRefresh: _loadHistory, error: historyError, loading: loadingHistory,
      ),
      _ => HomeScreen(
        urdu: urdu, onStartScan: () => startScan(),
        onLanguageChanged: (value) => setState(() => urdu = value),
        onLibrary: () => _openLibrary(),
        onPractice: () => _openLibrary(practice: true),
      ),
    };
    return Scaffold(
      body: ContentArea(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          content,
          if (tab == 0)
            TextButton(onPressed: () => _recordedDemo(), child: const Text('Run recorded model demo')),
          if (tab == 0)
            TextButton(onPressed: () => _recordedDemo(save: true), child: const Text('Run demo and save to Supabase')),
        ],
      )),
      bottomNavigationBar: SignBrightNavigation(selected: tab, onSelect: chooseTab),
    );
  }
}
