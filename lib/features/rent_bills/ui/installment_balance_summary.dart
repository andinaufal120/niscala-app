import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala_api/api.dart';

/// Values returned by the API for the current installment plan.
class InstallmentBalanceSummary extends ConsumerWidget {
  const InstallmentBalanceSummary({super.key, required this.plan, this.billId});

  final InstallmentPlanSummary plan;
  final String? billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = billId;
    final detail = id == null
        ? null
        : ref.watch(installmentPlanProvider(id)).value;
    final remaining = detail?.remainingAmount ?? plan.remainingAmount;
    final nextDue = detail == null ? plan.nextDueDate : detail.nextDueDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sisa tagihan: ${formatRupiah(remaining)}'),
        if (nextDue case final date?)
          Text('Jatuh tempo cicilan berikutnya: ${formatDate(date)}'),
      ],
    );
  }
}
