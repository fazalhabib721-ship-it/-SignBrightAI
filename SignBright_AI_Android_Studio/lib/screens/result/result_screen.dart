// Builds the result screen and connects its UI actions.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../camera/hand_camera_view.dart';
import '../../models/sign.dart';
import '../../widgets/app_button.dart';
import '../../widgets/content_area.dart';
import '../../widgets/language_toggle.dart';
import '../../widgets/signbright_navigation.dart';
import '../../widgets/word_card.dart';
import 'result_colors.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key, required this.sign, required this.urdu,
    required this.onScanAgain, required this.onFinish,
    required this.onNavigate, required this.sample,
  });

  final Sign sign;
  final bool urdu;
  final VoidCallback onScanAgain;
  final VoidCallback onFinish;
  final ValueChanged<int> onNavigate;
  final bool sample;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late bool urdu = widget.urdu;

  String get word => urdu ? widget.sign.urdu : widget.sign.english;

  void _notice(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _speak() async {
    try {
      final played = await cameraBridge.invokeMethod<bool>('speak',
        {'word': word, 'language': urdu ? 'ur-PK' : 'en'});
      if (played != true) _notice('Speech voice is unavailable on this phone.');
    } on PlatformException {
      _notice('Could not play speech.');
    } on MissingPluginException {
      _notice('Run the Android app to play speech.');
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: word));
    _notice('Word copied');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: BackButton(onPressed: widget.onFinish),
      title: const Text('Back')),
    body: ContentArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.sample) const Center(child: Text('Sample result')),
          const SizedBox(height: 12),
          LanguageToggle(urdu: urdu, onChange: (value) => setState(() => urdu = value)),
          const SizedBox(height: 20),
          WordCard(sign: widget.sign, urdu: urdu,
            backgroundColor: ResultColors.wordCard, iconColor: ResultColors.wordIcon),
          const SizedBox(height: 20),
          AppButton(label: 'Play audio', icon: Icons.volume_up_outlined,
            backgroundColor: ResultColors.action, onPressed: _speak),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10, runSpacing: 8, alignment: WrapAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(onPressed: widget.onScanAgain,
                icon: const Icon(Icons.refresh), label: const Text('Scan again')),
              OutlinedButton.icon(onPressed: _copy,
                icon: const Icon(Icons.copy_outlined), label: const Text('Copy word')),
            ],
          ),
        ],
      ),
    ),
    bottomNavigationBar: SignBrightNavigation(selected: 1, onSelect: widget.onNavigate),
  );
}
