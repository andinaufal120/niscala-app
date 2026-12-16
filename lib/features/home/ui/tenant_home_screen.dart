import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/core/widgets/section_card.dart';
import 'package:niscala/features/auth/data/auth_repository.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala/features/complaints/ui/complaint_widgets.dart';
import 'package:niscala/features/lease/data/lease_repository.dart';
import 'package:niscala/features/lease/ui/lease_card.dart';
import 'package:niscala/features/rent_bills/data/rent_bill_repository.dart';
import 'package:niscala/features/rent_bills/payment_labels.dart';
import 'package:niscala_api/api.dart';

const _payments = '/penyewa/pembayaran';
const _complaintForm = '/penyewa/keluhan/baru';
const _upload = 'Unggah bukti transfer';
const _cashNote = 'Bayar tunai langsung ke pengelola sebelum jatuh tempo.';
const _history = 'Lihat riwayat pembayaran';
const _noBills = 'Tidak ada tagihan aktif.';
const _noComplaints = 'Belum ada keluhan.';

/// The tenant's home: a greeting with the rooms, the first active bill and the
/// latest complaint. The leases decide whether the bill and complaint sections
/// exist. Each section loads and fails on its own, except the leases, which
/// decide what the page shows.
class TenantHomeScreen extends ConsumerWidget {
  const TenantHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leases = ref.watch(myLeasesProvider);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeader(title: 'Beranda'),
          Expanded(
            child: leases.when(
              loading: () => const Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
              error: (error, _) => ErrorView(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(myLeasesProvider),
              ),
              data: (items) => Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    padding: const EdgeInsets.all(NiscalaSpacing.gutter),
                    children: [
                      _Greeting(leases: items),
                      const SizedBox(height: NiscalaSpacing.xl),
                      if (items.isEmpty)
                        Text(
                          noActiveLeaseMessage,
                          style: Theme.of(context).textTheme.bodyLarge,
                        )
                      else ...[
                        _BillSection(showPlace: items.length > 1),
                        const SizedBox(height: NiscalaSpacing.xxl),
                        const _ComplaintSection(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The account name, then the property and room of each lease.
class _Greeting extends ConsumerWidget {
  const _Greeting({required this.leases});

  final List<CurrentLease> leases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(myAccountProvider).value?.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          container: true,
          child: Text(
            name == null ? 'Halo' : 'Halo, $name',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        for (final lease in leases)
          Padding(
            padding: const EdgeInsets.only(top: NiscalaSpacing.s),
            child: _LeaseLocation(
              property: lease.property.name,
              room: lease.room.number,
            ),
          ),
      ],
    );
  }
}

class _LeaseLocation extends StatelessWidget {
  const _LeaseLocation({required this.property, required this.room});

  final String property;
  final String room;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExcludeSemantics(
          child: Icon(
            Icons.home_outlined,
            color: NiscalaColors.primaryStrong,
            size: 20,
          ),
        ),
        const SizedBox(width: NiscalaSpacing.s),
        Expanded(
          child: Text(
            '$property, Kamar $room',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}

/// The first active bill, or the note that there is none, and the link to the
/// payment history.
class _BillSection extends ConsumerWidget {
  const _BillSection({required this.showPlace});

  /// Whether the bill names its property and room, which the tenant needs
  /// when several leases are held.
  final bool showPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bills = ref.watch(activeRentBillsProvider);
    return CardTheme(
      data: Theme.of(context).cardTheme.copyWith(
        color: NiscalaColors.primarySoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NiscalaRadius.card),
        ),
      ),
      child: SectionCard(
        title: 'Tagihan aktif',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bills.when(
              loading: () => const Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
              error: (error, _) => ErrorView(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(activeRentBillsProvider),
              ),
              data: (items) => items.isEmpty
                  ? Text(_noBills, style: Theme.of(context).textTheme.bodyLarge)
                  : _FirstBill(bill: items.first, showPlace: showPlace),
            ),
            const SizedBox(height: NiscalaSpacing.s),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NiscalaSpacing.xs,
                  ),
                ),
                onPressed: () => context.go('$_payments?tab=riwayat'),
                child: const Text(_history),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The facts of one bill, then its action once the bill detail, which holds
/// the property's bank account, has loaded.
class _FirstBill extends ConsumerWidget {
  const _FirstBill({required this.bill, required this.showPlace});

  final RentBillSummary bill;
  final bool showPlace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final detail = ref.watch(rentBillDetailProvider(bill.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showPlace)
          Text(
            '${bill.property.name}, Kamar ${bill.room.number}',
            style: theme.textTheme.bodyLarge,
          ),
        Text(
          formatRupiah(bill.amount),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: 36,
            color: NiscalaColors.primaryStrong,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: NiscalaSpacing.s),
        Wrap(
          spacing: NiscalaSpacing.s,
          runSpacing: NiscalaSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PaymentBadge(bill.payment.status),
            Text(
              'Jatuh tempo ${formatDate(bill.dueDate)}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        if (bill.daysOverdue > 0)
          Text(
            'Terlambat ${bill.daysOverdue} hari',
            style: TextStyle(color: theme.colorScheme.error),
          ),
        const SizedBox(height: NiscalaSpacing.m),
        detail.when(
          loading: () => const SizedBox.shrink(),
          error: (error, _) => ErrorView(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(rentBillDetailProvider(bill.id)),
          ),
          data: (full) =>
              _BillAction(bill: bill, hasBankAccount: full.bankAccount != null),
        ),
      ],
    );
  }
}

/// The upload action when the bill is uploadable and the property has a bank
/// account. Without a bank account, a bill still owed gets the cash note.
class _BillAction extends StatelessWidget {
  const _BillAction({required this.bill, required this.hasBankAccount});

  final RentBillSummary bill;
  final bool hasBankAccount;

  @override
  Widget build(BuildContext context) {
    if (hasBankAccount) {
      if (!bill.canUploadReceipt) return const SizedBox.shrink();
      return FilledButton(
        onPressed: () => context.go('$_payments/unggah/${bill.id}'),
        child: const Text(_upload),
      );
    }
    final status = bill.payment.status;
    final owed =
        status == PaymentStatus.unpaid || status == PaymentStatus.rejected;
    return owed ? const Text(_cashNote) : const SizedBox.shrink();
  }
}

/// The latest complaint with its status, and its category once classified.
/// Tapping it opens the complaint. The handling note comes from its detail.
class _ComplaintSection extends ConsumerWidget {
  const _ComplaintSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaints = ref.watch(complaintListProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: NiscalaSpacing.s),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: NiscalaSpacing.s,
          children: [
            Semantics(
              header: true,
              container: true,
              child: Text(
                'Keluhan saya',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            OutlinedButton(
              onPressed: () => context.go(_complaintForm),
              child: const Text('Ajukan keluhan'),
            ),
          ],
        ),
        const SizedBox(height: NiscalaSpacing.s),
        complaints.when(
          loading: () => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
          ),
          error: (error, _) => ErrorView(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(complaintListProvider),
          ),
          data: (items) => items.isEmpty
              ? Text(
                  _noComplaints,
                  style: Theme.of(context).textTheme.bodyLarge,
                )
              : _LatestComplaint(complaint: items.first),
        ),
      ],
    );
  }
}

class _LatestComplaint extends ConsumerWidget {
  const _LatestComplaint({required this.complaint});

  final ComplaintSummary complaint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classification = complaint.classification;
    final state = complaint.classificationState;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(NiscalaRadius.small),
              onTap: () => context.go('/penyewa/keluhan/${complaint.id}'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: NiscalaSpacing.s,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(complaint.description),
                            const SizedBox(height: NiscalaSpacing.xs),
                            Wrap(
                              spacing: NiscalaSpacing.s,
                              runSpacing: NiscalaSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (complaint.withdrawnAt != null)
                                  ComplaintBadge.withdrawn()
                                else
                                  ComplaintBadge.status(complaint.status),
                                if (classification != null)
                                  Text(classification.category)
                                else if (state != null)
                                  ComplaintBadge.classification(state),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: NiscalaSpacing.s),
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right,
                          color: NiscalaColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _HandlingNote(complaintId: complaint.id),
      ],
    );
  }
}

/// The handling note of the latest status change of a complaint, if it has one.
class _HandlingNote extends ConsumerWidget {
  const _HandlingNote({required this.complaintId});

  final String complaintId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(complaintDetailProvider(complaintId));
    return detail.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => ErrorView(
        message: errorMessageFor(error),
        onRetry: () => ref.invalidate(complaintDetailProvider(complaintId)),
      ),
      data: (full) {
        final changes = full.statusChanges;
        final note = changes.isEmpty ? null : changes.last.handlingNote;
        return note == null
            ? const SizedBox.shrink()
            : Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  container: true,
                  child: Text(
                    'Catatan penanganan: $note',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              );
      },
    );
  }
}
