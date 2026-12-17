import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart';
import '../artifacts/artifact_details_screen.dart';
import '../artifacts/nfc_scan_bottom_sheet.dart';

// Dummy artifact data removed

class MuseumMapScreen extends StatefulWidget {
  const MuseumMapScreen({super.key});

  @override
  State<MuseumMapScreen> createState() => _MuseumMapScreenState();
}

class _MuseumMapScreenState extends State<MuseumMapScreen> {
  bool _showPath = false;
  String? _nearestArtifactId;

  List<Artifact> _getArtifacts(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    return appProvider.artifacts.where((a) => a.museumId == appProvider.activeMuseumId).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateNearest();
    });
  }

  void _calculateNearest() {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final artifacts = _getArtifacts(context);
    for (final a in artifacts) {
      if (!appProvider.visitedArtifactIds.contains(a.id)) {
        setState(() => _nearestArtifactId = a.id);
        return;
      }
    }
    setState(() => _nearestArtifactId = null);
  }

  void _onPinTap(Artifact artifact) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.markArtifactVisited(artifact.id);
    _calculateNearest();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArtifactDetailsScreen(artifact: artifact),
      ),
    ).then((_) {
      _calculateNearest();
    });
  }

  // Action Buttons
  void _startNfcScan() {
    Artifact? targetArtifact;
    if (_nearestArtifactId != null) {
      final artifacts = _getArtifacts(context);
      targetArtifact = artifacts.firstWhere((a) => a.id == _nearestArtifactId, orElse: () => artifacts.first);
    }
    NfcScanBottomSheet.show(context, artifact: targetArtifact);
  }

  void _showArtifactDetectedSheet(Artifact artifact) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final isAr = appProvider.language == Language.ar;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 48),
            const SizedBox(height: 16),
            Text(
              isAr ? 'تم التعرف على القطعة' : 'Artifact Recognized',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isAr ? artifact.name.ar : artifact.name.en,
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${isAr ? "الموقع:" : "Location:"} ${artifact.locationInMuseum ?? ""}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _onPinTap(artifact);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isAr ? 'عرض التفاصيل' : 'View Details',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
    final appProvider = Provider.of<AppProvider>(context);
    final isAr = appProvider.language == Language.ar;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Map section
          _buildMapSection(context, isAr),

          // Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.wifi_tethering,
                    label: isAr ? 'NFC' : 'NFC',
                    onTap: _startNfcScan,
                    filled: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.location_on,
                    label: isAr ? 'الأقرب لي' : 'Nearest',
                    onTap: () {
                      _calculateNearest();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isAr ? 'تم تحديد أقرب قطعة' : 'Nearest artifact highlighted'),
                          backgroundColor: const Color(0xFF2A2A2A),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: _showPath ? Icons.close : Icons.route,
                    label: isAr ? 'مسار الجولة' : 'Tour Path',
                    filled: _showPath,
                    onTap: () => setState(() => _showPath = !_showPath),
                  ),
                ),
              ],
            ),
          ),

          // Suggested path list
          if (_showPath) _buildSuggestedPath(isAr),

          // Legend
          _buildLegend(isAr),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMapSection(BuildContext context, bool isAr) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 380,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFD4AF37).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            // Map background — using a gradient + grid pattern as placeholder
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1A1A2E),
                    Color(0xFF16213E),
                    Color(0xFF0F3460),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: _MapGridPainter(),
                child: const SizedBox.expand(),
              ),
            ),

            // Museum label
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.museum,
                        color: Color(0xFFD4AF37), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      isAr ? 'خريطة المتحف' : 'Museum Floor Plan',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Room outlines (decorative)
            ..._buildRoomOutlines(),

            // Artifact Pins
            ..._getArtifacts(context).map((a) => _buildPin(a, isAr)),

            // Path lines (when toggled)
            if (_showPath) CustomPaint(
              painter: _PathPainter(_getArtifacts(context)),
              child: const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRoomOutlines() {
    return [
      // Room 1
      Positioned(
        left: 20,
        top: 40,
        child: Container(
          width: 140,
          height: 100,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text('Hall A', style: TextStyle(color: Colors.white12, fontSize: 10)),
          ),
        ),
      ),
      // Room 2
      Positioned(
        right: 20,
        top: 40,
        child: Container(
          width: 130,
          height: 100,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text('Hall B', style: TextStyle(color: Colors.white12, fontSize: 10)),
          ),
        ),
      ),
      // Room 3
      Positioned(
        left: 40,
        top: 170,
        child: Container(
          width: 200,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text('Main Gallery', style: TextStyle(color: Colors.white12, fontSize: 10)),
          ),
        ),
      ),
      // Room 4
      Positioned(
        left: 20,
        bottom: 40,
        child: Container(
          width: 120,
          height: 90,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text('Hall C', style: TextStyle(color: Colors.white12, fontSize: 10)),
          ),
        ),
      ),
      // Room 5
      Positioned(
        right: 20,
        bottom: 40,
        child: Container(
          width: 130,
          height: 90,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Center(
            child: Text('Hall D', style: TextStyle(color: Colors.white12, fontSize: 10)),
          ),
        ),
      ),
    ];
  }

  Widget _buildPin(Artifact artifact, bool isAr) {
    final appProvider = Provider.of<AppProvider>(context);
    final visited = appProvider.visitedArtifactIds.contains(artifact.id);
    final isNear = _nearestArtifactId == artifact.id && !visited;

    final hash1 = artifact.id.hashCode.abs();
    final hash2 = (artifact.id.hashCode * 31).abs();
    final x = 0.15 + (hash1 % 70) / 100.0; 
    final y = 0.15 + (hash2 % 70) / 100.0;

    Color pinColor = Colors.white; // Default unvisited
    IconData pinIcon = Icons.location_on;
    
    if (visited) {
      pinColor = const Color(0xFF4CAF50);
      pinIcon = Icons.check;
    } else if (isNear) {
      pinColor = const Color(0xFF2196F3);
    }

    return Positioned(
      left: x * (MediaQuery.of(context).size.width - 32) - 18,
      top: y * 380 - 18,
      child: GestureDetector(
        onTap: () => _onPinTap(artifact),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pin marker
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isNear ? 42 : 36,
              height: isNear ? 42 : 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pinColor,
                border: Border.all(color: Colors.black, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: pinColor.withOpacity(isNear ? 0.8 : 0.4),
                    blurRadius: isNear ? 16 : 8,
                    spreadRadius: isNear ? 4 : 1,
                  ),
                ],
              ),
              child: Icon(
                pinIcon,
                color: Colors.black,
                size: isNear ? 22 : 18,
              ),
            ),
            const SizedBox(height: 2),
            // Name label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.75),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isAr ? artifact.name.ar.split(' ').take(2).join(' ') : artifact.name.en.split(' ').take(2).join(' '),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: filled
              ? const Color(0xFFD4AF37).withOpacity(0.2)
              : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFD4AF37).withOpacity(filled ? 0.6 : 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFD4AF37), size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestedPath(bool isAr) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD4AF37).withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route, color: Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Text(
                isAr ? 'المسار المقترح' : 'Suggested Path',
                style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(_getArtifacts(context).length, (index) {
            final artifactsList = _getArtifacts(context);
            final artifact = artifactsList[index];
            final appProvider = Provider.of<AppProvider>(context);
            final visited = appProvider.visitedArtifactIds.contains(artifact.id);
            final isCurrent = !visited &&
                !appProvider.visitedArtifactIds.contains(artifact.id) &&
                (index == 0 ||
                    appProvider.visitedArtifactIds.contains(artifactsList[index - 1].id));

            return GestureDetector(
              onTap: () => _onPinTap(artifact),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    // Step number / check
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: visited
                            ? const Color(0xFF4CAF50)
                            : isCurrent
                                ? const Color(0xFFD4AF37)
                                : Colors.white10,
                        border: isCurrent
                            ? Border.all(
                                color: const Color(0xFFD4AF37), width: 2)
                            : null,
                      ),
                      child: Center(
                        child: visited
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 16)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color:
                                      isCurrent ? Colors.black : Colors.white54,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Connector line
                    if (index < artifactsList.length - 1)
                      Container(
                        width: 0,
                        height: 0,
                      ),

                    // Stop info
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? const Color(0xFFD4AF37).withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: isCurrent
                              ? Border.all(
                                  color:
                                      const Color(0xFFD4AF37).withOpacity(0.3))
                              : null,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${isAr ? 'المحطة' : 'Stop'} ${index + 1}: ${isAr ? artifact.name.ar : artifact.name.en}',
                                    style: TextStyle(
                                      color: visited
                                          ? Colors.white38
                                          : Colors.white,
                                      fontSize: 13,
                                      fontWeight: isCurrent
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      decoration: visited
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  Text(
                                    artifact.locationInMuseum ?? '',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.4),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white24,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLegend(bool isAr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLegendItem(
            color: Colors.white,
            label: isAr ? 'لم تُزَر' : 'Unvisited',
          ),
          const SizedBox(width: 12),
          _buildLegendItem(
            color: const Color(0xFF2196F3),
            label: isAr ? 'الأقرب' : 'Nearest',
          ),
          const SizedBox(width: 12),
          _buildLegendItem(
            color: const Color(0xFF4CAF50),
            label: isAr ? 'مكتمل' : 'Visited',
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// Grid pattern painter for the map background
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 0.5;

    // Draw grid
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Path line painter connecting pins
class _PathPainter extends CustomPainter {
  final List<Artifact> artifacts;
  _PathPainter(this.artifacts);

  @override
  void paint(Canvas canvas, Size size) {
    if (artifacts.length < 2) return;

    final paint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dashPaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < artifacts.length - 1; i++) {
      final hash1 = artifacts[i].id.hashCode.abs();
      final hash2 = (artifacts[i].id.hashCode * 31).abs();
      final x1 = 0.15 + (hash1 % 70) / 100.0;
      final y1 = 0.15 + (hash2 % 70) / 100.0;
      
      final nextHash1 = artifacts[i+1].id.hashCode.abs();
      final nextHash2 = (artifacts[i+1].id.hashCode * 31).abs();
      final x2 = 0.15 + (nextHash1 % 70) / 100.0;
      final y2 = 0.15 + (nextHash2 % 70) / 100.0;

      final start = Offset(x1 * size.width, y1 * size.height);
      final end = Offset(x2 * size.width, y2 * size.height);

      // Draw dashed line
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..lineTo(end.dx, end.dy);

      canvas.drawPath(path, dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// NFC Scan Overlay Component
class _NfcScanOverlay extends StatefulWidget {
  const _NfcScanOverlay();

  @override
  State<_NfcScanOverlay> createState() => _NfcScanOverlayState();
}

class _NfcScanOverlayState extends State<_NfcScanOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _simulateScan();
  }

  void _simulateScan() async {
    // Haptic feedback loop
    for (int i = 0; i < 3; i++) {
      if (_isDisposed) return;
      await Future.delayed(const Duration(milliseconds: 800));
      if (!_isDisposed) {
        HapticFeedback.lightImpact();
      }
    }
    
    if (_isDisposed) return;
    HapticFeedback.heavyImpact();
    
    // Pick the nearest artifact to "scan"
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final artifacts = appProvider.artifacts.where((a) => a.museumId == appProvider.activeMuseumId).toList();
    
    String? targetId = artifacts.isNotEmpty ? artifacts.first.id : null;
    for (final a in artifacts) {
      if (!appProvider.visitedArtifactIds.contains(a.id)) {
        targetId = a.id;
        break;
      }
    }

    if (targetId != null) {
      Navigator.pop(context, targetId);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Provider.of<AppProvider>(context).language == Language.ar;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD4AF37).withOpacity(0.1 + (_controller.value * 0.2)),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withOpacity(_controller.value),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.wifi_tethering,
                  size: 64,
                  color: const Color(0xFFD4AF37).withOpacity(0.5 + (_controller.value * 0.5)),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            isAr ? 'جاري البحث عن قطعة...' : 'Searching for artifact...',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isAr ? 'قرب هاتفك من القطعة الأثرية' : 'Bring your phone close to the artifact',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(isAr ? 'إيقاف المسح' : 'Stop Scan'),
          ),
        ],
      ),
    );
  }
}
