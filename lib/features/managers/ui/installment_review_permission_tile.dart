import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala_api/api.dart';

class InstallmentReviewPermissionTile extends ConsumerStatefulWidget {
  const InstallmentReviewPermissionTile({
    super.key,
    required this.managerId,
    required this.property,
  });

  final String managerId;
  final ManagerProperty property;

  @override
  ConsumerState<InstallmentReviewPermissionTile> createState() =>
      _InstallmentReviewPermissionTileState();
}

class _InstallmentReviewPermissionTileState
    extends ConsumerState<InstallmentReviewPermissionTile> {
  var _saving = false;

  Future<void> _change(bool value) async {
    final key = (widget.managerId, widget.property.id);
    setState(() => _saving = true);
    try {
      await ref
          .read(installmentRepositoryProvider)
          .setReviewPermission(key.$1, key.$2, canDecide: value);
      if (mounted) ref.invalidate(installmentReviewPermissionProvider(key));
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessageFor(error))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = installmentReviewPermissionProvider((
      widget.managerId,
      widget.property.id,
    ));
    return ref
        .watch(provider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorView(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(provider),
          ),
          data: (allowed) => SwitchListTile(
            title: const Text('Boleh memutuskan permintaan cicilan'),
            subtitle: Text(widget.property.name),
            value: allowed,
            onChanged: _saving ? null : _change,
          ),
        );
  }
}
