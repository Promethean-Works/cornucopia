import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:camera/camera.dart';

import '../../../core/providers.dart';
import '../../../core/theme/cornucopia_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/open_food_facts_service.dart';
import 'barcode_result_sheet.dart';

enum ScanMode { barcode, receipt }

class DualScannerScreen extends ConsumerStatefulWidget {
  const DualScannerScreen({super.key});

  @override
  ConsumerState<DualScannerScreen> createState() => _DualScannerScreenState();
}

class _DualScannerScreenState extends ConsumerState<DualScannerScreen>
    with SingleTickerProviderStateMixin {
  final _controller = MobileScannerController();
  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  ScanMode _mode = ScanMode.barcode;
  bool _busy = false; // a lookup / OCR run is in progress

  // Multi-photo receipt capture state
  List<String> _capturedImages = [];
  bool _isCapturingReceipt = false;
  CameraFacing _cameraFacing = CameraFacing.back;

  // Camera controller for taking photos without stopping scanner
  CameraController? _cameraController;
  bool _cameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initCameraController();
  }

  Future<void> _initCameraController() async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _cameraInitialized = true);
    } catch (e) {
      // Camera not available, will fall back to image picker
      debugPrint('Camera initialization failed: $e');
    }
  }

  @override
  void dispose() {
    _laser.dispose();
    _controller.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_mode != ScanMode.barcode || _busy) return;
    final code = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (code == null) return;
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    try {
      final item = await ref.read(pantryRepositoryProvider).findByBarcode(code);
      OffProduct? product;
      String? networkError;
      if (item == null) {
        try {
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
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _captureReceipt(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _controller.stop(); // free the camera for the system capture UI
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 95,
      );
      if (picked == null) return;
      final parsed = await ref
          .read(receiptOcrServiceProvider)
          .scanImage(picked.path);
      if (!mounted) return;
      if (parsed.lines.isEmpty) {
        showSnack(
          context,
          'No line items found. Try a flatter, brighter photo of the receipt.',
        );
        return;
      }
      await context.push('/scan/review', extra: parsed);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the receipt: $e');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        try {
          await _controller.start();
        } catch (_) {
          /* camera unavailable; errorBuilder shows why */
        }
      }
    }
  }

  Future<void> _switchCamera() async {
    _cameraFacing = _cameraFacing == CameraFacing.back
        ? CameraFacing.front
        : CameraFacing.back;
    await _controller.switchCamera();

    // Reinitialize camera controller for the new facing
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraInitialized = false;
      await _initCameraControllerForFacing(
        _cameraFacing == CameraFacing.back
            ? CameraLensDirection.back
            : CameraLensDirection.front,
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _initCameraControllerForFacing(
    CameraLensDirection direction,
  ) async {
    try {
      final cameras = await availableCameras();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == direction,
        orElse: () => cameras.first,
      );
      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _cameraInitialized = true);
    } catch (e) {
      debugPrint('Camera initialization failed: $e');
    }
  }

  Future<void> _captureReceiptPhoto() async {
    if (_busy || !_isCapturingReceipt) return;
    if (!_cameraInitialized || _cameraController == null) {
      if (mounted) {
        showSnack(context, 'Camera not ready. Please wait...');
      }
      return;
    }
    setState(() => _busy = true);
    try {
      final file = await _cameraController!.takePicture();
      _capturedImages.add(file.path);
      HapticFeedback.lightImpact();
    } catch (e) {
      if (mounted) showSnack(context, 'Failed to capture photo: $e');
    } finally {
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

      _capturedImages.clear();
      _isCapturingReceipt = false;
      await context.push('/scan/review', extra: combined);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not read the receipt: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelReceiptCapture() async {
    _capturedImages.clear();
    _isCapturingReceipt = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final isReceiptMode = _mode == ScanMode.receipt;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? 'Camera permission is needed to scan. Enable it in system settings.'
                      : 'Camera unavailable (${error.errorCode.name}).',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ),
          // Alignment frame + laser.
          Center(
            child: AnimatedBuilder(
              animation: _laser,
              builder: (_, _) => CustomPaint(
                size: Size(
                  MediaQuery.sizeOf(context).width * 0.78,
                  _mode == ScanMode.barcode ? 220 : 420,
                ),
                painter: _FramePainter(_laser.value),
              ),
            ),
          ),
          // Top bar.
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
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isReceiptMode)
                    IconButton(
                      tooltip: _cameraFacing == CameraFacing.back
                          ? 'Switch to front camera'
                          : 'Switch to back camera',
                      icon: Icon(
                        _cameraFacing == CameraFacing.back
                            ? Icons.camera_rear
                            : Icons.camera_front,
                        color: Colors.white,
                      ),
                      onPressed: _busy ? null : _switchCamera,
                    ),
                  ValueListenableBuilder(
                    valueListenable: _controller,
                    builder: (_, state, _) => IconButton(
                      tooltip: 'Flash',
                      icon: Icon(
                        state.torchState == TorchState.on
                            ? Icons.flash_on
                            : Icons.flash_off,
                        color: Colors.white,
                      ),
                      onPressed: state.torchState == TorchState.unavailable
                          ? null
                          : _controller.toggleTorch,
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
          // Photo count indicator when capturing receipts.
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
          // Bottom panel.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomPanel(
              mode: _mode,
              onMode: (m) {
                if (_isCapturingReceipt) _cancelReceiptCapture();
                setState(() => _mode = m);
              },
              isCapturingReceipt: _isCapturingReceipt,
              capturedCount: _capturedImages.length,
              onShutter: () => _captureReceiptPhoto(),
              onStartCapture: _startReceiptCapture,
              onFinishCapture: _finishReceiptCapture,
              onCancelCapture: _cancelReceiptCapture,
              onGallery: () => _captureReceipt(ImageSource.gallery),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CornucopiaColors.primary.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<ScanMode>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  foregroundColor: CornucopiaColors.canvas,
                  selectedForegroundColor: CornucopiaColors.primary,
                  selectedBackgroundColor: const Color(0xFFE9E2D3),
                  side: BorderSide.none,
                  backgroundColor: Colors.black26,
                ),
                segments: const [
                  ButtonSegment(
                    value: ScanMode.barcode,
                    label: Text('Barcode'),
                    icon: Icon(Icons.qr_code_scanner),
                  ),
                  ButtonSegment(
                    value: ScanMode.receipt,
                    label: Text('Receipt OCR'),
                    icon: Icon(Icons.receipt_long),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (s) => onMode(s.first),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 84,
                child: mode == ScanMode.barcode
                    ? const Center(
                        child: Text(
                          'Point the camera at a product barcode',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    : isCapturingReceipt
                    ? _buildCapturingUI(context)
                    : _buildStartCaptureUI(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStartCaptureUI(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 56),
        const SizedBox(width: 32),
        FilledButton.icon(
          onPressed: onStartCapture,
          icon: const Icon(Icons.add_photo_alternate, size: 28),
          label: const Text(
            'Start Capture',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: CornucopiaColors.canvas,
            foregroundColor: CornucopiaColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(width: 32),
        IconButton.filledTonal(
          iconSize: 26,
          tooltip: 'Pick from gallery',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white12,
            foregroundColor: CornucopiaColors.canvas,
            fixedSize: const Size(56, 56),
          ),
          icon: const Icon(Icons.photo_library_outlined),
          onPressed: onGallery,
        ),
      ],
    );
  }

  Widget _buildCapturingUI(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Cancel button
        IconButton.filledTonal(
          iconSize: 24,
          tooltip: 'Cancel capture',
          style: IconButton.styleFrom(
            backgroundColor: Colors.red.withValues(alpha: 0.3),
            foregroundColor: Colors.redAccent,
            fixedSize: const Size(56, 56),
          ),
          icon: const Icon(Icons.close),
          onPressed: onCancelCapture,
        ),
        const SizedBox(width: 16),
        // Shutter button
        GestureDetector(
          onTap: onShutter,
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: CornucopiaColors.canvas, width: 4),
            ),
            padding: const EdgeInsets.all(6),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE9E2D3),
              ),
              child: Icon(
                Icons.camera_alt,
                color: CornucopiaColors.primary,
                size: 30,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Photo count
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '$capturedCount',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Finish button
        FilledButton.icon(
          onPressed: capturedCount > 0 ? onFinishCapture : null,
          icon: const Icon(Icons.check, size: 24),
          label: const Text(
            'Continue',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: capturedCount > 0
                ? CornucopiaColors.canvas
                : Colors.white24,
            foregroundColor: capturedCount > 0
                ? CornucopiaColors.primary
                : Colors.white54,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sage corner brackets with an animated laser line.
class _FramePainter extends CustomPainter {
  _FramePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9BCBAE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const r = 24.0, len = 48.0;
    final w = size.width, h = size.height;
    Path corner(double x, double y, double dx, double dy) => Path()
      ..moveTo(x, y + dy * len)
      ..lineTo(x, y + dy * r)
      ..quadraticBezierTo(x, y, x + dx * r, y)
      ..lineTo(x + dx * len, y);
    canvas
      ..drawPath(corner(0, 0, 1, 1), paint)
      ..drawPath(corner(w, 0, -1, 1), paint)
      ..drawPath(corner(0, h, 1, -1), paint)
      ..drawPath(corner(w, h, -1, -1), paint);

    final y = 12 + (h - 24) * t;
    canvas.drawRect(
      Rect.fromLTWH(0, y - 14, w, 28),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0x009BCBAE),
            const Color(0x669BCBAE),
            const Color(0x009BCBAE),
          ],
        ).createShader(Rect.fromLTWH(0, y - 14, w, 28)),
    );
    canvas.drawLine(
      Offset(0, y),
      Offset(w, y),
      Paint()
        ..color = const Color(0xFF9BCBAE)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.t != t;
}
