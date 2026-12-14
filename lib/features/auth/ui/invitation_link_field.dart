import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/features/auth/invitation_scanner.dart';

/// The error for a link field that is empty or holds no token.
const invitationLinkRequiredMessage =
    'Tempel tautan undangan dari pemilik kost.';

/// The controls for entering, pasting or scanning an invitation.
class InvitationLinkField extends ConsumerStatefulWidget {
  const InvitationLinkField({
    super.key,
    required this.controller,
    required this.busy,
    required this.onContinue,
    required this.onScannedToken,
    this.error,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onContinue;
  final Future<void> Function(String) onScannedToken;
  final String? error;

  @override
  ConsumerState<InvitationLinkField> createState() =>
      _InvitationLinkFieldState();
}

class _InvitationLinkFieldState extends ConsumerState<InvitationLinkField> {
  final _scanFocus = FocusNode();
  bool _readingSource = false;
  String? _sourceError;

  bool get _canRead => !_readingSource && !widget.busy;

  @override
  void dispose() {
    _scanFocus.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    if (!_canRead) return;
    _startReading();
    final scan = ref.read(invitationScannerProvider);
    final hosts = ref.read(invitationScanHostsProvider);
    String? raw;
    String? error;
    try {
      raw = await scan(context);
    } on Exception {
      error = 'Kamera tidak tersedia. Tempel atau masukkan tautan undangan.';
    }
    if (!mounted) return;
    final token = raw == null ? null : invitationTokenFromScan(raw, hosts);
    if (raw != null && token == null) {
      error = 'Kode QR ini bukan undangan Niscala. Pindai lagi atau gunakan tautan.';
    }
    _finishReading(error);
    if (token != null) {
      await widget.onScannedToken(token);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scanFocus.requestFocus();
    });
  }

  Future<void> _paste() async {
    if (!_canRead) return;
    _startReading();
    String? pasted;
    String? error;
    try {
      pasted = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
      if (pasted == null || pasted.isEmpty) {
        error = 'Belum ada tautan yang disalin. Salin atau masukkan tautan undangan.';
      }
    } on Exception {
      error = 'Papan klip tidak dapat dibaca. Masukkan tautan undangan.';
    }
    if (!mounted) return;
    _finishReading(error);
    if (pasted != null && pasted.isNotEmpty) {
      widget.controller.value = TextEditingValue(
        text: pasted,
        selection: TextSelection.collapsed(offset: pasted.length),
      );
    }
  }

  void _startReading() => setState(() {
    _sourceError = null;
    _readingSource = true;
  });

  void _finishReading(String? error) => setState(() {
    _sourceError = error;
    _readingSource = false;
  });

  void _clearSourceError() {
    if (_sourceError != null) setState(() => _sourceError = null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_sourceError case final error?) ...[FormMessage(error), formGap],
        LabeledField(
          label: 'Tautan undangan',
          required: true,
          helper: 'Tempel tautan yang dibagikan pemilik kost.',
          child: TextField(
            controller: widget.controller,
            decoration: InputDecoration(errorText: widget.error),
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: (_) => _clearSourceError(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              focusNode: _scanFocus,
              onPressed: _canRead ? _scan : null,
              child: const Text('Pindai kode QR'),
            ),
            TextButton(
              onPressed: _canRead ? _paste : null,
              child: const Text('Tempel tautan'),
            ),
          ],
        ),
        formGap,
        BusyButton(
          label: 'Lanjut',
          busy: widget.busy,
          onPressed: _readingSource
              ? null
              : () {
                  _clearSourceError();
                  widget.onContinue();
                },
        ),
      ],
    );
  }
}
