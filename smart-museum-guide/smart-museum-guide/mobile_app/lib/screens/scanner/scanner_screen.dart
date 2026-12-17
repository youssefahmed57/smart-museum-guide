
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../artifacts/artifact_details_screen.dart';
import '../museums/museum_details_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with TickerProviderStateMixin {
  static const _nfcChannel = MethodChannel('com.example.mobile_app/nfc');

  bool _isScanning = false;
  bool _nfcAvailable = true;
  String? _statusMessage;

  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // Listen for NFC tags pushed by MainActivity via MethodChannel
    _nfcChannel.setMethodCallHandler(_onNfcMethod);
    _checkNfc();
  }

  Future<void> _checkNfc() async {
    // NFC is available if the platform channel exists (Android with NFC hardware)
    setState(() => _nfcAvailable = true);
  }

  Future<dynamic> _onNfcMethod(MethodCall call) async {
    if (call.method == 'onNfcTagDiscovered' && _isScanning && mounted) {
      final String uid = call.arguments as String;
      _handleNfcUid(uid);
    }
  }

  @override
  void dispose() {
    _nfcChannel.setMethodCallHandler(null);
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _startNfcScan() {
    setState(() {
      _isScanning = true;
      _statusMessage = null;
    });
    _pulseController.repeat(reverse: true);
    _rotationController.repeat();
    // Scanning is now passive — MainActivity will push UIDs via MethodChannel
    // when the user taps a physical NFC tag while this screen is active.
  }

  Future<void> _handleNfcUid(String uid) async {
    if (!mounted) return;
    _pulseController.stop();
    _rotationController.stop();

    final appProvider = Provider.of<AppProvider>(context, listen: false);

    // 1. Try local artifact list first (fast path)
    final localArtifact = appProvider.artifacts.cast<Artifact?>().firstWhere(
      (a) => a?.nfcTagId != null && a!.nfcTagId!.toUpperCase() == uid.toUpperCase(),
      orElse: () => null,
    );

    if (localArtifact != null) {
      setState(() { _isScanning = false; _statusMessage = null; });
      _showArtifactFoundDialog(localArtifact, uid);
      return;
    }

    // 2. Fallback: ask the backend
    try {
      final artifact = await appProvider.apiService.identifyByNfc(
        uid,
        lang: appProvider.language == Language.ar ? 'ar' : 'en',
      );
      if (!mounted) return;
      if (artifact != null) {
        setState(() { _isScanning = false; _statusMessage = null; });
        _showArtifactFoundDialog(artifact, uid);
      } else {
        setState(() {
          _isScanning = false;
          _statusMessage = 'لم يتم العثور على معروض مرتبط بهذه العلامة.\nUID: $uid';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _statusMessage = 'خطأ في الاتصال بالسيرفر: $e';
      });
    }
  }


  void _handleMuseumLink(String museumId) async {
    setState(() {
      _isScanning = false;
      _statusMessage = null;
    });

    final appProvider = Provider.of<AppProvider>(context, listen: false);

    // Try to find museum from already-loaded list
    Museum? museum;
    try {
      museum = appProvider.museums.firstWhere((m) => m.id == museumId);
    } catch (_) {
      // Try fetching from API
      try {
        museum = await appProvider.apiService.fetchMuseumById(museumId);
      } catch (_) {}
    }

    if (!mounted) return;

    if (museum != null) {
      _showMuseumFoundDialog(museum);
    } else {
      setState(() {
        _statusMessage = 'Museum not found for ID: $museumId';
      });
    }
  }

  void _showMuseumFoundDialog(Museum museum) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.95),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.museum,
                  color: Color(0xFFD4AF37), size: 60),
            ),
            const SizedBox(height: 16),
            const Text(
              "Museum Detected!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              museum.name.get(appProvider.language),
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MuseumDetailsScreen(museumId: museum!.id),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "View Museum",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showArtifactFoundDialog(Artifact artifact, String tagUid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black.withOpacity(0.95),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success Icon with glow
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.nfc,
                  color: Color(0xFFD4AF37), size: 60),
            ),
            const SizedBox(height: 16),
            const Text(
              "Artifact Detected!",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              artifact.name.get('en'),
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Tag UID: $tagUid',
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 10,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ArtifactDetailsScreen(artifact: artifact),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "View Details",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      "NFC Scanner",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // balance the back button
                ],
              ),
            ),

            // Main content
            Expanded(
              child: Center(
                child: !_nfcAvailable
                    ? _buildNfcUnavailable()
                    : _buildNfcScanner(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNfcUnavailable() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.nfc, size: 80, color: Colors.red.withOpacity(0.6)),
          const SizedBox(height: 24),
          const Text(
            "NFC Not Available",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Your device does not support NFC or NFC is turned off.\nPlease enable NFC in your device settings.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _checkNfc,
            icon: const Icon(Icons.refresh),
            label: const Text("Check Again"),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD4AF37),
              side: const BorderSide(color: Color(0xFFD4AF37)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNfcScanner() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated NFC icon
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulsing rings
                if (_isScanning) ...[
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 180 * _pulseAnimation.value,
                        height: 180 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(
                                0.15 * (2 - _pulseAnimation.value)),
                            width: 2,
                          ),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 140 * _pulseAnimation.value,
                        height: 140 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(
                                0.25 * (2 - _pulseAnimation.value)),
                            width: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ],

                // Rotating arc
                if (_isScanning)
                  AnimatedBuilder(
                    animation: _rotationController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _rotationController.value * 2 * math.pi,
                        child: CustomPaint(
                          size: const Size(160, 160),
                          painter: _ArcPainter(
                            color: const Color(0xFFD4AF37),
                          ),
                        ),
                      );
                    },
                  ),

                // Center circle with NFC icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isScanning
                        ? const Color(0xFFD4AF37).withOpacity(0.15)
                        : const Color(0xFF2A2A2A),
                    border: Border.all(
                      color: const Color(0xFFD4AF37)
                          .withOpacity(_isScanning ? 0.8 : 0.3),
                      width: 2,
                    ),
                    boxShadow: _isScanning
                        ? [
                            BoxShadow(
                              color:
                                  const Color(0xFFD4AF37).withOpacity(0.2),
                              blurRadius: 20,
                              spreadRadius: 5,
                            )
                          ]
                        : [],
                  ),
                  child: Icon(
                    Icons.nfc,
                    size: 48,
                    color: _isScanning
                        ? const Color(0xFFD4AF37)
                        : Colors.white54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Status text
          Text(
            _isScanning
                ? "Waiting for NFC tag..."
                : "Tap to start scanning",
            style: TextStyle(
              color:
                  _isScanning ? const Color(0xFFD4AF37) : Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isScanning
                ? "Hold your phone near an NTAG213 tag\nplaced beside the artifact"
                : "Identify artifacts instantly by tapping\nyour phone on the NFC tag",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          // Error / Status message
          if (_statusMessage != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Scan button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isScanning ? null : _startNfcScan,
              icon: Icon(_isScanning ? Icons.hourglass_top : Icons.nfc),
              label: Text(
                _isScanning ? "Scanning..." : "Start NFC Scan",
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                disabledBackgroundColor:
                    const Color(0xFFD4AF37).withOpacity(0.4),
                disabledForegroundColor: Colors.black54,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter to draw a rotating arc around the NFC icon.
class _ArcPainter extends CustomPainter {
  final Color color;

  _ArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width,
      height: size.height,
    );

    canvas.drawArc(rect, 0, math.pi * 0.7, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
