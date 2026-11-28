import 'dart:async';
import 'dart:developer' as dev;

import 'package:camera/camera.dart' as camera;
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Manages optional kitchen camera hardware and periodic JPEG frame capture
/// for Gemini Live API multimodal vision.
class CameraController {
  CameraController({this.frameInterval = const Duration(milliseconds: 1100)});

  final Duration frameInterval;

  camera.CameraController? _controller;
  Timer? _frameTimer;
  bool _isCapturingFrame = false;

  bool get isActive => _controller != null;

  /// Starts the camera and emits periodic JPEG frames to [onFrameCaptured].
  /// Returns `null` on success, or an error message if unavailable/denied.
  Future<String?> start({
    required Future<void> Function(Uint8List jpegBytes) onFrameCaptured,
  }) async {
    try {
      try {
        final status = await Permission.camera.request();
        if (!status.isGranted && !status.isLimited) {
          return 'Camera permission denied';
        }
      } on MissingPluginException {
        // Platform delegates camera permission to the OS / camera plugin.
      } on UnimplementedError {
        // Platform does not implement permission_handler.
      }

      final cameras = await camera.availableCameras();
      if (cameras.isEmpty) {
        return 'No camera detected on this device';
      }

      final preferred = cameras.firstWhere(
        (c) => c.lensDirection == camera.CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final cameraController = camera.CameraController(
        preferred,
        camera.ResolutionPreset.medium,
        enableAudio: false,
      );
      await cameraController.initialize();
      _controller = cameraController;

      _frameTimer?.cancel();
      _frameTimer = Timer.periodic(frameInterval, (_) => unawaited(_captureFrame(onFrameCaptured)));
      return null;
    } catch (e, st) {
      dev.log('Camera start failed', error: e, stackTrace: st);
      await stop();
      return 'Camera unavailable on this device';
    }
  }

  Future<void> _captureFrame(Future<void> Function(Uint8List jpegBytes) onFrameCaptured) async {
    final activeController = _controller;
    if (_isCapturingFrame || activeController == null || !activeController.value.isInitialized) {
      return;
    }
    _isCapturingFrame = true;
    try {
      final file = await activeController.takePicture();
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) {
        await onFrameCaptured(bytes);
      }
    } catch (e) {
      dev.log('Frame capture skipped: $e');
    } finally {
      _isCapturingFrame = false;
    }
  }

  Future<void> stop() async {
    _frameTimer?.cancel();
    _frameTimer = null;
    final activeController = _controller;
    _controller = null;
    if (activeController != null) {
      try {
        await activeController.dispose();
      } catch (_) {}
    }
  }
}
