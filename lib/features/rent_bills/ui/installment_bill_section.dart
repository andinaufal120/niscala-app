import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/image_chooser.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/rupiah_input.dart';
import 'package:niscala/core/widgets/section_card.dart';
import 'package:niscala_api/api.dart';

import '../data/installment_repository.dart';

/// Keeps ordinary bill reads independent of installment requests until opened.
class InstallmentBillEntry extends StatefulWidget {
  const InstallmentBillEntry({
    super.key,
    required this.bill,
    required this.management,
    this.initiallyExpanded = false,
    this.onChanged,
  });

  final RentBill bill;
  final bool management;
  final bool initiallyExpanded;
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
    this.onChanged,
  });

  final RentBill bill;
  final bool management;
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
      ref.invalidate(installmentRequestsProvider(_billId));
      ref.invalidate(installmentPlanProvider(_billId));
      if (widget.management) ref.invalidate(pendingInstallmentRequestsProvider);
      widget.onChanged?.call();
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

  Future<void> _propose([InstallmentRequest? previous]) async {
    final installments = await showDialog<List<Installment>>(
      context: context,
      builder: (_) => _ProposalDialog(
        amount: widget.bill.amount,
        installments: previous?.installments,
      ),
    );
    if (!mounted || installments == null) return;
    await _save(() async {
      if (previous == null) {
        await _repository.propose(_billId, installments);
      } else {
        await _repository.replace(
          _billId,
          previous.id,
          previous.version,
          installments,
        );
      }
    });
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
    final input = await showDialog<_PaymentInput>(
      context: context,
      builder: (_) => _PaymentDialog(bank: widget.bill.bankAccount),
    );
    if (!mounted || input == null) return;
    final image = input.image!;
    await _save(
      () => _repository.upload(_billId, input.amount, image.name, image.bytes),
    );
  }

  Future<void> _cash() async {
    final input = await showDialog<_PaymentInput>(
      context: context,
      builder: (_) => const _PaymentDialog(cash: true),
    );
    if (!mounted || input == null) return;
    await _save(() => _repository.cash(_billId, input.amount, input.date!));
  }

  Future<void> _paymentReason(
    InstallmentPayment payment, {
    required bool voidPayment,
  }) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: voidPayment ? 'Batalkan pembayaran' : 'Tolak bukti cicilan',
      ),
    );
    if (!mounted || reason == null) return;
    await _save(
      () => voidPayment
          ? _repository.voidPayment(_billId, payment.id, reason)
          : _repository.reject(_billId, payment.id, reason),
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
      loading: () => const Center(child: CircularProgressIndicator()),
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
              FilledButton(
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
          Text(status),
          for (final installment in request.installments)
            Text(
              '${formatDate(installment.dueDate)} · ${formatRupiah(installment.amount)}',
            ),
          if (request.revisions.length > 1)
            ExpansionTile(
              title: const Text('Riwayat usulan'),
              tilePadding: EdgeInsets.zero,
              expandedAlignment: Alignment.centerLeft,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final revision in request.revisions)
                  if (revision.version != request.version) ...[
                    Text('Versi ${revision.version}'),
                    for (final installment in revision.installments)
                      Text(
                        '${formatDate(installment.dueDate)} · ${formatRupiah(installment.amount)}',
                      ),
                    const SizedBox(height: 8),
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
            FilledButton(
              onPressed: _saving ? null : () => _decide(request, approve: true),
              child: const Text('Setujui'),
            ),
            OutlinedButton(
              onPressed: _saving
                  ? null
                  : () => _decide(request, approve: false),
              child: const Text('Tolak'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _plan() => ref
      .watch(installmentPlanProvider(_billId))
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          message: errorMessageFor(error),
          onRetry: () => ref.invalidate(installmentPlanProvider(_billId)),
        ),
        data: (plan) => SectionCard(
          title: 'Jadwal cicilan',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Sisa tagihan: ${formatRupiah(plan.remainingAmount)}'),
              if (plan.overdueAmount > 0)
                Text('Terlambat: ${formatRupiah(plan.overdueAmount)}'),
              const SizedBox(height: 8),
              for (final item in plan.installments)
                Text(
                  '${formatDate(item.dueDate)} · ${formatRupiah(item.amount)} · '
                  'Sisa ${formatRupiah(item.remainingAmount)}',
                ),
              const SizedBox(height: 8),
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
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${transfer ? 'Transfer' : 'Tunai'} · ${formatRupiah(payment.amount)}',
          ),
          Text('${formatDate(payment.receivedOn)} · $status'),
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

String _dateText(DateTime date) => date.toIso8601String().split('T').first;

DateTime? _parseDate(String? value) {
  if (value == null) return null;
  final date = DateTime.tryParse(value.trim());
  return date != null && _dateText(date) == value.trim() ? date : null;
}

String? _validateAmount(String? value) =>
    (parseRupiahInput(value?.trim() ?? '') ?? 0) > 0
    ? null
    : 'Masukkan jumlah dalam rupiah.';

String? _validateDate(String? value) => _parseDate(value) != null
    ? null
    : 'Masukkan tanggal dengan format TTTT-BB-HH.';

class _DraftInstallment {
  _DraftInstallment([Installment? initial])
    : amount = TextEditingController(text: formatRupiahInput(initial?.amount)),
      date = TextEditingController(
        text: initial == null ? '' : _dateText(initial.dueDate),
      );

  final TextEditingController amount;
  final TextEditingController date;

  void dispose() {
    amount.dispose();
    date.dispose();
  }
}

class _ProposalDialog extends StatefulWidget {
  const _ProposalDialog({required this.amount, this.installments});

  final int amount;
  final List<Installment>? installments;

  @override
  State<_ProposalDialog> createState() => _ProposalDialogState();
}

class _ProposalDialogState extends State<_ProposalDialog> {
  final _form = GlobalKey<FormState>();
  late final List<_DraftInstallment> _drafts;
  final _removed = <_DraftInstallment>[];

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

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, [
      for (final draft in _drafts)
        Installment(
          amount: parseRupiahInput(draft.amount.text.trim())!,
          dueDate: _parseDate(draft.date.text)!,
        ),
    ]);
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
          Text('Total tagihan: ${formatRupiah(widget.amount)}'),
          for (final (index, draft) in _drafts.indexed)
            Padding(
              key: ObjectKey(draft),
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Cicilan ${index + 1}'),
                  LabeledField(
                    label: 'Jumlah (rupiah)',
                    required: true,
                    child: TextFormField(
                      controller: draft.amount,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                      validator: _validateAmount,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LabeledField(
                    label: 'Tanggal jatuh tempo',
                    required: true,
                    helper: 'Format TTTT-BB-HH',
                    child: TextFormField(
                      controller: draft.date,
                      keyboardType: TextInputType.datetime,
                      validator: _validateDate,
                    ),
                  ),
                  if (_drafts.length > 2)
                    TextButton(
                      onPressed: () =>
                          setState(() => _removed.add(_drafts.removeAt(index))),
                      child: Text('Hapus cicilan ${index + 1}'),
                    ),
                ],
              ),
            ),
          TextButton(
            onPressed: () => setState(() => _drafts.add(_DraftInstallment())),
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
      FilledButton(onPressed: _submit, child: const Text('Kirim usulan')),
    ],
  );
}

class _PaymentInput {
  const _PaymentInput(this.amount, this.date, this.image);

  final int amount;
  final DateTime? date;
  final PickedImage? image;
}

class _PaymentDialog extends ConsumerStatefulWidget {
  const _PaymentDialog({this.cash = false, this.bank});

  final bool cash;
  final BankAccount? bank;

  @override
  ConsumerState<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends ConsumerState<_PaymentDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _date = TextEditingController(text: _dateText(DateTime.now()));
  PickedImage? _image;
  String? _imageError;

  @override
  void dispose() {
    _amount.dispose();
    _date.dispose();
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

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (!widget.cash && _image == null) {
      setState(() => _imageError ??= 'Pilih foto bukti transfer.');
      return;
    }
    Navigator.pop(
      context,
      _PaymentInput(
        parseRupiahInput(_amount.text.trim())!,
        _parseDate(_date.text),
        _image,
      ),
    );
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
          if (widget.bank case final bank?) ...[
            Text(bank.bankName),
            SelectableText(bank.accountNumber),
            Text(bank.accountHolderName),
          ],
          LabeledField(
            label: 'Jumlah (rupiah)',
            required: true,
            child: TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              validator: _validateAmount,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.cash)
            LabeledField(
              label: 'Tanggal diterima',
              required: true,
              helper: 'Format TTTT-BB-HH',
              child: TextFormField(
                controller: _date,
                keyboardType: TextInputType.datetime,
                validator: _validateDate,
              ),
            )
          else ...[
            OutlinedButton(
              onPressed: () => _choose(ImageOrigin.camera),
              child: const Text('Ambil foto'),
            ),
            OutlinedButton(
              onPressed: () => _choose(ImageOrigin.gallery),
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
      FilledButton(
        onPressed: _submit,
        child: Text(widget.cash ? 'Simpan' : 'Unggah'),
      ),
    ],
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title});

  final String title;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: Form(
      key: _form,
      child: LabeledField(
        label: 'Alasan',
        required: true,
        child: TextFormField(
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          validator: (value) =>
              (value?.trim().isEmpty ?? true) ? 'Masukkan alasan.' : null,
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Kembali'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _reason.text.trim());
          }
        },
        child: const Text('Konfirmasi'),
      ),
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
        return const Center(child: CircularProgressIndicator());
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
