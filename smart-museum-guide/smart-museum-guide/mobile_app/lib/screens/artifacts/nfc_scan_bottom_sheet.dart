import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../models.dart';
import '../../providers/app_provider.dart';
import '../../services/nfc_service.dart';
import 'artifact_details_screen.dart';

class NfcScanBottomSheet extends StatefulWidget {
  final Artifact? targetArtifact; // Mocked detected artifact

  const NfcScanBottomSheet({super.key, this.targetArtifact});

  static void show(BuildContext context, {Artifact? artifact}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NfcScanBottomSheet(targetArtifact: artifact),
    );
  }

  @override
  State<NfcScanBottomSheet> createState() => _NfcScanBottomSheetState();
}

class _NfcScanBottomSheetState extends State<NfcScanBottomSheet> {
  bool _isDetecting = true;
  Artifact? _detectedArtifact;
  final NfcService _nfcService = NfcService();
  bool _nfcAvailable = false;
  NfcScanResult? _lastScanResult;
  String? _debugError;

  @override
  void initState() {
    super.initState();
    _startDetectionSequence();
  }

  @override
  void dispose() {
    if (_nfcAvailable) {
      _nfcService.stopNfcSession();
    }
    super.dispose();
  }

  Future<void> _startDetectionSequence() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final artifacts = provider.artifacts.where((a) => a.museumId == provider.activeMuseumId).toList();
    _nfcService.setArtifacts(artifacts);

    _nfcAvailable = await _nfcService.isNfcAvailable();

    if (_nfcAvailable) {
      _nfcService.startNfcSession(
        activeMuseumId: provider.activeMuseumId,
        onResult: (result) async {
          if (result.isArtifactTag) {
            try {
              if (await Vibration.hasVibrator() ?? false) {
                Vibration.vibrate(duration: 50, amplitude: 128);
              }
            } catch (_) {}
            
            if (mounted) {
              setState(() {
                _isDetecting = false;
                _detectedArtifact = result.artifact;
                _lastScanResult = result;
              });
            }
          } else {
            if (mounted) {
              setState(() {
                _isDetecting = false;
                _detectedArtifact = null;
                _lastScanResult = result;
                _debugError = 'Tag scanned but no artifact matched.';
              });
            }
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _isDetecting = false;
              _detectedArtifact = null;
              _debugError = error;
            });
          }
        },
      );
    } else {
      // Fallback
      // 1. Trigger vibration and sound (simulated)
      try {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 100);
        }
      } catch (_) {}

      // 2. Wait 2-3 seconds for "scanning"
      await Future.delayed(const Duration(seconds: 2));

      // 3. Second vibration to indicate success
      try {
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 50, amplitude: 128);
        }
      } catch (_) {}

      // 4. Transition state
      if (mounted) {
        setState(() {
          _isDetecting = false;
          _detectedArtifact = widget.targetArtifact;
        });
        if (_detectedArtifact == null) {
          final undiscovered = artifacts.where((a) => !provider.visitedArtifactIds.contains(a.id)).toList();
          if (undiscovered.isNotEmpty) {
            setState(() {
              _detectedArtifact = undiscovered.first;
            });
          } else if (artifacts.isNotEmpty) {
            setState(() {
              _detectedArtifact = artifacts.first;
            });
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Provider.of<AppProvider>(context).language == Language.ar;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            if (_isDetecting)
              _buildScanningState(isAr)
            else if (_detectedArtifact != null)
              _buildDetectedState(context, _detectedArtifact!, isAr)
            else
              _buildErrorState(isAr),
            
            const SizedBox(height: 16),
            _buildDebugPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildDebugPanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.yellowAccent.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🛠 NFC Debug Panel', style: TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('NFC Hardware Available: $_nfcAvailable', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          if (_lastScanResult != null) ...[
            Text('Raw UID (bytes): ${_lastScanResult!.rawUid ?? "N/A"}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text('Hex UID (Searched): ${_lastScanResult!.tagUid ?? "N/A"}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text('Matched Artifact ID: ${_lastScanResult!.artifact?.id ?? "None"}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text('Matched Artifact Name: ${_lastScanResult!.artifact?.name.en ?? "None"}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
          if (_debugError != null)
            Text('Error: $_debugError', style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildScanningState(bool isAr) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pulsing Lottie/Icon
        SizedBox(
          height: 120,
          child: Lottie.network(
            'https://lottie.host/e06b3a32-9c3a-4467-bc5b-44cb7b876fc1/517f6M40k7.json', // Sample scanning lottie
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.nfc_rounded,
                size: 80,
                color: const Color(0xFFD4AF37),
              ).animate(onPlay: (controller) => controller.repeat())
               .shimmer(duration: 1500.ms, color: Colors.white54)
               .scaleXY(begin: 0.9, end: 1.1, duration: 1.seconds, curve: Curves.easeInOutSine)
               .then()
               .scaleXY(begin: 1.1, end: 0.9, duration: 1.seconds, curve: Curves.easeInOutSine);
            },
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isAr ? 'جاري البحث عن القطعة...' : 'Searching for artifact...',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ).animate(onPlay: (controller) => controller.repeat())
         .fadeIn(duration: 800.ms).then().fadeOut(duration: 800.ms),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDetectedState(BuildContext context, Artifact artifact, bool isAr) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Artifact Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFF1A1A1A),
                image: artifact.images.isNotEmpty
                    ? DecorationImage(
                        image: artifact.images.first.startsWith('http')
                            ? NetworkImage(artifact.images.first) as ImageProvider
                            : AssetImage(artifact.images.first),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: artifact.images.isEmpty
                  ? const Icon(Icons.museum, color: Colors.white24, size: 32)
                  : null,
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artifact.name.get(isAr ? Language.ar : Language.en),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.history_toggle_off, color: Color(0xFFD4AF37), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        // Mock Era for now
                        isAr ? '١٢٧٩–١٢١٣ ق.م' : '1279–1213 BC',
                        style: TextStyle(
                          color: const Color(0xFFD4AF37).withOpacity(0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    artifact.description.get(isAr ? Language.ar : Language.en),
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Actions
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArtifactDetailsScreen(artifact: artifact, autoPlayAudio: true),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded, color: Colors.black),
                label: Text(
                  isAr ? 'استماع سريع' : 'Quick Listen',
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArtifactDetailsScreen(artifact: artifact, autoPlayAudio: false),
                    ),
                  );
                },
                icon: const Icon(Icons.visibility_rounded, color: Colors.white),
                label: Text(
                  isAr ? 'التفاصيل' : 'View Details',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: Colors.white.withOpacity(0.2)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOutQuad);
  }

  Widget _buildErrorState(bool isAr) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          isAr ? 'لم يتم العثور على القطعة' : 'Artifact not found',
          style: const TextStyle(color: Colors.redAccent, fontSize: 16),
        ),
      ),
    );
  }
}
