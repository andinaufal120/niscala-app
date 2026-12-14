import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/widgets/detail_app_bar.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala_api/api.dart';

import '../data/installment_repository.dart';

class InstallmentRequestQueueScreen extends ConsumerWidget {
  const InstallmentRequestQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const DetailAppBar(title: 'Permintaan cicilan'),
    body: ref
        .watch(pendingInstallmentRequestsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorView(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(pendingInstallmentRequestsProvider),
          ),
          data: (requests) => requests.items.isEmpty
              ? const EmptyState(message: 'Belum ada permintaan cicilan.')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.items.length,
                  itemBuilder: (context, index) =>
                      _RequestTile(request: requests.items[index]),
                ),
        ),
  );
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request});

  final InstallmentRequest request;

  @override
  Widget build(BuildContext context) {
    final billContext = request.context;
    final installments = request.installments;
    final count = installments.length;
    final amount = installments.fold(0, (sum, item) => sum + item.amount);
    return Card(
      child: MergeSemantics(
        child: ListTile(
          title: billContext == null
              ? Text('$count cicilan · ${formatRupiah(amount)}')
              : Text(
                  '${billContext.tenantName} · Kamar ${billContext.roomNumber}'
                  ' · ${billContext.propertyName}',
                ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (billContext != null)
                Text('$count cicilan · ${formatRupiah(amount)}'),
              Text(
                installments.isEmpty
                    ? 'Menunggu keputusan'
                    : 'Jatuh tempo pertama ${formatDate(installments.first.dueDate)}',
              ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(
            '/pembayaran/tagihan/${request.rentBillId}?cicilan=1',
          ),
        ),
      ),
    );
  }
}
