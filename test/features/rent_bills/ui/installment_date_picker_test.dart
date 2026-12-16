import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:niscala/features/rent_bills/data/installment_repository.dart';
import 'package:niscala/features/rent_bills/ui/installment_bill_section.dart';
import 'package:niscala_api/api.dart';

import '../../../helpers/a11y.dart';

const _billId = '6b6f1566-02bc-4d11-8ef7-cb4b4563c5a3';
const _requestId = 'e70bd79d-936c-451c-8ad9-da47fb4b03cc';
const _propertyId = '9723f738-279a-4e7d-a598-712651a56f8c';
const _summary = <String, Object>{
  'paidAmount': 400000,
  'remainingAmount': 600000,
  'overdueAmount': 0,
  'nextDueDate': '2026-12-20',
};
const _proposal = [
  {'amount': 400000, 'dueDate': '2026-12-05'},
  {'amount': 600000, 'dueDate': '2026-12-20'},
];

RentBill _bill({bool installment = false}) => RentBill.fromJson({
  'id': _billId,
  'tenant': {'id': 'tenant', 'name': 'Budi'},
  'room': {'id': 'room', 'number': '12'},
  'property': {'id': _propertyId, 'name': 'Kost Mawar'},
  'periodStart': '2026-12-01',
  'periodEnd': '2026-12-31',
  'dueDate': '2026-12-01',
  'amount': 1000000,
  'payment': {
    'status': 'unpaid',
    'method': null,
    'paidOn': null,
    'hasReceipt': false,
    'rejectionReason': null,
  },
  'daysOverdue': 0,
  'isCurrent': true,
  'canUploadReceipt': !installment,
  'bankAccount': {
    'bankName': 'Bank Niscala',
    'accountNumber': '123456789',
    'accountHolderName': 'Kost Mawar',
  },
  'statusChanges': [],
  if (installment) 'installmentPlan': _summary,
})!;

Map<String, Object> _request({
  bool canDecide = false,
  String status = 'pending',
}) => {
  'id': _requestId,
  'rentBillId': _billId,
  'status': status,
  'version': 2,
  'installments': _proposal,
  'revisions': [
    {
      'version': 1,
      'installments': [
        {'amount': 500000, 'dueDate': '2026-12-05'},
        {'amount': 500000, 'dueDate': '2026-12-20'},
      ],
    },
    {'version': 2, 'installments': _proposal},
  ],
  'canDecide': canDecide,
};

InstallmentRequestList _requests({
  bool canSubmit = false,
  bool hasRequest = false,
  bool canDecide = false,
  String status = 'pending',
}) => InstallmentRequestList.fromJson({
  'canSubmit': canSubmit,
  'items': [if (hasRequest) _request(canDecide: canDecide, status: status)],
})!;

InstallmentPlan _plan() => InstallmentPlan.fromJson({
  ..._summary,
  'canUploadReceipt': true,
  'canRecordCash': true,
  'installments': [
    {..._proposal[0], 'paidAmount': 400000, 'remainingAmount': 0},
    {..._proposal[1], 'paidAmount': 0, 'remainingAmount': 600000},
  ],
  'payments': [
    {
      'id': 'b9cbfdbf-692b-45a8-bfef-6ae5d75170c6',
      'amount': 400000,
      'method': 'cash',
      'status': 'recorded',
      'receivedOn': '2026-12-05',
      'reason': null,
    },
  ],
})!;

final class _Repository implements InstallmentRepository {
  _Repository({required this.requestList});

  final InstallmentRequestList requestList;
  final proposals = <List<Installment>>[];
  final replacements = <List<Installment>>[];
  final cashPayments = <(int, DateTime)>[];
  bool failSave = false;

  @override
  Future<InstallmentRequest> propose(
    String billId,
    List<Installment> installments,
  ) async {
    proposals.add(List.of(installments));
    if (failSave) throw StateError('Unavailable');
    return InstallmentRequest.fromJson(_request())!;
  }

  @override
  Future<InstallmentRequest> replace(
    String billId,
    String requestId,
    int version,
    List<Installment> installments,
  ) async {
    expect((billId, requestId, version), (_billId, _requestId, 2));
    replacements.add(List.of(installments));
    if (failSave) throw StateError('Unavailable');
    return InstallmentRequest.fromJson(_request())!;
  }

  @override
  Future<void> cash(String billId, int amount, DateTime date) async {
    expect(billId, _billId);
    cashPayments.add((amount, date));
    if (failSave) throw StateError('Unavailable');
  }

  @override
  Future<InstallmentRequestList> requests(String billId) async {
    expect(billId, _billId);
    return requestList;
  }

  @override
  Future<InstallmentPlan> plan(String billId) async {
    expect(billId, _billId);
    return _plan();
  }

  @override
  Future<InstallmentRequestList> pendingRequests() async => requestList;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester, {
  required _Repository repository,
  required Widget child,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [installmentRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _section({bool management = false, bool installment = false}) =>
    Scaffold(
      body: SingleChildScrollView(
        child: InstallmentBillSection(
          bill: _bill(installment: installment),
          management: management,
        ),
      ),
    );

Finder _dateField(String label, [int index = 0]) => find.descendant(
  of: find
      .byWidgetPredicate(
        (widget) => widget is LabeledField && widget.label == label,
      )
      .at(index),
  matching: find.byType(TextField),
);

Finder _amountField([int index = 0]) => find.descendant(
  of: find
      .byWidgetPredicate(
        (widget) => widget is LabeledField && widget.label == 'Jumlah (rupiah)',
      )
      .at(index),
  matching: find.byType(TextField),
);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<DateTime> _pickInitialDay(
  WidgetTester tester,
  Finder field, {
  bool nextMonth = false,
}) async {
  await _tapVisible(tester, field);
  final picker = find.byType(DatePickerDialog);
  expect(picker, findsOneWidget);
  expect(Localizations.localeOf(tester.element(picker)).languageCode, 'id');
  expect(tester.testTextInput.isVisible, isFalse);
  final initial = tester.widget<DatePickerDialog>(picker).initialDate!;
  final localizations = MaterialLocalizations.of(tester.element(picker));
  final selected = nextMonth
      ? DateTime(initial.year, initial.month + 1, 1)
      : DateTime(initial.year, initial.month, initial.day);
  if (nextMonth) {
    await tester.tap(
      find.descendant(
        of: picker,
        matching: find.byTooltip(localizations.nextMonthTooltip),
      ),
    );
    await tester.pumpAndSettle();
  }
  final day = find.descendant(
    of: picker,
    matching: find.text('${selected.day}'),
  );
  await tester.tap(day.first);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: picker,
      matching: find.text(localizations.okButtonLabel),
    ),
  );
  await tester.pumpAndSettle();
  return selected;
}

void _expectCalendarDate(DateTime actual, DateTime expected) {
  expect(
    (actual.year, actual.month, actual.day),
    (expected.year, expected.month, expected.day),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('proposal shows the bill amount before the installment fields', (
    tester,
  ) async {
    final repository = _Repository(requestList: _requests(canSubmit: true));
    await _pump(tester, repository: repository, child: _section());
    await _tapVisible(tester, find.text('Ajukan cicilan'));

    final amount = find.descendant(
      of: find.byType(Dialog),
      matching: find.textContaining('Rp1.000.000'),
    );
    expect(amount, findsOneWidget);
    final firstAmount = _amountField();
    final secondAmount = _amountField(1);
    expect(
      tester.getTopLeft(amount).dy,
      lessThan(tester.getTopLeft(firstAmount).dy),
    );
    expect(
      tester.getTopLeft(firstAmount).dy,
      lessThan(tester.getTopLeft(secondAmount).dy),
    );
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets(
    'a new proposal selects each date from an Indonesian calendar and submits those calendar days',
    (tester) async {
      final repository = _Repository(requestList: _requests(canSubmit: true));
      await _pump(tester, repository: repository, child: _section());
      await _tapVisible(tester, find.text('Ajukan cicilan'));

      expect(
        tester.widget<TextField>(_dateField('Tanggal jatuh tempo')).readOnly,
        isTrue,
      );
      await tester.enterText(_amountField(), '400000');
      final first = await _pickInitialDay(
        tester,
        _dateField('Tanggal jatuh tempo'),
      );
      await tester.enterText(_amountField(1), '600000');
      final second = await _pickInitialDay(
        tester,
        _dateField('Tanggal jatuh tempo', 1),
        nextMonth: true,
      );
      await _tapVisible(tester, find.text('Kirim usulan'));

      expect(repository.proposals, hasLength(1));
      expect(repository.proposals.single.map((item) => item.amount), [
        400000,
        600000,
      ]);
      _expectCalendarDate(repository.proposals.single[0].dueDate, first);
      _expectCalendarDate(repository.proposals.single[1].dueDate, second);
    },
  );

  testWidgets(
    'editing pre-fills each row and canceling its calendar preserves its date',
    (tester) async {
      final repository = _Repository(requestList: _requests(hasRequest: true));
      await _pump(tester, repository: repository, child: _section());
      await _tapVisible(tester, find.text('Ubah usulan'));
      final firstField = _dateField('Tanggal jatuh tempo');
      final before = tester.widget<TextField>(firstField).controller!.text;
      expect(before, isNotEmpty);
      await _tapVisible(tester, firstField);
      final picker = find.byType(DatePickerDialog);
      final initial = tester.widget<DatePickerDialog>(picker).initialDate!;
      _expectCalendarDate(initial, DateTime(2026, 12, 5));
      final cancel = MaterialLocalizations.of(tester.element(picker))
          .cancelButtonLabel;
      await tester.tap(
        find.descendant(of: picker, matching: find.text(cancel)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(firstField).controller!.text, before);
      expect(repository.replacements, isEmpty);
    },
  );

  testWidgets(
    'removing an earlier proposal row keeps the later row dates and values together',
    (tester) async {
      final repository = _Repository(requestList: _requests(hasRequest: true));
      await _pump(tester, repository: repository, child: _section());
      await _tapVisible(tester, find.text('Ubah usulan'));
      final secondBefore = tester
          .widget<TextField>(_dateField('Tanggal jatuh tempo', 1))
          .controller!
          .text;
      expect(secondBefore, isNotEmpty);
      await _tapVisible(tester, find.text('Tambah cicilan'));
      await tester.enterText(_amountField(2), '400000');
      final third = await _pickInitialDay(
        tester,
        _dateField('Tanggal jatuh tempo', 2),
        nextMonth: true,
      );
      await _tapVisible(tester, find.text('Hapus cicilan 1'));
      expect(
        tester
            .widget<TextField>(_dateField('Tanggal jatuh tempo'))
            .controller!
            .text,
        secondBefore,
      );
      expect(
        tester.widget<TextField>(_amountField()).controller!.text,
        '600.000',
      );
      await _tapVisible(tester, find.text('Kirim usulan'));
      expect(repository.replacements, hasLength(1));
      expect(repository.replacements.single.map((item) => item.amount), [
        600000,
        400000,
      ]);
      _expectCalendarDate(
        repository.replacements.single[0].dueDate,
        DateTime(2026, 12, 20),
      );
      _expectCalendarDate(repository.replacements.single[1].dueDate, third);
    },
  );

  testWidgets(
    'cash receipt date opens an Indonesian calendar and submits the selected day',
    (tester) async {
      final repository = _Repository(
        requestList: _requests(hasRequest: true, status: 'approved'),
      );
      await _pump(
        tester,
        repository: repository,
        child: _section(management: true, installment: true),
      );
      await _tapVisible(tester, find.text('Catat tunai'));
      await tester.enterText(_amountField(), '250000');
      expect(
        tester.widget<TextField>(_dateField('Tanggal diterima')).readOnly,
        isTrue,
      );
      final selected = await _pickInitialDay(
        tester,
        _dateField('Tanggal diterima'),
      );
      await _tapVisible(tester, find.text('Simpan'));
      expect(repository.cashPayments, hasLength(1));
      expect(repository.cashPayments.single.$1, 250000);
      _expectCalendarDate(repository.cashPayments.single.$2, selected);
    },
  );

  testWidgets(
    'a failed proposal keeps its selected dates and amounts available',
    (tester) async {
      final repository = _Repository(requestList: _requests(canSubmit: true))
        ..failSave = true;
      await _pump(tester, repository: repository, child: _section());
      await _tapVisible(tester, find.text('Ajukan cicilan'));
      await tester.enterText(_amountField(), '400000');
      await _pickInitialDay(tester, _dateField('Tanggal jatuh tempo'));
      await tester.enterText(_amountField(1), '600000');
      await _pickInitialDay(
        tester,
        _dateField('Tanggal jatuh tempo', 1),
        nextMonth: true,
      );
      final dates = [
        for (var i = 0; i < 2; i++)
          tester
              .widget<TextField>(_dateField('Tanggal jatuh tempo', i))
              .controller!
              .text,
      ];
      await _tapVisible(tester, find.text('Kirim usulan'));
      expect(repository.proposals, hasLength(1));
      if (find.text('Kirim usulan').evaluate().isEmpty) {
        await _tapVisible(tester, find.text('Ajukan cicilan'));
      }
      expect(
        tester.widget<TextField>(_amountField()).controller!.text,
        '400.000',
      );
      expect(
        tester.widget<TextField>(_amountField(1)).controller!.text,
        '600.000',
      );
      expect([
        for (var i = 0; i < 2; i++)
          tester
              .widget<TextField>(_dateField('Tanggal jatuh tempo', i))
              .controller!
              .text,
      ], dates);
    },
  );

  testWidgets('proposal dates remain reachable at 200 percent text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _Repository(requestList: _requests(canSubmit: true));
    await _pump(tester, repository: repository, child: _section());
    await _tapVisible(tester, find.text('Ajukan cicilan'));
    await _tapVisible(tester, _dateField('Tanggal jatuh tempo', 1));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectMeetsA11yGuidelines(tester);
  });
}
