
import 'package:flutter/material.dart';
import '../camera/hand_camera_view.dart';

class LocalScan extends StatefulWidget {
  const LocalScan({super.key});

  @override
  State<LocalScan> createState() => _LocalScanState();
}

class _LocalScanState extends State<LocalScan> {
  final frames = <List<double>>[];

  bool recording = false;
  bool frontCamera = false;
  bool cameraReady = false;

  int cameraGeneration = 0;

  String? error;

  static const order = String.fromEnvironment('PSL_HAND_ORDER');

  void switchCamera() {
    if (recording) return;

    setState(() {
      frontCamera = !frontCamera;
      cameraGeneration++;
      cameraReady = false;
      frames.clear();
      error = null;
    });
  }

  void receive(List<List<List<double>>> hands) {
    if (!mounted || hands.length != 2) return;

    if (!cameraReady) {
      setState(() {
        cameraReady = true;
      });
    }

    if (!recording) return;

    final ordered =
        order == 'right-left' ? hands.reversed : hands;

    final row = <double>[
      for (final hand in ordered)
        for (final point in hand) ...point
    ];

    if (row.length != 126) return;

    setState(() {
      frames.add(row);
    });

    if (frames.length == 60) {
      recording = false;
      Navigator.pop(context, frames);
    }
  }

  @override
  Widget build(BuildContext context) {
    final generation = cameraGeneration;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local sign recognition'),
        actions: [
          IconButton(
            tooltip: 'Switch camera',
            icon: const Icon(Icons.cameraswitch),
            onPressed: recording ||
                    (!cameraReady && error == null)
                ? null
                : switchCamera,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: HandCameraView(
              key: ValueKey(generation),
              frontCamera: frontCamera,
              onHands: (hands) {
                if (generation == cameraGeneration) {
                  receive(hands);
                }
              },
              onError: (e) {
                if (mounted &&
                    generation == cameraGeneration) {
                  setState(() {
                    error = e;
                    recording = false;
                    cameraReady = false;
                    frames.clear();
                  });
                }
              },
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                frontCamera
                    ? Icons.camera_front
                    : Icons.camera_rear,
              ),
              const SizedBox(width: 8),
              Text(
                frontCamera
                    ? 'Front Camera'
                    : 'Back Camera',
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            error ??
                (!cameraReady
                    ? 'Opening camera...'
                    : 'Captured ${frames.length}/60 frames'),
          ),

          FilledButton(
            onPressed: recording ||
                    error != null ||
                    !cameraReady
                ? null
                : () {
                    setState(() {
                      frames.clear();
                      recording = true;
                    });
                  },
            child: Text(
              recording ? 'Recording...' : 'Record sign',
            ),
          ),

          const Text(
            'Experimental camera mapping; validate against dataset before use.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
