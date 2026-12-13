import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:niscala/core/api/http_providers.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/detail_app_bar.dart';
import 'package:niscala/core/widgets/form_widgets.dart';

const _legacyHosts = String.fromEnvironment('INVITATION_SCAN_LEGACY_HOSTS');

final invitationScanHostsProvider = Provider<Set<String>>((ref) {
  final apiHost = Uri.tryParse(ref.watch(apiBaseUrlProvider))?.host ?? '';
  return {
    for (final host in [apiHost, ..._legacyHosts.split(',')])
      if (host.trim().isNotEmpty) host.trim().toLowerCase(),
  };
});

final invitationScannerProvider =
    Provider<Future<String?> Function(BuildContext)>(
      (ref) =>
          (context) => Navigator.of(context).push<String>(
            MaterialPageRoute(builder: (_) => const _InvitationScannerScreen()),
          ),
    );

// Invitations are emitted with a URL-safe token. Check the original path so
// URI normalization cannot turn a different path into a recognized invitation.
final _scanLink = RegExp(
  r'^[a-zA-Z]+://[^/?#@\s\\]+/invitations/([A-Za-z0-9_-]+)$',
);

String? invitationTokenFromScan(String raw, Set<String> allowedHosts) {
  final link = raw.trim();
  final token = _scanLink.firstMatch(link)?.group(1);
  if (token == null) return null;

  final uri = Uri.tryParse(link);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.path != '/invitations/$token' ||
      uri.userInfo.isNotEmpty ||
      uri.port != 443 ||
      !allowedHosts.contains(uri.host)) {
    return null;
  }
  return token;
}

class _InvitationScannerScreen extends StatefulWidget {
  const _InvitationScannerScreen();

  @override
  State<_InvitationScannerScreen> createState() =>
      _InvitationScannerScreenState();
}

class _InvitationScannerScreenState extends State<_InvitationScannerScreen>
    with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _returning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _controller.value;
    if (_returning || !camera.hasCameraPermission) return;
    if (state == AppLifecycleState.inactive) {
      unawaited(_controller.pause());
    } else if (state == AppLifecycleState.resumed &&
        !camera.isRunning &&
        !camera.isStarting) {
      unawaited(_controller.start());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_returning || !mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final text = barcode.rawValue;
      if (barcode.format == BarcodeFormat.qrCode &&
          text != null &&
          text.trim().isNotEmpty) {
        _returning = true;
        Navigator.of(context).pop(text);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DetailAppBar(title: 'Pindai kode QR'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                errorBuilder: (_, error) => Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(NiscalaSpacing.gutter),
                    child: FormMessage(
                      error.errorCode == MobileScannerErrorCode.permissionDenied
                          ? 'Izin kamera ditolak. Gunakan tautan undangan.'
                          : 'Kamera tidak tersedia. Gunakan tautan undangan.',
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(NiscalaSpacing.gutter),
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Gunakan tautan undangan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
