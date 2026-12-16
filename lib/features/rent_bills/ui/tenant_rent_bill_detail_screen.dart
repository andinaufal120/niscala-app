import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/features/rent_bills/ui/installment_balance_summary.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/detail_app_bar.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/features/rent_bills/data/rent_bill_repository.dart';
import 'package:niscala/features/rent_bills/payment_labels.dart';
import 'package:niscala/features/rent_bills/ui/installment_bill_section.dart';
import 'package:niscala/features/rent_bills/ui/payment_presentation.dart';
import 'package:niscala_api/api.dart';

const _payments = '/penyewa/pembayaran';

/// The current details and available payment actions for one tenant bill.
class TenantRentBillDetailScreen extends ConsumerStatefulWidget {
  const TenantRentBillDetailScreen({
    super.key,
    required this.billId,
    this.showInstallments = false,
  });

  final String billId;
  final bool showInstallments;

  @override
  ConsumerState<TenantRentBillDetailScreen> createState() =>
      _TenantRentBillDetailScreenState();
}

class _TenantRentBillDetailScreenState
    extends ConsumerState<TenantRentBillDetailScreen> {
  var _requested = false;

  @override
  void initState() {
    super.initState();
    // Refresh after the first build so an earlier bill snapshot cannot offer
    // actions while the current details are loading.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(rentBillDetailProvider(widget.billId));
      setState(() => _requested = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = rentBillDetailProvider(widget.billId);
    const loading = Center(
      child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
    );
    return Scaffold(
      appBar: const DetailAppBar(title: 'Detail Tagihan'),
      body: !_requested
          ? loading
          : ref
                .watch(provider)
                .when(
                  skipLoadingOnRefresh: false,
                  loading: () => loading,
                  error: (error, _) => ErrorView(
                    message: errorMessageFor(error),
                    onRetry: () => ref.invalidate(provider),
                  ),
                  data: (bill) => _BillDetails(
                    bill: bill,
                    showInstallments: widget.showInstallments,
                    onInstallmentChanged: () {
                      ref.invalidate(provider);
                      ref.invalidate(activeRentBillsProvider);
                      ref.invalidate(paidRentBillsProvider);
                    },
                  ),
                ),
    );
  }
}

class _BillDetails extends StatelessWidget {
  const _BillDetails({
    required this.bill,
    required this.showInstallments,
    required this.onInstallmentChanged,
  });

  final RentBill bill;
  final bool showInstallments;
  final VoidCallback onInstallmentChanged;

  @override
  Widget build(BuildContext context) {
    final payment = bill.payment;
    final status = payment.status;
    final reason = payment.rejectionReason;
    return ListView(
      padding: const EdgeInsets.all(NiscalaSpacing.gutter),
      children: [
        PaymentFeatureCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: NiscalaSpacing.s,
                runSpacing: NiscalaSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    bill.installmentPlan == null
                        ? formatRupiah(bill.amount)
                        : 'Tagihan awal ${formatRupiah(bill.amount)}',
                    style: paymentAmountStyle(context, featured: true),
                  ),
                  PaymentBadge(status),
                ],
              ),
              const SizedBox(height: NiscalaSpacing.s),
              Text(
                '${formatDate(bill.periodStart)} - '
                '${formatDate(bill.periodEnd)}',
              ),
              Text(
                '${bill.installmentPlan == null ? 'Jatuh tempo' : 'Jatuh tempo tagihan awal'} ${formatDate(bill.dueDate)}',
              ),
              if (bill.installmentPlan case final plan?)
                InstallmentBalanceSummary(plan: plan, billId: bill.id),
              if (status == PaymentStatus.rejected && reason != null)
                Text('Alasan ditolak: $reason'),
            ],
          ),
        ),
        const SizedBox(height: NiscalaSpacing.m),
        InstallmentBillEntry(
          bill: bill,
          management: false,
          initiallyExpanded: showInstallments,
          showBalance: bill.installmentPlan == null,
          onChanged: onInstallmentChanged,
        ),
        if (bill.canUploadReceipt && bill.installmentPlan == null) ...[
          const SizedBox(height: NiscalaSpacing.m),
          FilledButton(
            onPressed: () => context.push('$_payments/unggah/${bill.id}'),
            child: Text(
              status == PaymentStatus.rejected
                  ? 'Unggah ulang bukti'
                  : 'Transfer sekarang',
            ),
          ),
        ],
        if (bill.installmentPlan == null &&
            status == PaymentStatus.awaitingVerification &&
            payment.hasReceipt) ...[
          const SizedBox(height: NiscalaSpacing.m),
          OutlinedButton(
            onPressed: () => context.push('$_payments/bukti/${bill.id}'),
            child: const Text('Lihat bukti'),
          ),
        ],
      ],
    );
  }
}
