
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const cameraBridge = MethodChannel('signbright/device');

class HandCameraView extends StatefulWidget {
  const HandCameraView({
    super.key,
    required this.onHands,
    required this.onError,
    this.frontCamera = false,
  });

  final ValueChanged<List<List<List<double>>>> onHands;
  final ValueChanged<String> onError;
  final bool frontCamera;

  @override
  State<HandCameraView> createState() => _HandCameraViewState();
}

class _HandCameraViewState extends State<HandCameraView> {
  StreamSubscription<dynamic>? _subscription;

  void _created(int id) {
    if (!mounted) return;

    _subscription?.cancel();

    _subscription = EventChannel('signbright/landmarks/$id')
        .receiveBroadcastStream()
        .listen((dynamic event) {
      if (!mounted) return;

      final hands = (event as List).map((dynamic hand) {
        return (hand as List).map((dynamic point) {
          return (point as List)
              .map((dynamic value) => (value as num).toDouble())
              .toList();
        }).toList();
      }).toList();

      widget.onHands(hands);
    }, onError: (Object error) {
      if (mounted) {
        widget.onError(
          error is PlatformException
              ? error.message ?? error.code
              : '$error',
        );
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const ColoredBox(
        color: Color(0xFF17362C),
        child: Center(
          child: Text(
            'Live camera requires Android',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return AndroidView(
      viewType: 'signbright/camera',
      creationParams: {
        'frontCamera': widget.frontCamera,
      },
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _created,
    );
  }
}
