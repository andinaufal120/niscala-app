import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/image_chooser.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/rupiah_input.dart';
import 'package:niscala/core/widgets/section_card.dart';
import 'package:niscala/features/rent_bills/ui/payment_presentation.dart';
import 'package:niscala_api/api.dart';

import '../data/installment_repository.dart';

/// Keeps ordinary bill reads independent of installment requests until opened.
class InstallmentBillEntry extends StatefulWidget {
  const InstallmentBillEntry({
    super.key,
    required this.bill,
    required this.management,
    this.initiallyExpanded = false,
    this.showBalance = true,
    this.onChanged,
  });

  final RentBill bill;
  final bool management;
  final bool initiallyExpanded;
  final bool showBalance;
  final VoidCallback? onChanged;

  @override
  State<InstallmentBillEntry> createState() => _InstallmentBillEntryState();
}

class _InstallmentBillEntryState extends State<InstallmentBillEntry> {
  late bool _expanded =
      widget.initiallyExpanded || widget.bill.installmentPlan != null;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    initiallyExpanded: _expanded,
    onExpansionChanged: (expanded) => setState(() => _expanded = expanded),
    title: const Text('Cicilan'),
    children: [
      if (_expanded)
        InstallmentBillSection(
          bill: widget.bill,
          management: widget.management,
          showBalance: widget.showBalance,
          onChanged: widget.onChanged,
        ),
    ],
  );
}

class InstallmentBillSection extends ConsumerStatefulWidget {
  const InstallmentBillSection({
    super.key,
    required this.bill,
    required this.management,
    this.showBalance = true,
    this.onChanged,
  });

  final RentBill bill;
  final bool management;
  final bool showBalance;
  final VoidCallback? onChanged;

  @override
  ConsumerState<InstallmentBillSection> createState() =>
      _InstallmentBillSectionState();
}

class _InstallmentBillSectionState
    extends ConsumerState<InstallmentBillSection> {
  var _saving = false;

  String get _billId => widget.bill.id;
  InstallmentRepository get _repository =>
      ref.read(installmentRepositoryProvider);

  Future<void> _save(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
      if (!mounted) return;
      _refreshAfterSave();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessageFor(error))));
      ref.invalidate(installmentRequestsProvider(_billId));
      ref.invalidate(installmentPlanProvider(_billId));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveFromDialog(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
      if (mounted) _refreshAfterSave();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _refreshAfterSave() {
    ref.invalidate(installmentRequestsProvider(_billId));
    ref.invalidate(installmentPlanProvider(_billId));
    if (widget.management) ref.invalidate(pendingInstallmentRequestsProvider);
    widget.onChanged?.call();
  }

  Future<void> _propose([InstallmentRequest? previous]) async {
    final repository = _repository;
    final billId = _billId;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ProposalDialog(
        amount: widget.bill.amount,
        installments: previous?.installments,
        onSubmit: (installments) => _saveFromDialog(() async {
          if (previous == null) {
            await repository.propose(billId, installments);
          } else {
            await repository.replace(
              billId,
              previous.id,
              previous.version,
              installments,
            );
          }
        }),
      ),
    );
    if (!mounted) return;
    if (saved != true && previous != null) {
      ref.invalidate(installmentRequestsProvider(billId));
    }
  }

  Future<bool> _confirm(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(title),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _withdraw(InstallmentRequest request) async {
    final confirmed = await _confirm(
      'Tarik permintaan',
      'Tarik usulan cicilan untuk tagihan ini?',
    );
    if (!mounted || !confirmed) return;
    await _save(() async {
      await _repository.withdraw(_billId, request.id, request.version);
    });
  }

  Future<void> _decide(
    InstallmentRequest request, {
    required bool approve,
  }) async {
    final confirmed = await _confirm(
      approve ? 'Setujui' : 'Tolak',
      approve
          ? 'Gunakan jadwal cicilan ini untuk tagihan?'
          : 'Tolak usulan cicilan ini?',
    );
    if (!mounted || !confirmed) return;
    await _save(() async {
      await _repository.decide(
        _billId,
        request.id,
        request.version,
        approve: approve,
      );
    });
  }

  Future<void> _upload() async {
    final repository = _repository;
    final billId = _billId;
    await showDialog<bool>(
      context: context,
      builder: (_) => _PaymentDialog(
        bank: widget.bill.bankAccount,
        onUploadSubmit: (amount, image) => _saveFromDialog(
          () => repository.upload(billId, amount, image.name, image.bytes),
        ),
      ),
    );
  }

  Future<void> _cash() async {
    final repository = _repository;
    final billId = _billId;
    await showDialog<bool>(
      context: context,
      builder: (_) => _PaymentDialog(
        onCashSubmit: (amount, date) =>
            _saveFromDialog(() => repository.cash(billId, amount, date)),
      ),
    );
  }

  Future<void> _paymentReason(
    InstallmentPayment payment, {
    required bool voidPayment,
  }) async {
    final repository = _repository;
    final billId = _billId;
    await showDialog<bool>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: voidPayment ? 'Batalkan pembayaran' : 'Tolak bukti cicilan',
        onSubmit: (reason) => _saveFromDialog(
          () => voidPayment
              ? repository.voidPayment(billId, payment.id, reason)
              : repository.reject(billId, payment.id, reason),
        ),
      ),
    );
  }

  Future<void> _receipt(InstallmentPayment payment) async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _ReceiptDialog(load: () => _repository.receipt(_billId, payment.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(installmentRequestsProvider(_billId));
    return requests.when(
      loading: () => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
      ),
      error: (error, _) => ErrorView(
        message: errorMessageFor(error),
        onRetry: () => ref.invalidate(installmentRequestsProvider(_billId)),
      ),
      data: (data) {
        final approved =
            widget.bill.installmentPlan != null ||
            data.items.any(
              (request) => request.status == InstallmentRequestStatus.approved,
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (approved) _plan(),
            if (data.items.isEmpty && !approved && !data.canSubmit)
              const SectionCard(child: Text('Belum ada permintaan cicilan.')),
            for (final request in data.items) _request(request),
            if (!widget.management && data.canSubmit)
              OutlinedButton(
                onPressed: _saving ? null : _propose,
                child: const Text('Ajukan cicilan'),
              ),
          ],
        );
      },
    );
  }

  Widget _request(InstallmentRequest request) {
    final pending = request.status == InstallmentRequestStatus.pending;
    final status = switch (request.status) {
      InstallmentRequestStatus.approved => 'Disetujui',
      InstallmentRequestStatus.declined => 'Ditolak',
      InstallmentRequestStatus.withdrawn => 'Ditarik',
      InstallmentRequestStatus.closed => 'Ditutup',
      _ => 'Menunggu keputusan',
    };
    return SectionCard(
      title: 'Permintaan cicilan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(status, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: NiscalaSpacing.s),
          _ProposalSchedule(installments: request.installments),
          if (request.revisions.length > 1)
            ExpansionTile(
              title: const Text('Riwayat usulan'),
              tilePadding: EdgeInsets.zero,
              expandedAlignment: Alignment.centerLeft,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final revision in request.revisions)
                  if (revision.version != request.version) ...[
                    Text(
                      'Versi ${revision.version}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: NiscalaSpacing.xs),
                    _ProposalSchedule(installments: revision.installments),
                    const SizedBox(height: NiscalaSpacing.s),
                  ],
              ],
            ),
          if (!widget.management && pending) ...[
            OutlinedButton(
              onPressed: _saving ? null : () => _propose(request),
              child: const Text('Ubah usulan'),
            ),
            TextButton(
              onPressed: _saving ? null : () => _withdraw(request),
              child: const Text('Tarik permintaan'),
            ),
          ],
          if (widget.management && pending && request.canDecide) ...[
            const SizedBox(height: NiscalaSpacing.s),
            Wrap(
              spacing: NiscalaSpacing.s,
              runSpacing: NiscalaSpacing.s,
              children: [
                FilledButton(
                  onPressed: _saving
                      ? null
                      : () => _decide(request, approve: true),
                  child: const Text('Setujui'),
                ),
                OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => _decide(request, approve: false),
                  child: const Text('Tolak'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _plan() => ref
      .watch(installmentPlanProvider(_billId))
      .when(
        loading: () => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
        ),
        error: (error, _) => ErrorView(
          message: errorMessageFor(error),
          onRetry: () => ref.invalidate(installmentPlanProvider(_billId)),
        ),
        data: (plan) => SectionCard(
          title: 'Jadwal cicilan',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showBalance)
                Text('Sisa tagihan: ${formatRupiah(plan.remainingAmount)}'),
              if (plan.overdueAmount > 0)
                Text('Terlambat: ${formatRupiah(plan.overdueAmount)}'),
              const SizedBox(height: NiscalaSpacing.s),
              for (final item in plan.installments)
                _InstallmentLine(
                  amount: item.amount,
                  date: item.dueDate,
                  remaining: item.remainingAmount,
                ),
              const SizedBox(height: NiscalaSpacing.s),
              if (!widget.management && plan.canUploadReceipt)
                FilledButton(
                  onPressed: _saving ? null : _upload,
                  child: const Text('Unggah bukti cicilan'),
                ),
              if (widget.management && plan.canRecordCash)
                FilledButton(
                  onPressed: _saving ? null : _cash,
                  child: const Text('Catat tunai'),
                ),
              for (final payment in plan.payments) _payment(payment),
            ],
          ),
        ),
      );

  Widget _payment(InstallmentPayment payment) {
    final transfer = payment.method == PaymentMethod.transfer;
    final status = switch (payment.status) {
      InstallmentPaymentStatus.recorded => 'Tercatat',
      InstallmentPaymentStatus.rejected => 'Ditolak',
      InstallmentPaymentStatus.voided => 'Dibatalkan',
      _ => 'Menunggu verifikasi',
    };
    return Padding(
      padding: const EdgeInsets.only(top: NiscalaSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: NiscalaSpacing.s),
          Text(
            '${transfer ? 'Transfer' : 'Tunai'}, ${formatRupiah(payment.amount)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${formatDate(payment.receivedOn)}, $status'),
          if (payment.reason case final reason?) Text(reason),
          if (transfer)
            TextButton(
              onPressed: () => _receipt(payment),
              child: const Text('Lihat bukti'),
            ),
          if (widget.management &&
              payment.status ==
                  InstallmentPaymentStatus.awaitingVerification) ...[
            OutlinedButton(
              onPressed: _saving
                  ? null
                  : () => _save(() => _repository.verify(_billId, payment.id)),
              child: const Text('Verifikasi'),
            ),
            TextButton(
              onPressed: _saving
                  ? null
                  : () => _paymentReason(payment, voidPayment: false),
              child: const Text('Tolak bukti'),
            ),
          ],
          if (widget.management &&
              payment.status == InstallmentPaymentStatus.recorded)
            TextButton(
              onPressed: _saving
                  ? null
                  : () => _paymentReason(payment, voidPayment: true),
              child: const Text('Batalkan pembayaran'),
            ),
        ],
      ),
    );
  }
}

/// Date and amount pairs in one proposal, in the order received.
class _ProposalSchedule extends StatelessWidget {
  const _ProposalSchedule({required this.installments});

  final List<Installment> installments;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, installment) in installments.indexed)
        _InstallmentLine(
          label: 'Cicilan ${index + 1}',
          amount: installment.amount,
          date: installment.dueDate,
        ),
    ],
  );
}

class _InstallmentLine extends StatelessWidget {
  const _InstallmentLine({
    this.label,
    required this.amount,
    required this.date,
    this.remaining,
  });

  final String? label;
  final int amount;
  final DateTime date;
  final int? remaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NiscalaSpacing.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label case final heading?)
                  Text(heading, style: theme.textTheme.labelMedium),
                Wrap(
                  spacing: NiscalaSpacing.m,
                  runSpacing: NiscalaSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatRupiah(amount),
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(formatDate(date), style: theme.textTheme.labelLarge),
                  ],
                ),
                if (remaining case final balance?)
                  Text('Sisa ${formatRupiah(balance)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String? _validateAmount(String? value) =>
    (parseRupiahInput(value?.trim() ?? '') ?? 0) > 0
    ? null
    : 'Masukkan jumlah dalam rupiah.';

void _revealDialogError(GlobalKey key) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = key.currentContext;
    if (context != null) Scrollable.ensureVisible(context);
  });
}

class _InstallmentDateField extends StatelessWidget {
  const _InstallmentDateField({
    required this.label,
    required this.controller,
    required this.date,
    required this.onPicked,
    required this.enabled,
    this.row,
    this.error,
  });

  final String label;
  final TextEditingController controller;
  final DateTime? date;
  final ValueChanged<DateTime> onPicked;
  final bool enabled;
  final String? row;
  final String? error;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final screen = MediaQuery.sizeOf(context);
        return Theme(
          data: theme.copyWith(
            dialogTheme: theme.dialogTheme.copyWith(
              constraints: const BoxConstraints(minWidth: 360),
            ),
          ),
          child: DatePickerDialog(
            firstDate: DateTime(1),
            lastDate: DateTime(9999, 12, 31),
            initialDate: date ?? DateTime.now(),
            initialEntryMode: DatePickerEntryMode.calendarOnly,
            insetPadding: EdgeInsets.symmetric(
              horizontal: screen.width >= 392 ? 16 : 0,
              vertical: screen.height >= 688 ? 24 : 0,
            ),
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    controller.text = formatDate(picked);
    onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onTap = enabled ? () => _pick(context) : null;
    return LabeledField(
      label: label,
      required: true,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.enter): ?onTap},
        child: Semantics(
          button: true,
          hint: row,
          onTap: onTap,
          child: TextFormField(
            controller: controller,
            readOnly: true,
            showCursor: false,
            enableInteractiveSelection: false,
            enabled: enabled,
            onTap: onTap,
            decoration: const InputDecoration(
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            forceErrorText: error,
            validator: (_) =>
                date == null ? 'Pilih ${label.toLowerCase()}.' : null,
          ),
        ),
      ),
    );
  }
}

class _DraftInstallment {
  _DraftInstallment([Installment? initial])
    : amount = TextEditingController(text: formatRupiahInput(initial?.amount)),
      dateText = TextEditingController(
        text: initial == null ? '' : formatDate(initial.dueDate),
      ),
      date = initial?.dueDate;

  final TextEditingController amount;
  final TextEditingController dateText;
  DateTime? date;

  void dispose() {
    amount.dispose();
    dateText.dispose();
  }
}

class _ProposalDialog extends StatefulWidget {
  const _ProposalDialog({
    required this.amount,
    required this.onSubmit,
    this.installments,
  });

  final int amount;
  final Future<void> Function(List<Installment>) onSubmit;
  final List<Installment>? installments;

  @override
  State<_ProposalDialog> createState() => _ProposalDialogState();
}

class _ProposalDialogState extends State<_ProposalDialog> {
  final _form = GlobalKey<FormState>();
  late final List<_DraftInstallment> _drafts;
  final _removed = <_DraftInstallment>[];
  final _errorKey = GlobalKey();
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _drafts =
        widget.installments?.map(_DraftInstallment.new).toList() ??
        [_DraftInstallment(), _DraftInstallment()];
  }

  @override
  void dispose() {
    for (final draft in [..._drafts, ..._removed]) {
      draft.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final installments = [
      for (final draft in _drafts)
        Installment(
          amount: parseRupiahInput(draft.amount.text.trim())!,
          dueDate: draft.date!,
        ),
    ];
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(installments);
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        Navigator.pop(context, true);
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessageFor(error);
      });
      _revealDialogError(_errorKey);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.installments == null ? 'Ajukan cicilan' : 'Ubah usulan'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) ...[
            FormMessage(error, key: _errorKey),
            formGap,
          ],
          PaymentFeatureCard(
            title: 'Total tagihan',
            child: Text(
              formatRupiah(widget.amount),
              style: paymentAmountStyle(context),
            ),
          ),
          for (final (index, draft) in _drafts.indexed)
            Padding(
              key: ObjectKey(draft),
              padding: const EdgeInsets.only(top: NiscalaSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: NiscalaSpacing.m),
                  Semantics(
                    header: true,
                    child: Text(
                      'Cicilan ${index + 1}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: NiscalaSpacing.s),
                  LabeledField(
                    label: 'Jumlah (rupiah)',
                    required: true,
                    child: TextFormField(
                      controller: draft.amount,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                      validator: _validateAmount,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _InstallmentDateField(
                    label: 'Tanggal jatuh tempo',
                    controller: draft.dateText,
                    date: draft.date,
                    enabled: !_saving,
                    row: 'Cicilan ${index + 1}',
                    onPicked: (date) => setState(() => draft.date = date),
                  ),
                  if (_drafts.length > 2)
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => setState(
                              () => _removed.add(_drafts.removeAt(index)),
                            ),
                      child: Text('Hapus cicilan ${index + 1}'),
                    ),
                ],
              ),
            ),
          TextButton(
            onPressed: _saving
                ? null
                : () => setState(() => _drafts.add(_DraftInstallment())),
            child: const Text('Tambah cicilan'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Kembali'),
      ),
      BusyButton(label: 'Kirim usulan', busy: _saving, onPressed: _submit),
    ],
  );
}

class _PaymentDialog extends ConsumerStatefulWidget {
  const _PaymentDialog({this.onCashSubmit, this.onUploadSubmit, this.bank});

  final Future<void> Function(int, DateTime)? onCashSubmit;
  final Future<void> Function(int, PickedImage)? onUploadSubmit;
  final BankAccount? bank;

  bool get cash => onCashSubmit != null;

  @override
  ConsumerState<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends ConsumerState<_PaymentDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late DateTime _date = DateUtils.dateOnly(DateTime.now());
  late final _dateText = TextEditingController(text: formatDate(_date));
  final _errorKey = GlobalKey();
  PickedImage? _image;
  String? _imageError;
  String? _error;
  String? _dateError;
  var _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _choose(ImageOrigin origin) async {
    try {
      final image = await ref.read(imageChooserProvider).pick(origin);
      if (!mounted || image == null) return;
      final error = image.bytes.length > maxImageBytes
          ? 'Ukuran bukti transfer maksimal 5 MB.'
          : imageMediaType(image.bytes) == null
          ? 'Pilih foto dalam format JPG atau PNG.'
          : null;
      setState(() {
        _image = error == null ? image : null;
        _imageError = error;
      });
    } on Object {
      if (mounted) setState(() => _imageError = 'Bukti gagal dibuka.');
    }
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final amount = parseRupiahInput(_amount.text.trim())!;
    if (widget.onCashSubmit case final submit?) {
      setState(() {
        _saving = true;
        _error = null;
        _dateError = null;
      });
      try {
        await submit(amount, _date);
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          Navigator.pop(context, true);
        }
      } on Object catch (error) {
        if (!mounted) return;
        final message = errorMessageFor(error);
        final onDate =
            error is ApiFailure &&
            (error.code == 'RECEIVED_ON_IN_FUTURE' ||
                error.field == 'receivedOn');
        setState(() {
          _saving = false;
          _dateError = onDate ? message : null;
          _error = onDate ? null : message;
        });
        if (!onDate) _revealDialogError(_errorKey);
      }
      return;
    }
    final image = _image;
    if (image == null) {
      setState(() => _imageError ??= 'Pilih foto bukti transfer.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _imageError = null;
    });
    try {
      await widget.onUploadSubmit!(amount, image);
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        Navigator.pop(context, true);
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessageFor(error);
      });
      _revealDialogError(_errorKey);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.cash ? 'Catat tunai' : 'Unggah bukti cicilan'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) ...[
            FormMessage(error, key: _errorKey),
            formGap,
          ],
          if (widget.bank case final bank?) ...[
            PaymentFeatureCard(
              title: 'Rekening tujuan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bank.bankName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SelectableText(bank.accountNumber),
                  Text(bank.accountHolderName),
                ],
              ),
            ),
            formGap,
          ],
          LabeledField(
            label: 'Jumlah (rupiah)',
            required: true,
            child: TextFormField(
              controller: _amount,
              enabled: !_saving,
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              validator: _validateAmount,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.cash)
            _InstallmentDateField(
              label: 'Tanggal diterima',
              controller: _dateText,
              date: _date,
              enabled: !_saving,
              error: _dateError,
              onPicked: (date) => setState(() {
                _date = date;
                _dateError = null;
              }),
            )
          else ...[
            OutlinedButton(
              onPressed: _saving ? null : () => _choose(ImageOrigin.camera),
              child: const Text('Ambil foto'),
            ),
            OutlinedButton(
              onPressed: _saving ? null : () => _choose(ImageOrigin.gallery),
              child: const Text('Pilih dari galeri'),
            ),
            if (_image case final image?) Text(image.name),
            if (_imageError case final error?) Text(error),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Kembali'),
      ),
      BusyButton(
        label: widget.cash ? 'Simpan' : 'Unggah',
        busy: _saving,
        onPressed: _submit,
      ),
    ],
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title, required this.onSubmit});

  final String title;
  final Future<void> Function(String) onSubmit;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _errorKey = GlobalKey();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final reason = _reason.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(reason);
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        Navigator.pop(context, true);
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessageFor(error);
      });
      _revealDialogError(_errorKey);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) ...[
            FormMessage(error, key: _errorKey),
            formGap,
          ],
          LabeledField(
            label: 'Alasan',
            required: true,
            child: TextFormField(
              controller: _reason,
              enabled: !_saving,
              minLines: 2,
              maxLines: 4,
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? 'Masukkan alasan.' : null,
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Kembali'),
      ),
      BusyButton(label: 'Konfirmasi', busy: _saving, onPressed: _submit),
    ],
  );
}

class _ReceiptDialog extends StatefulWidget {
  const _ReceiptDialog({required this.load});

  final Future<Uint8List> Function() load;

  @override
  State<_ReceiptDialog> createState() => _ReceiptDialogState();
}

class _ReceiptDialogState extends State<_ReceiptDialog> {
  late Future<Uint8List> _receipt = widget.load();

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Bukti cicilan'),
    content: FutureBuilder<Uint8List>(
      future: _receipt,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorView(
            message: errorMessageFor(snapshot.error!),
            onRetry: () => setState(() => _receipt = widget.load()),
          );
        }
        if (snapshot.data case final bytes?) {
          return Image.memory(bytes, semanticLabel: 'Bukti transfer cicilan');
        }
        return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
        );
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Tutup'),
      ),
    ],
  );
}
