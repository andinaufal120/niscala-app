import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/external_link.dart';
import 'package:niscala/core/widgets/failure_dialog.dart';

class AddressAttribution extends ConsumerWidget {
  const AddressAttribution({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    var opened = false;
    try {
      opened = await ref.read(externalLinkOpenerProvider).open(Uri.parse(url));
    } on Object {
      // A failed launch can be retried.
    }
    if (!opened && context.mounted) {
      await showFailureDialog(
        context,
        title: 'Halaman tidak bisa dibuka',
        message: 'Tidak dapat membuka halaman. Coba lagi.',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    children: [
      TextButton(
        onPressed: () => _open(context, ref, 'https://www.geoapify.com/'),
        child: const Text('Geoapify'),
      ),
      TextButton(
        onPressed: () => _open(
          context,
          ref,
          'https://www.openstreetmap.org/copyright',
        ),
        child: const Text('© OpenStreetMap contributors'),
      ),
    ],
  );
}
