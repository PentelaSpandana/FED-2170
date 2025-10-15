// capture_screen.dart

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CaptureScreen extends StatefulWidget {
  final Function(XFile) onCapture;

  CaptureScreen({required this.onCapture});

  @override
  _CaptureScreenState createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _controller;
  bool _isRecording = false;
  late List<CameraDescription> cameras;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    cameras = await availableCameras();
    final back = cameras.firstWhere((cam) => cam.lensDirection == CameraLensDirection.back);
    _controller = CameraController(back, ResolutionPreset.high, enableAudio: true);
    await _controller?.initialize();
    setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void onRecordButtonPressed() async {
    if (_controller == null) return;
    if (!_controller!.value.isRecordingVideo) {
      setState(() => _isRecording = true);
      final file = await _controller!.startVideoRecording();
      // wait for stop
    } else {
      final XFile file = await _controller!.stopVideoRecording();
      setState(() => _isRecording = false);
      widget.onCapture(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(_controller!),
          // Overlay guides
          Positioned.fill(
            child: CustomPaint(
              painter: GuideOverlayPainter(),
            ),
          ),
          // Controls
          Positioned(
            bottom: 50,
            left: 0, right: 0,
            child: Center(
              child: FloatingActionButton(
                backgroundColor: _isRecording ? Colors.red : Colors.white,
                onPressed: () => onRecordButtonPressed(),
                child: Icon(_isRecording ? Icons.stop : Icons.fiber_manual_record, color: _isRecording ? Colors.white : Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// You'd define GuideOverlayPainter to draw frame, markers etc.
class GuideOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // e.g. draw rectangle in center, guidelines
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = Rect.fromCenter(center: size.center(Offset.zero), width: size.width * 0.8, height: size.height * 0.8);
    canvas.drawRect(rect, paint);
    // more markers
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
