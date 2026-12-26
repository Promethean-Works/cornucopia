import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/off_models.dart';
import '../data/photo_cleanup.dart';
import 'barcode_result_sheet.dart';

enum ScanMode { barcode, receipt }

class DualScannerScreen extends ConsumerStatefulWidget {
  const DualScannerScreen({super.key});

  @override
  ConsumerState<DualScannerScreen> createState() => _DualScannerScreenState();
}

class _DualScannerScreenState extends ConsumerState<DualScannerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  ScanMode _mode = ScanMode.barcode;
  bool _busy = false;
  ScanAction _scanAction = ScanAction.add;
  CameraController? _cameraController;
  bool _cameraInitialized = false;
  bool _cameraFailed = false;
  bool _reopenCamera = false;
  Future<void> _cameraQueue = Future.value();
  CameraLensDirection _cameraLensDirection = CameraLensDirection.back;
  BarcodeScanner? _barcodeScanner;

  // Multi-photo receipt capture state
  List<String> _capturedImages = [];
  bool _isCapturingReceipt = false;

  // Barcode detection throttle
  DateTime? _lastBarcodeDetection;
  static const _barcodeThrottle = Duration(milliseconds: 800);
  bool _isStreaming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initScanner();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _laser.dispose();
    _stopBarcodeDetection();
    _cameraController?.dispose();
    _barcodeScanner?.close();
    // Leaving the screen mid-capture must not leave receipt photos behind.
    PhotoCleanup.deleteTemporary(List.of(_capturedImages));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _cameraController;
      if (controller == null || !controller.value.isInitialized) return;
      _stopBarcodeDetection();
      _cameraController = null;
      _reopenCamera = true;
      setState(() => _cameraInitialized = false);
      controller.dispose();
    } else if (state == AppLifecycleState.paused) {
      // Back from Settings, where camera access may have been granted. A
      // permission dialog only makes the app inactive, so it cannot loop here.
      _reopenCamera = true;
    } else if (state == AppLifecycleState.resumed && _reopenCamera) {
      _reopenCamera = false;
      _initCameraController();
    }
  }

  Future<void> _initScanner() async {
    try {
      _barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.all]);
    } catch (e) {
      debugPrint('Scanner init failed: $e');
    }
    await _initCameraController();
  }

  /// (Re)opens the camera. Calls run one after another, so two controllers are
  /// never opened at once.
  Future<void> _initCameraController() =>
      _cameraQueue = _cameraQueue.then((_) => _openCamera());

  Future<void> _openCamera() async {
    if (!mounted) return;
    final old = _cameraController;
    _cameraController = null;
    _isStreaming = false;
    setState(() {
      _cameraInitialized = false;
      _cameraFailed = false;
    });
    CameraController? controller;
    try {
      await old?.dispose();
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == _cameraLensDirection,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        // A receipt strip fills a fraction of the frame and its print is tiny:
        // use every pixel the sensor offers. Barcodes are fine at 720p, which
        // also keeps the live stream light.
        _mode == ScanMode.receipt
            ? ResolutionPreset.max
            : ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isIOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.nv21,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _cameraController = controller;
      setState(() => _cameraInitialized = true);
      _startBarcodeDetection();
    } catch (e) {
      debugPrint('Camera init failed: $e');
      await controller?.dispose();
      if (mounted) setState(() => _cameraFailed = true);
    }
  }

  void _startBarcodeDetection() {
    if (_isStreaming) return;
    if (_mode != ScanMode.barcode ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return;
    }
    _cameraController!.startImageStream(_processCameraImage);
    _isStreaming = true;
  }

  void _stopBarcodeDetection() {
    if (!_isStreaming) return;
    _isStreaming = false;
    _cameraController?.stopImageStream();
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_busy || _mode != ScanMode.barcode) return;
    final now = DateTime.now();
    if (_lastBarcodeDetection != null &&
        now.difference(_lastBarcodeDetection!) < _barcodeThrottle) {
      return;
    }
    _lastBarcodeDetection = now;

    try {
      final inputImage = _cameraImageToInputImage(image);
      if (inputImage == null) return;
      final barcodes = await _barcodeScanner!.processImage(inputImage);
      if (barcodes.isNotEmpty && mounted) {
        final code = barcodes.first.rawValue;
        if (code != null) {
          _onBarcodeDetected(code);
        }
      }
    } catch (e) {
      debugPrint('Barcode detection error: $e');
    }
  }

  InputImage? _cameraImageToInputImage(CameraImage image) {
    final camera = _cameraController!.description;
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    switch (sensorOrientation) {
      case 0:
        rotation = InputImageRotation.rotation0deg;
        break;
      case 90:
        rotation = InputImageRotation.rotation90deg;
        break;
      case 180:
        rotation = InputImageRotation.rotation180deg;
        break;
      case 270:
        rotation = InputImageRotation.rotation270deg;
        break;
      default:
        return null;
    }

    final format = Platform.isIOS
        ? InputImageFormat.bgra8888
        : InputImageFormat.nv21;

    return InputImage.fromBytes(
      bytes: image.planes.fold<Uint8List>(
        Uint8List(0),
        (prev, plane) =>
            Uint8List.fromList(prev.toList() + plane.bytes.toList()),
      ),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Future<void> _onBarcodeDetected(String code) async {
    if (_busy) return;
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    _stopBarcodeDetection();
    try {
      final item = await ref.read(pantryRepositoryProvider).findByBarcode(code);
      OffProduct? product;
      String? networkError;
      if (item == null) {
        try {
          // Without this the first lookup ignores the saved region order.
          await ref.read(openFoodFactsConfigProvider.future);
          product = await ref.read(openFoodFactsServiceProvider).lookup(code);
        } on OffNetworkException catch (e) {
          networkError = e.message;
        }
      }
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => BarcodeResultSheet(
          barcode: code,
          existingItem: item,
          product: product,
          networkError: networkError,
          initialAction: _scanAction,
          onActionChanged: (a) => _scanAction = a,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _startBarcodeDetection();
      }
    }
  }

  Future<void> _switchCamera() async {
    _cameraLensDirection = _cameraLensDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    _stopBarcodeDetection();
    await _initCameraController();
    if (mounted) setState(() {});
  }

  Future<void> _captureReceiptPhoto() async {
    if (_busy || !_isCapturingReceipt || !_cameraInitialized) return;
    setState(() => _busy = true);
    try {
      _stopBarcodeDetection();
      final file = await _cameraController!.takePicture();
      _capturedImages.add(file.path);
      HapticFeedback.lightImpact();
    } catch (e) {
      if (mounted) showSnack(context, 'Failed to capture photo: $e');
    } finally {
      if (_mode == ScanMode.barcode) _startBarcodeDetection();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startReceiptCapture() async {
    if (_busy) return;
    setState(() {
      _isCapturingReceipt = true;
      _capturedImages = [];
      _busy = false;
    });
  }

  Future<void> _finishReceiptCapture() async {
    if (_busy || _capturedImages.isEmpty) return;
    setState(() => _busy = true);
    try {
      final ocrService = ref.read(receiptOcrServiceProvider);
      final combined = await ocrService.scanImages(_capturedImages);

      if (!mounted) return;
      if (combined.lines.isEmpty) {
        showSnack(
          context,
          'No line items found. Try flatter, brighter photos of the receipt.',
        );
        return;
      }

      // The items are read; the photos hold personal data, so drop them now.
      await PhotoCleanup.deleteTemporary(_capturedImages);
      _capturedImages.clear();
      _isCapturingReceipt = false;
      if (mounted) await context.push('/scan/review', extra: combined);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the receipt: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelReceiptCapture() async {
    await PhotoCleanup.deleteTemporary(_capturedImages);
    _capturedImages.clear();
    _isCapturingReceipt = false;
    if (mounted) setState(() {});
  }

  Future<void> _captureReceiptFromGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    var pickedPaths = <String>[];
    try {
      _stopBarcodeDetection();
      final picked = await ImagePicker().pickMultiImage(imageQuality: 95);
      if (picked.isEmpty) return;
      pickedPaths = [for (final image in picked) image.path];
      final parsed = await ref.read(receiptOcrServiceProvider).scanImages([
        for (final image in picked) image.path,
      ]);
      if (!mounted) return;
      if (parsed.lines.isEmpty) {
        showSnack(
          context,
          'No line items found. Try a flatter, brighter photo of the receipt.',
        );
        return;
      }
      // Confirming the review leaves with `go`, so this push never returns:
      // drop the copies now rather than in the finally block.
      await PhotoCleanup.deleteTemporary(pickedPaths);
      if (mounted) await context.push('/scan/review', extra: parsed);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the receipt: $e');
    } finally {
      // The picker's cached copies hold personal data; the originals in the
      // gallery are not touched (see PhotoCleanup).
      await PhotoCleanup.deleteTemporary(pickedPaths);
      if (mounted) setState(() => _busy = false);
      _startBarcodeDetection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final isReceiptMode = _mode == ScanMode.receipt;
    final screenSize = MediaQuery.sizeOf(context);
    final previewAspectRatio = 4 / 3;
    final frameWidth = screenSize.width * 0.85;
    final frameHeight = isReceiptMode
        ? frameWidth * 1.2
        : frameWidth / previewAspectRatio;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          if (_cameraInitialized && _cameraController != null)
            // Fill the screen without stretching the picture.
            ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width:
                      1000 *
                      (MediaQuery.orientationOf(context) == Orientation.portrait
                          ? 1 / _cameraController!.value.aspectRatio
                          : _cameraController!.value.aspectRatio),
                  height: 1000,
                  child: CameraPreview(_cameraController!),
                ),
              ),
            )
          else if (_cameraFailed)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'The camera is not available. Allow camera access in '
                      'your phone settings, or pick receipt photos from the '
                      'gallery.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                    TextButton(
                      onPressed: _initCameraController,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white70),
            ),

          // Alignment frame + laser - centered and sized to match preview
          if (!_cameraFailed)
            Center(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _laser,
                  builder: (_, _) => CustomPaint(
                    size: Size(frameWidth, frameHeight),
                    painter: _FramePainter(_laser.value),
                  ),
                ),
              ),
            ),

          // Top bar
          Positioned(
            top: top + 8,
            left: 16,
            right: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    tooltip: 'Close',
                    onPressed: () => context.pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Cornucopia',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'LibreBaskerville',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isReceiptMode)
                    IconButton(
                      tooltip: _cameraLensDirection == CameraLensDirection.back
                          ? 'Switch to front camera'
                          : 'Switch to back camera',
                      icon: Icon(
                        _cameraLensDirection == CameraLensDirection.back
                            ? Icons.camera_rear
                            : Icons.camera_front,
                        color: Colors.white,
                      ),
                      onPressed: _busy ? null : _switchCamera,
                    ),
                  ValueListenableBuilder(
                    valueListenable: _cameraController ?? ValueNotifier(null),
                    builder: (_, _, _) => IconButton(
                      tooltip: 'Flash',
                      icon: Icon(
                        _cameraController?.value.flashMode == FlashMode.torch
                            ? Icons.flash_on
                            : Icons.flash_off,
                        color: Colors.white,
                      ),
                      onPressed: !_cameraInitialized
                          ? null
                          : () => _cameraController!.setFlashMode(
                              _cameraController!.value.flashMode ==
                                      FlashMode.torch
                                  ? FlashMode.off
                                  : FlashMode.torch,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_busy)
            const ColoredBox(
              color: Color(0x66000000),
              child: Center(child: CircularProgressIndicator()),
            ),

          // Photo count indicator when capturing receipts
          if (_isCapturingReceipt)
            Positioned(
              top: top + 80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_library,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_capturedImages.length} photo${_capturedImages.length == 1 ? '' : 's'} captured',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Bottom panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            // Nothing to press while a receipt is being read.
            child: IgnorePointer(
              ignoring: _busy,
              child: _BottomPanel(
                mode: _mode,
                onMode: (m) async {
                  if (_isCapturingReceipt) _cancelReceiptCapture();
                  final resolutionChanges =
                      (m == ScanMode.receipt) != (_mode == ScanMode.receipt);
                  _stopBarcodeDetection();
                  setState(() {
                    _mode = m;
                    if (resolutionChanges) _cameraInitialized = false;
                  });
                  if (resolutionChanges) {
                    await _initCameraController(); // restarts barcode if needed
                  } else if (m == ScanMode.barcode) {
                    _startBarcodeDetection();
                  }
                },
                isCapturingReceipt: _isCapturingReceipt,
                capturedCount: _capturedImages.length,
                onShutter: () => _captureReceiptPhoto(),
                onStartCapture: _startReceiptCapture,
                onFinishCapture: _finishReceiptCapture,
                onCancelCapture: _cancelReceiptCapture,
                onGallery: _captureReceiptFromGallery,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.mode,
    required this.onMode,
    required this.isCapturingReceipt,
    required this.capturedCount,
    required this.onShutter,
    required this.onStartCapture,
    required this.onFinishCapture,
    required this.onCancelCapture,
    required this.onGallery,
  });

  final ScanMode mode;
  final ValueChanged<ScanMode> onMode;
  final bool isCapturingReceipt;
  final int capturedCount;
  final VoidCallback onShutter;
  final VoidCallback onStartCapture;
  final VoidCallback onFinishCapture;
  final VoidCallback onCancelCapture;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final isBarcode = mode == ScanMode.barcode;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mode selector
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModeButton(
                    label: 'Barcode',
                    icon: Icons.qr_code_scanner,
                    selected: isBarcode,
                    onTap: () => onMode(ScanMode.barcode),
                  ),
                  const SizedBox(width: 12),
                  _ModeButton(
                    label: 'Receipt',
                    icon: Icons.receipt_long,
                    selected: !isBarcode,
                    onTap: () => onMode(ScanMode.receipt),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isBarcode)
                const Text(
                  'Point at a barcode',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                )
              else
                _buildReceiptUI(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptUI(BuildContext context) {
    if (!isCapturingReceipt) {
      return Column(
        children: [
          const Text(
            'Capture receipt photos',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onStartCapture,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Start Capture'),
                style: FilledButton.styleFrom(
                  backgroundColor: CornucopiaColors.sage,
                  foregroundColor: Colors.white,
                ),
              ),
              OutlinedButton.icon(
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('From Gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        Text(
          '$capturedCount photo${capturedCount == 1 ? '' : 's'} captured',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onShutter,
              icon: const Icon(Icons.camera),
              label: const Text('Add Photo'),
              style: FilledButton.styleFrom(
                backgroundColor: CornucopiaColors.sage,
                foregroundColor: Colors.white,
              ),
            ),
            OutlinedButton.icon(
              onPressed: onCancelCapture,
              icon: const Icon(Icons.close),
              label: const Text('Cancel'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white38),
              ),
            ),
            FilledButton.icon(
              onPressed: capturedCount > 0 ? onFinishCapture : null,
              icon: const Icon(Icons.check),
              label: const Text('Done'),
              style: FilledButton.styleFrom(
                backgroundColor: CornucopiaColors.sage,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? CornucopiaColors.sage : Colors.white12,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sage corner brackets with an animated laser line.
class _FramePainter extends CustomPainter {
  _FramePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CornucopiaColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final cornerLength = size.shortestSide * 0.15;
    final radius = 16.0;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(radius, 0)
        ..lineTo(cornerLength, 0)
        ..moveTo(0, radius)
        ..lineTo(0, cornerLength),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - radius, 0)
        ..lineTo(size.width - cornerLength, 0)
        ..moveTo(size.width, radius)
        ..lineTo(size.width, cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(radius, size.height)
        ..lineTo(cornerLength, size.height)
        ..moveTo(0, size.height - radius)
        ..lineTo(0, size.height - cornerLength),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - radius, size.height)
        ..lineTo(size.width - cornerLength, size.height)
        ..moveTo(size.width, size.height - radius)
        ..lineTo(size.width, size.height - cornerLength),
      paint,
    );

    // Laser line
    final laserY = size.height * progress;
    final laserPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          CornucopiaColors.sage.withValues(alpha: 0.0),
          CornucopiaColors.sage,
          CornucopiaColors.sage.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, laserY, size.width, 2))
      ..strokeWidth = 2;

    canvas.drawLine(Offset(0, laserY), Offset(size.width, laserY), laserPaint);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
