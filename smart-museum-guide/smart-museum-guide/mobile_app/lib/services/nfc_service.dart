import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';
import '../models.dart';

/// Result of an NFC tag scan.
class NfcScanResult {
  final String? museumId;
  final String? tagUid;
  final Uint8List? rawUid;
  final Artifact? artifact;

  NfcScanResult({this.museumId, this.tagUid, this.rawUid, this.artifact});

  bool get isMuseumLink => museumId != null;
  bool get isArtifactTag => artifact != null;
}

/// Service for reading NFC NTAG213 tags
class NfcService {
  List<Artifact> _artifacts = [];

  void setArtifacts(List<Artifact> artifacts) {
    _artifacts = artifacts;
  }

  List<Artifact> get _currentArtifacts => _artifacts;

  Future<bool> isNfcAvailable() async {
    if (kIsWeb) return false;
    try { return await NfcManager.instance.isAvailable(); } catch (_) { return false; }
  }

  String uidToHex(Uint8List uid) {
    return uid.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(':');
  }

  Artifact? findArtifactByNfcTag(String tagUid, String? activeMuseumId) {
    try {
      final artifact = _currentArtifacts.firstWhere(
        (a) => a.nfcTagId != null && a.nfcTagId!.toUpperCase() == tagUid.toUpperCase(),
      );
      
      if (activeMuseumId != null && artifact.museumId != activeMuseumId) {
        print('⚠️ Artifact ${artifact.id} is in museum ${artifact.museumId}, but active museum is $activeMuseumId');
        return null;
      }
      
      return artifact;
    } catch (_) {
      return null;
    }
  }

  String? _extractMuseumIdFromNdef(NfcTag tag) {
    try {
      final ndef = Ndef.from(tag);
      if (ndef == null || ndef.cachedMessage == null) return null;

      for (final record in ndef.cachedMessage!.records) {
        final payload = record.payload;
        if (payload.isEmpty) continue;

        String? url;
        if (record.typeNameFormat == NdefTypeNameFormat.nfcWellknown &&
            record.type.length == 1 && record.type[0] == 0x55) {
          final prefixCode = payload[0];
          final rest = String.fromCharCodes(payload.sublist(1));
          const prefixes = {0x00: '', 0x01: 'http://www.', 0x02: 'https://www.', 0x03: 'http://', 0x04: 'https://'};
          url = '${prefixes[prefixCode] ?? ''}$rest';
        }

        if (record.typeNameFormat == NdefTypeNameFormat.absoluteUri) {
          url = String.fromCharCodes(record.type);
        }

        if (url != null && url.contains('smartmuseum://museum/')) {
          final parts = url.split('smartmuseum://museum/');
          if (parts.length >= 2 && parts[1].isNotEmpty) {
            return parts[1].replaceAll(RegExp(r'[/\s]+$'), '');
          }
        }
      }
    } catch (_) {}
    return null;
  }

  void startNfcSession({
    required Function(NfcScanResult result) onResult,
    required Function(String error) onError,
    String? activeMuseumId,
    Function(String tagUid)? onTagDetected,
  }) {
    if (kIsWeb) { onError('NFC not supported on Web'); return; }
    NfcManager.instance.startSession(
      alertMessage: 'Hold your phone near the NFC tag',
      onDiscovered: (NfcTag tag) async {
        try {
          final museumId = _extractMuseumIdFromNdef(tag);
          if (museumId != null) {
            onResult(NfcScanResult(museumId: museumId));
            if (kIsWeb) return;
    try { NfcManager.instance.stopSession(); } catch (_) {}
            return;
          }

          Uint8List? uid;
          final nfcA = tag.data['nfca'];
          if (nfcA != null && nfcA['identifier'] != null) {
            uid = Uint8List.fromList(List<int>.from(nfcA['identifier']));
          }

          if (uid == null) {
            final miFare = tag.data['mifare'];
            if (miFare != null && miFare['identifier'] != null) {
              uid = Uint8List.fromList(List<int>.from(miFare['identifier']));
            }
          }

          if (uid == null) {
            final ndef = tag.data['ndef'];
            if (ndef != null && ndef['identifier'] != null) {
              uid = Uint8List.fromList(List<int>.from(ndef['identifier']));
            }
          }

          if (uid != null && uid.isNotEmpty) {
            final tagUid = uidToHex(uid);
            final artifact = findArtifactByNfcTag(tagUid, activeMuseumId);
            if (onTagDetected != null) onTagDetected(tagUid);
            onResult(NfcScanResult(tagUid: tagUid, rawUid: uid, artifact: artifact));
          } else {
            onError('Could not read tag.');
          }
        } catch (e) {
          onError('Error: $e');
        } finally {
          if (kIsWeb) return;
    try { NfcManager.instance.stopSession(); } catch (_) {}
        }
      },
      onError: (error) async {
        onError(error.message);
        if (kIsWeb) return;
    try { NfcManager.instance.stopSession(); } catch (_) {}
      },
    );
  }

  void stopNfcSession() {
    if (kIsWeb) return;
    try { NfcManager.instance.stopSession(); } catch (_) {}
  }
}
