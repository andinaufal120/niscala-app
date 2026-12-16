import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/filter_chip_row.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/properties/data/property_repository.dart';
import 'package:niscala/features/rent_bills/data/management_rent_bill_repository.dart';
import 'package:niscala/features/rent_bills/payment_labels.dart';
import 'package:niscala/features/rent_bills/ui/installment_balance_summary.dart';
import 'package:niscala/features/rent_bills/ui/payment_presentation.dart';
import 'package:niscala_api/api.dart';

const _allProperties = 'Semua properti';

enum _PaymentAction {
  verification('Menunggu Verifikasi', '/pembayaran/verifikasi'),
  cash('Catat Pembayaran Tunai', '/pembayaran/tunai'),
  risk('Risiko Pembayaran', '/pembayaran/risiko'),
  installments('Permintaan cicilan', '/pembayaran/cicilan');

  const _PaymentAction(this.label, this.path);

  final String label;
  final String path;

  bool get needsProperty => this != _PaymentAction.installments;
}

/// Active bills across the selected scope, and a lookup by property and date.
class PaymentOverviewScreen extends ConsumerStatefulWidget {
  const PaymentOverviewScreen({super.key});

  @override
  ConsumerState<PaymentOverviewScreen> createState() =>
      _PaymentOverviewScreenState();
}

class _PaymentOverviewScreenState extends ConsumerState<PaymentOverviewScreen> {
  String? _propertyId;
  var _byDate = false;
  var _date = _today();
  var _unpaidOnly = true;

  @override
  Widget build(BuildContext context) {
    final properties = ref.watch(propertyListProvider);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeader(title: 'Pembayaran'),
          Expanded(
            child: properties.when(
              skipLoadingOnReload: true,
              loading: _loading,
              error: (error, _) => ErrorView(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(propertyListProvider),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const EmptyState(
                    message: 'Belum ada properti. Tambahkan properti terlebih dahulu.',
                  );
                }
                final property = list
                    .where((property) => property.id == _propertyId)
                    .firstOrNull;
                return _overview(list, property);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _overview(
    List<PropertySummary> properties,
    PropertySummary? property,
  ) {
    final byDate = _byDate && property != null;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _controls(properties, property, byDate)),
        if (byDate) _dateRows(property.id) else _activeRows(property?.id),
      ],
    );
  }

  Widget _controls(
    List<PropertySummary> properties,
    PropertySummary? property,
    bool byDate,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NiscalaSpacing.gutter,
        NiscalaSpacing.s,
        NiscalaSpacing.gutter,
        NiscalaSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: NiscalaSpacing.s,
            runSpacing: NiscalaSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('Tagihan aktif'),
                selected: !byDate,
                onSelected: (_) => setState(() => _byDate = false),
              ),
              ChoiceChip(
                label: const Text('Pada tanggal'),
                selected: byDate,
                onSelected: (_) => _openDateView(properties, property?.id),
              ),
            ],
          ),
          const SizedBox(height: NiscalaSpacing.s),
          DecoratedBox(
            decoration: BoxDecoration(
              color: NiscalaColors.primarySoft,
              borderRadius: BorderRadius.circular(NiscalaRadius.card),
            ),
            child: Padding(
              padding: const EdgeInsets.all(NiscalaSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Properti', style: theme.textTheme.labelLarge),
                  const SizedBox(height: NiscalaSpacing.xs),
                  OutlinedButton(
                    onPressed: () => _changeProperty(
                      properties,
                      selectedId: property?.id,
                      allowAll: !byDate,
                    ),
                    child: Text(property?.name ?? _allProperties),
                  ),
                  if (byDate) ...[
                    const SizedBox(height: NiscalaSpacing.m),
                    ExcludeSemantics(
                      child: Text('Tanggal', style: theme.textTheme.labelLarge),
                    ),
                    const SizedBox(height: NiscalaSpacing.xs),
                    Semantics(
                      button: true,
                      label: '${formatDate(_date)}, Tanggal',
                      onTap: _pickDate,
                      child: ExcludeSemantics(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(formatDate(_date)),
                        ),
                      ),
                    ),
                    const SizedBox(height: NiscalaSpacing.s),
                    Text(
                      'Tanggal dipakai untuk mencari periode tagihan yang mencakup hari itu.',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: NiscalaSpacing.s),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => _openActions(properties, property?.id),
              icon: const Icon(Icons.more_horiz),
              label: const Text('Aksi pembayaran'),
            ),
          ),
          if (byDate)
            FilterChipRow(
              chips: [
                ChoiceChip(
                  label: const Text('Belum lunas'),
                  selected: _unpaidOnly,
                  onSelected: (_) => setState(() => _unpaidOnly = true),
                ),
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: !_unpaidOnly,
                  onSelected: (_) => setState(() => _unpaidOnly = false),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _activeRows(String? propertyId) {
    final provider = managementActiveRentBillsProvider(propertyId);
    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: true,
          loading: () => _fill(_loading()),
          error: (error, _) => _fill(
            ErrorView(
              message: errorMessageFor(error),
              onRetry: () => ref.invalidate(provider),
            ),
          ),
          data: (bills) => bills.isEmpty
              ? _fill(const EmptyState(message: 'Tidak ada tagihan aktif.'))
              : _ledger([for (final bill in bills) _ActiveBillRow(bill: bill)]),
        );
  }

  Widget _dateRows(String propertyId) {
    final provider = paymentOverviewProvider((
      propertyId: propertyId,
      date: _date,
    ));
    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: true,
          loading: () => _fill(_loading()),
          error: (error, _) => _fill(
            ErrorView(
              message: errorMessageFor(error),
              onRetry: () => ref.invalidate(provider),
            ),
          ),
          data: (payments) {
            final items = payments.items;
            if (items.isEmpty) {
              return _fill(
                const EmptyState(message: 'Belum ada penyewa di properti ini.'),
              );
            }
            final shown = items.where(
              (item) => !_unpaidOnly || _isUnpaid(item),
            );
            if (shown.isEmpty) {
              return _fill(
                const EmptyState(
                  message:
                      'Tidak ada tagihan yang belum lunas pada tanggal ini.',
                ),
              );
            }
            return _ledger([
              for (final item in shown)
                _PaymentRow(item: item, propertyId: propertyId),
            ]);
          },
        );
  }

  Widget _ledger(List<Widget> rows) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(
      NiscalaSpacing.gutter,
      0,
      NiscalaSpacing.gutter,
      NiscalaSpacing.gutter,
    ),
    sliver: SliverList.separated(
      itemCount: rows.length,
      itemBuilder: (_, index) => rows[index],
      separatorBuilder: (_, _) => const SizedBox(height: NiscalaSpacing.s),
    ),
  );

  Future<void> _changeProperty(
    List<PropertySummary> properties, {
    required String? selectedId,
    required bool allowAll,
  }) async {
    final picked = await _pickProperty(
      properties,
      selectedId: selectedId,
      allowAll: allowAll,
    );
    if (picked != null && mounted) setState(() => _propertyId = picked.id);
  }

  Future<void> _openDateView(
    List<PropertySummary> properties,
    String? propertyId,
  ) async {
    final id = propertyId ?? (await _pickProperty(properties))?.id;
    if (id == null || !mounted) return;
    setState(() {
      _propertyId = id;
      _byDate = true;
    });
  }

  Future<void> _openActions(
    List<PropertySummary> properties,
    String? propertyId,
  ) async {
    final action = await showModalBottomSheet<_PaymentAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _PaymentMenu(
        title: 'Aksi pembayaran',
        entries: [
          for (final action in _PaymentAction.values)
            ListTile(
              title: Text(action.label),
              onTap: () => Navigator.of(sheetContext).pop(action),
            ),
        ],
      ),
    );
    if (action == null || !mounted) return;
    if (!action.needsProperty) {
      context.push(action.path);
      return;
    }

    final id = propertyId ?? (await _pickProperty(properties))?.id;
    if (id == null || !mounted) return;
    context.push(
      Uri(path: action.path, queryParameters: {'properti': id}).toString(),
    );
  }

  Future<({String? id})?> _pickProperty(
    List<PropertySummary> properties, {
    String? selectedId,
    bool allowAll = false,
  }) => showModalBottomSheet<({String? id})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _PaymentMenu(
      title: 'Pilih properti',
      entries: [
        if (allowAll)
          ListTile(
            title: const Text(_allProperties),
            selected: selectedId == null,
            onTap: () => Navigator.of(sheetContext).pop((id: null as String?)),
          ),
        for (final property in properties)
          ListTile(
            title: Text(property.name),
            selected: property.id == selectedId,
            onTap: () => Navigator.of(sheetContext).pop((id: property.id)),
          ),
      ],
    ),
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }
}

class _PaymentMenu extends StatelessWidget {
  const _PaymentMenu({required this.title, required this.entries});

  final String title;
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(NiscalaSpacing.l),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              ...entries,
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveBillRow extends StatelessWidget {
  const _ActiveBillRow({required this.bill});

  final RentBillSummary bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = bill.installmentPlan;
    return Card(
      child: MergeSemantics(
        child: ListTile(
          onTap: () => context.push('/pembayaran/tagihan/${bill.id}'),
          title: Text(bill.tenant.name, style: theme.textTheme.titleLarge),
          contentPadding: const EdgeInsets.all(NiscalaSpacing.l),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${bill.property.name}, Kamar ${bill.room.number}'),
              const SizedBox(height: NiscalaSpacing.s),
              Wrap(
                spacing: NiscalaSpacing.s,
                runSpacing: NiscalaSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    plan == null
                        ? formatRupiah(bill.amount)
                        : 'Tagihan awal ${formatRupiah(bill.amount)}',
                    style: paymentAmountStyle(context),
                  ),
                  PaymentBadge(bill.payment.status),
                ],
              ),
              Text(
                '${plan == null ? 'Jatuh tempo' : 'Jatuh tempo tagihan awal'} ${formatDate(bill.dueDate)}',
                style: theme.textTheme.bodyLarge,
              ),
              if (plan != null) InstallmentBalanceSummary(plan: plan),
              if (bill.daysOverdue > 0)
                Text(
                  '${bill.daysOverdue} hari terlambat',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _loading() =>
    const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat'));

/// A sliver that fills the rest of the scrolling area with [child], for the
/// states that take the place of the list.
Widget _fill(Widget child) =>
    SliverFillRemaining(hasScrollBody: false, child: child);

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Whether the tenant has a bill and the bill is not paid.
bool _isUnpaid(PaymentOverviewItem item) {
  final bill = item.bill;
  return bill != null && bill.payment.status != PaymentStatus.paid;
}

/// One tenant: the room, the bill of the day and its status, or a note when
/// the tenant has no bill on the day. Opens the tenant's payment history.
class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.item, required this.propertyId});

  final PaymentOverviewItem item;
  final String propertyId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bill = item.bill;
    return Card(
      child: MergeSemantics(
        child: ListTile(
          onTap: () => context.push(
            '/pembayaran/penyewa/${item.tenant.id}?properti=$propertyId',
          ),
          title: Text(item.tenant.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kamar ${item.room.number}'),
              const SizedBox(height: NiscalaSpacing.xs),
              if (bill == null)
                const Text('Tidak ada tagihan pada tanggal ini')
              else
                Wrap(
                  spacing: NiscalaSpacing.s,
                  runSpacing: NiscalaSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatRupiah(bill.amount),
                      style: paymentAmountStyle(context),
                    ),
                    PaymentBadge(bill.payment.status),
                  ],
                ),
              if (bill != null && bill.daysOverdue > 0)
                Text(
                  '${bill.daysOverdue} hari terlambat',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
