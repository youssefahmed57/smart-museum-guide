
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models.dart';
import '../../mock_data.dart' as mock;
import '../artifacts/artifact_details_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController();
  late AnimationController _animController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
      if (_isProcessing) return;
      final List<Barcode> barcodes = capture.barcodes;
      
      if (barcodes.isNotEmpty) {
          setState(() => _isProcessing = true);
          final code = barcodes.first.rawValue;
          
          // Simulation: In real life, code would be artifact ID.
          // For demo, we just pick a random artifact or "Narmer Palette" if it matches specific QR.
          
          await Future.delayed(const Duration(milliseconds: 500)); // UI feedback delay
          
          if (!mounted) return;
          
          // Find artifact (Mock lookup logic)
          // Ideally: mock.artifacts.firstWhere((a) => a.id == code, orElse: ...)
          // We will always show Narmer Palette for demo impressiveness if code is invalid
          final artifact = mock.artifacts.first; 

          showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                  backgroundColor: Colors.black.withOpacity(0.9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFD4AF37))),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                          const Icon(Icons.check_circle, color: Color(0xFFD4AF37), size: 60),
                          const SizedBox(height: 16),
                          const Text("Artifact Detected!", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(artifact.name.get(Language.en), style: const TextStyle(color: Colors.white70)),
                          const SizedBox(height: 24),
                          ElevatedButton(
                              onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => ArtifactDetailsScreen(artifact: artifact)));
                              },
                              child: const Text("View Details")
                          )
                      ],
                  ),
              )
          ).then((_) => setState(() => _isProcessing = false));
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
            children: [
                MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                ),
                
                // Overlay
                Container(
                    decoration: ShapeDecoration(
                        shape: QrScannerOverlayShape(
                            borderColor: const Color(0xFFD4AF37),
                            borderRadius: 10,
                            borderLength: 30,
                            borderWidth: 10,
                            cutOutSize: 300
                        )
                    ),
                ),
                
                // Animated Laser Line
                AnimatedBuilder(
                    animation: _animController,
                    builder: (context, child) {
                        return Positioned(
                            top: MediaQuery.of(context).size.height * 0.3 + (_animController.value * 300),
                            left: 40,
                            right: 40,
                            child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                    color: Colors.red,
                                    boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)]
                                ),
                            ),
                        );
                    }
                ),

                // Top Bar
                Positioned(
                    top: 50,
                    left: 20,
                    child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                    )
                ),
                
                Positioned(
                    top: 50,
                    right: 20,
                    child: IconButton(
                        icon: ValueListenableBuilder(
                            valueListenable: _controller.torchState,
                            builder: (context, state, child) {
                                return Icon(state == TorchState.on ? Icons.flash_on : Icons.flash_off, color: Colors.white);
                            },
                        ),
                        onPressed: () => _controller.toggleTorch(),
                    )
                ),

                const Positioned(
                    bottom: 50,
                    left: 0, 
                    right: 0,
                    child: Text(
                        "Point at an artifact or QR code",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                    )
                )
            ],
        )
    );
  }
}

// Helper class for overlay shape (simplified version of library one if needed, or stick to library provided)
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderRadius = 0,
    this.borderLength = 40,
    this.borderWidth = 10,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    double width = rect.width;
    double height = rect.height;
    double cutOutWidth = cutOutSize;
    double cutOutHeight = cutOutSize;

    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, width, height))
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: rect.center,
            width: cutOutWidth,
            height: cutOutHeight,
          ),
          Radius.circular(borderRadius),
        ),
      )
      ..fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
      final paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
      
      // Draw corners logic omitted for brevity in this single file tool, 
      // but standard overlay usually provided by library. 
      // Simplified: Just drawing the rect border for now.
      canvas.drawRect(
          Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize), 
          paint
      );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderRadius: borderRadius,
      borderLength: borderLength,
      borderWidth: borderWidth,
      cutOutSize: cutOutSize,
    );
  }
}
