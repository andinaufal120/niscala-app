import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/features/rent_bills/ui/installment_balance_summary.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/lease/data/lease_repository.dart';
import 'package:niscala/features/rent_bills/data/rent_bill_repository.dart';
import 'package:niscala/features/rent_bills/payment_labels.dart';
import 'package:niscala/features/rent_bills/ui/payment_presentation.dart';
import 'package:niscala_api/api.dart';

const _payments = '/penyewa/pembayaran';

/// The tenant's rent bills: the ones that still need action, or the paid ones.
class TenantPaymentsScreen extends ConsumerWidget {
  const TenantPaymentsScreen({super.key, this.history = false});

  final bool history;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = history ? paidRentBillsProvider : activeRentBillsProvider;
    final bills = ref.watch(provider);
    final leases = ref.watch(myLeasesProvider);
    final leaseCount = leases.value?.length;
    final showPlace = leaseCount == null ? leases.hasError : leaseCount > 1;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeader(title: 'Pembayaran'),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NiscalaSpacing.gutter,
              NiscalaSpacing.s,
              NiscalaSpacing.gutter,
              NiscalaSpacing.s,
            ),
            child: Wrap(
              spacing: NiscalaSpacing.s,
              runSpacing: NiscalaSpacing.s,
              children: [
                ChoiceChip(
                  label: const Text('Tagihan aktif'),
                  selected: !history,
                  onSelected: (_) => context.go(_payments),
                ),
                ChoiceChip(
                  label: const Text('Riwayat'),
                  selected: history,
                  onSelected: (_) => context.go('$_payments?tab=riwayat'),
                ),
              ],
            ),
          ),
          Expanded(
            child: bills.when(
              skipLoadingOnReload: true,
              loading: () => const Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
              error: (error, _) => ErrorView(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(provider),
              ),
              data: (items) => items.isEmpty
                  ? EmptyState(
                      message: history
                          ? 'Belum ada riwayat pembayaran.'
                          : 'Tidak ada tagihan aktif.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(NiscalaSpacing.gutter),
                      children: [
                        for (final bill in items) ...[
                          _BillCard(bill: bill, showPlace: showPlace),
                          const SizedBox(height: NiscalaSpacing.s),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One bill. The facts read as one item; the actions stay separate controls.
/// With [showPlace] the facts also name the property and room.
class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill, required this.showPlace});

  final RentBillSummary bill;
  final bool showPlace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = bill.payment.status;
    final reason = bill.payment.rejectionReason;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NiscalaSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showPlace)
                    Text('${bill.property.name} · Kamar ${bill.room.number}'),
                  Wrap(
                    spacing: NiscalaSpacing.s,
                    runSpacing: NiscalaSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        bill.installmentPlan == null
                            ? formatRupiah(bill.amount)
                            : 'Tagihan awal ${formatRupiah(bill.amount)}',
                        style: paymentAmountStyle(context),
                      ),
                      PaymentBadge(status),
                    ],
                  ),
                  const SizedBox(height: NiscalaSpacing.xs),
                  Text(
                    '${formatDate(bill.periodStart)} - '
                    '${formatDate(bill.periodEnd)}',
                  ),
                  Text(
                    '${bill.installmentPlan == null ? 'Jatuh tempo' : 'Jatuh tempo tagihan awal'} ${formatDate(bill.dueDate)}',
                    style: theme.textTheme.labelLarge,
                  ),
                  if (bill.installmentPlan case final plan?)
                    InstallmentBalanceSummary(plan: plan),
                  if (bill.daysOverdue > 0)
                    Text(
                      'Terlambat ${bill.daysOverdue} hari',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  if (status == PaymentStatus.rejected && reason != null)
                    Text('Alasan ditolak: $reason'),
                ],
              ),
            ),
            if (bill.canUploadReceipt && bill.installmentPlan == null) ...[
              const SizedBox(height: NiscalaSpacing.m),
              FilledButton(
                onPressed: () => context.go('$_payments/unggah/${bill.id}'),
                child: Text(
                  status == PaymentStatus.rejected
                      ? 'Unggah ulang bukti'
                      : 'Transfer sekarang',
                ),
              ),
            ],
            if (bill.installmentPlan == null &&
                status == PaymentStatus.awaitingVerification) ...[
              const SizedBox(height: NiscalaSpacing.m),
              OutlinedButton(
                onPressed: () => context.go('$_payments/bukti/${bill.id}'),
                child: const Text('Lihat bukti'),
              ),
            ],
            const SizedBox(height: NiscalaSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () =>
                    context.push('$_payments/tagihan/${bill.id}?cicilan=1'),
                child: const Text('Lihat cicilan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
