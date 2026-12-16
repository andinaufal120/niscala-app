import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/filter_chip_row.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala/features/properties/data/property_repository.dart';
import 'package:niscala/features/complaints/complaint_labels.dart';
import 'package:niscala/features/complaints/ui/complaint_widgets.dart';
import 'package:niscala_api/api.dart';

const _empty = 'Belum ada keluhan dari penyewa.';
const _emptyFilter = 'Tidak ada keluhan dengan status ini.';
const _withheld = 'Klasifikasi AI memerlukan langganan aktif.';

enum _StatusFilter { active, all, newComplaint, inProgress, done, withdrawn }

const _filters = [
  ('Aktif', _StatusFilter.active),
  ('Semua', _StatusFilter.all),
  ('Baru', _StatusFilter.newComplaint),
  ('Diproses', _StatusFilter.inProgress),
  ('Selesai', _StatusFilter.done),
  ('Ditarik', _StatusFilter.withdrawn),
];

bool _matches(_StatusFilter filter, ComplaintSummary complaint) {
  if (filter == _StatusFilter.all) return true;
  if (complaint.withdrawnAt != null) return filter == _StatusFilter.withdrawn;

  return switch (filter) {
    _StatusFilter.active =>
      complaint.status == ComplaintStatus.new_ ||
          complaint.status == ComplaintStatus.inProgress,
    _StatusFilter.newComplaint => complaint.status == ComplaintStatus.new_,
    _StatusFilter.inProgress => complaint.status == ComplaintStatus.inProgress,
    _StatusFilter.done => complaint.status == ComplaintStatus.done,
    _ => false,
  };
}

/// The complaints on the caller's properties, in the order the API returns
/// them. Property and urgency filters use the API; status is filtered locally.
class ManagementComplaintListScreen extends ConsumerStatefulWidget {
  const ManagementComplaintListScreen({super.key});

  @override
  ConsumerState<ManagementComplaintListScreen> createState() =>
      _ManagementComplaintListScreenState();
}

class _ManagementComplaintListScreenState
    extends ConsumerState<ManagementComplaintListScreen> {
  var _filter = _StatusFilter.active;
  String? _propertyId;
  ComplaintUrgency? _urgency;
  var _rowKeys = <String, GlobalKey<_ComplaintRowState>>{};
  final _firstFilterFocus = FocusNode();
  final _lastFilterFocus = FocusNode();

  @override
  void dispose() {
    _firstFilterFocus.dispose();
    _lastFilterFocus.dispose();
    super.dispose();
  }

  KeyEventResult _handleFilterTab(
    BuildContext filterContext,
    KeyEvent event,
    GlobalKey<_ComplaintRowState> lastRow,
  ) {
    if (!_isTraversalTab(event) ||
        !HardwareKeyboard.instance.isShiftPressed ||
        !_firstFilterFocus.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    unawaited(_focusLastRow(Scrollable.of(filterContext).position, lastRow));
    return KeyEventResult.handled;
  }

  Future<void> _focusLastRow(
    ScrollPosition position,
    GlobalKey<_ComplaintRowState> lastRow,
  ) async {
    // Let any newer focus input settle before changing the scroll position.
    await WidgetsBinding.instance.endOfFrame;
    final visitedExtents = <double>{};
    while (_canFinishReverseTraversal(lastRow) &&
        lastRow.currentState == null) {
      // A lazy list revises the estimated extent as more rows are laid out.
      final extent = position.maxScrollExtent;
      if (!extent.isFinite || !visitedExtents.add(extent)) return;
      position.jumpTo(extent);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (_canFinishReverseTraversal(lastRow)) {
      await _focusComplaintHeader(lastRow.currentState?._tileFocus);
    }
  }

  bool _canFinishReverseTraversal(GlobalKey<_ComplaintRowState> lastRow) =>
      mounted &&
      _firstFilterFocus.hasPrimaryFocus &&
      ModalRoute.isCurrentOf(context) != false &&
      _rowKeys.containsValue(lastRow);

  @override
  Widget build(BuildContext context) {
    final propertyState = ref.watch(propertyListProvider);
    final properties = propertyState.value ?? [];
    final propertyId = properties.any((property) => property.id == _propertyId)
        ? _propertyId
        : null;
    if (propertyState.asData != null && propertyId == null) {
      _propertyId = null;
    }
    final hasFilter = propertyId != null || _urgency != null;
    final complaints = hasFilter
        ? ref.watch(
            filteredComplaintListProvider((
              propertyId: propertyId,
              urgency: _urgency,
              status: null,
            )),
          )
        : ref.watch(complaintListProvider);
    if (!hasFilter && !complaints.hasValue) {
      return complaints.when(
        skipLoadingOnReload: true,
        loading: () => _listPage(
          const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
          ),
        ),
        error: (error, _) => _listPage(
          ErrorView(
            message: errorMessageFor(error),
            onRetry: () => ref.invalidate(complaintListProvider),
          ),
        ),
        data: (_) => _listPage(const EmptyState(message: _empty)),
      );
    }
    final items = complaints.value ?? [];
    if (items.isEmpty && !hasFilter) {
      return _listPage(const EmptyState(message: _empty));
    }
    final shown = [
      for (final complaint in items)
        if (_matches(_filter, complaint)) complaint,
    ];
    final theme = Theme.of(context);
    final titleStyle =
        ListTileTheme.of(context).titleTextStyle ??
        theme.listTileTheme.titleTextStyle ??
        theme.textTheme.bodyLarge!;
    final fontSize =
        titleStyle.fontSize ?? theme.textTheme.bodyLarge!.fontSize!;
    final enlarged =
        MediaQuery.textScalerOf(context).scale(fontSize) > fontSize;
    final rowKeys = [
      for (final complaint in shown)
        _rowKeys[complaint.id] ?? GlobalKey<_ComplaintRowState>(),
    ];
    _rowKeys = {for (var i = 0; i < shown.length; i++) shown[i].id: rowKeys[i]};
    return _listPage(
      ListView(
        padding: const EdgeInsets.all(NiscalaSpacing.gutter),
        children: [
          _FilterFocus(
            firstFilter: _firstFilterFocus,
            onKeyEvent: enlarged && rowKeys.isNotEmpty
                ? (context, event) =>
                      _handleFilterTab(context, event, rowKeys.last)
                : null,
            child: FilterChipRow(
              chips: [
                for (final (label, filter) in _filters)
                  ChoiceChip(
                    label: Text(label),
                    focusNode: filter == _StatusFilter.active
                        ? _firstFilterFocus
                        : null,
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
              ],
            ),
          ),
          formGap,
          LabeledField(
            label: 'Properti',
            child: DropdownButtonFormField<String?>(
              isDense: false,
              isExpanded: true,
              itemHeight: null,
              initialValue: propertyId,
              decoration: const InputDecoration(),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Semua properti'),
                ),
                for (final property in properties)
                  DropdownMenuItem<String?>(
                    value: property.id,
                    child: Text(property.name),
                  ),
              ],
              onChanged: (value) => setState(() => _propertyId = value),
            ),
          ),
          formGap,
          LabeledField(
            label: 'Urgensi klasifikasi',
            child: DropdownButtonFormField<ComplaintUrgency?>(
              focusNode: _lastFilterFocus,
              isExpanded: true,
              itemHeight: null,
              initialValue: _urgency,
              decoration: const InputDecoration(),
              items: [
                const DropdownMenuItem<ComplaintUrgency?>(
                  value: null,
                  child: Text('Semua urgensi'),
                ),
                for (final urgency in ComplaintUrgency.values)
                  DropdownMenuItem<ComplaintUrgency?>(
                    value: urgency,
                    child: Text(complaintUrgencyStyles[urgency]!.label),
                  ),
              ],
              onChanged: (value) => setState(() => _urgency = value),
            ),
          ),
          formGap,
          if (complaints.hasError && hasFilter)
            ErrorView(
              message: errorMessageFor(complaints.error!),
              onRetry: () => ref.invalidate(filteredComplaintListProvider),
            )
          else if (complaints.isLoading && !complaints.hasValue)
            const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
            )
          else if (shown.isEmpty)
            Text(_emptyFilter, style: Theme.of(context).textTheme.bodyLarge)
          else
            for (var i = 0; i < shown.length; i++) ...[
              _ComplaintRow(
                key: rowKeys[i],
                previous: i > 0 ? rowKeys[i - 1] : null,
                next: i + 1 < shown.length ? rowKeys[i + 1] : null,
                precedingFilter: i == 0 ? _lastFilterFocus : null,
                wrappingFilter: i == shown.length - 1
                    ? _firstFilterFocus
                    : null,
                complaint: shown[i],
                enlarged: enlarged,
                titleStyle: titleStyle,
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

/// The tab page: the header on top, the state below it. The header has no
/// app bar, as a tab root does.
Scaffold _listPage(Widget body) => Scaffold(
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ScreenHeader(title: 'Keluhan'),
      Expanded(child: body),
    ],
  ),
);

class _FilterFocus extends StatefulWidget {
  const _FilterFocus({
    required this.firstFilter,
    required this.onKeyEvent,
    required this.child,
  });

  final FocusNode firstFilter;
  final KeyEventResult Function(BuildContext, KeyEvent)? onKeyEvent;
  final Widget child;

  @override
  State<_FilterFocus> createState() => _FilterFocusState();
}

class _FilterFocusState extends State<_FilterFocus>
    with AutomaticKeepAliveClientMixin<_FilterFocus> {
  // Reverse Tab can lay out the destination several viewports away.
  @override
  bool get wantKeepAlive => widget.firstFilter.hasPrimaryFocus;

  @override
  void initState() {
    super.initState();
    widget.firstFilter.addListener(updateKeepAlive);
  }

  @override
  void dispose() {
    widget.firstFilter.removeListener(updateKeepAlive);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Focus(
      canRequestFocus: false,
      includeSemantics: false,
      onKeyEvent: (_, event) =>
          widget.onKeyEvent?.call(context, event) ?? KeyEventResult.ignored,
      child: widget.child,
    );
  }
}

/// One complaint: its message, the room and tenant, the property and the
/// date, and its status and classification.
class _ComplaintRow extends StatefulWidget {
  const _ComplaintRow({
    required super.key,
    required this.previous,
    required this.next,
    required this.precedingFilter,
    required this.wrappingFilter,
    required this.complaint,
    required this.enlarged,
    required this.titleStyle,
  });

  final GlobalKey<_ComplaintRowState>? previous;
  final GlobalKey<_ComplaintRowState>? next;
  final FocusNode? precedingFilter;
  final FocusNode? wrappingFilter;
  final ComplaintSummary complaint;
  final bool enlarged;
  final TextStyle titleStyle;

  @override
  State<_ComplaintRow> createState() => _ComplaintRowState();
}

class _ComplaintRowState extends State<_ComplaintRow>
    with AutomaticKeepAliveClientMixin<_ComplaintRow> {
  final _tileFocus = FocusNode();

  // A traversal jump can lay out the destination far from the focused row.
  @override
  bool get wantKeepAlive => widget.enlarged && _tileFocus.hasPrimaryFocus;

  @override
  void initState() {
    super.initState();
    _tileFocus.addListener(updateKeepAlive);
  }

  @override
  void didUpdateWidget(covariant _ComplaintRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enlarged != oldWidget.enlarged) updateKeepAlive();
  }

  @override
  void dispose() {
    _tileFocus.removeListener(updateKeepAlive);
    _tileFocus.dispose();
    super.dispose();
  }

  KeyEventResult _handleTab(FocusNode _, KeyEvent event) {
    if (!_isTraversalTab(event) ||
        !_tileFocus.hasPrimaryFocus ||
        !widget.enlarged) {
      return KeyEventResult.ignored;
    }
    final backwards = HardwareKeyboard.instance.isShiftPressed;
    final neighbor = backwards ? widget.previous : widget.next;
    final filter = backwards ? widget.precedingFilter : widget.wrappingFilter;
    if (neighbor == null && filter == null) return KeyEventResult.ignored;
    unawaited(_focusNeighbor(neighbor, filter: filter, backwards: backwards));
    return KeyEventResult.handled;
  }

  Future<void> _focusNeighbor(
    GlobalKey<_ComplaintRowState>? neighbor, {
    required FocusNode? filter,
    required bool backwards,
  }) async {
    if (filter != null) {
      final position = Scrollable.of(context).position;
      position.jumpTo(position.minScrollExtent);
      await WidgetsBinding.instance.endOfFrame;
    } else if (neighbor?.currentState == null) {
      // The adjacent row can be outside the build range of a tall description.
      await Scrollable.ensureVisible(context, alignment: backwards ? 0 : 1);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted || !_tileFocus.hasPrimaryFocus) return;
    if (filter == null) {
      await _focusComplaintHeader(neighbor?.currentState?._tileFocus);
      return;
    }
    final target = filter.context;
    if (target == null || !target.mounted) return;
    filter.requestFocus();
    await Scrollable.ensureVisible(
      target,
      alignmentPolicy: backwards
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final complaint = widget.complaint;
    final enlarged = widget.enlarged;
    final classification = complaint.classification;
    final state = complaint.classificationState;
    final theme = Theme.of(context);
    final roomAndTenant = Text(
      'Kamar ${complaint.room.number} · ${complaint.tenantName}',
    );
    final description = Text(
      complaint.description,
      maxLines: enlarged ? null : 3,
      overflow: enlarged ? TextOverflow.visible : TextOverflow.ellipsis,
      style: enlarged ? widget.titleStyle : theme.textTheme.titleLarge,
    );
    void openComplaint() => context.go('/keluhan/${complaint.id}');
    final tile = ListTile(
      focusNode: _tileFocus,
      onTap: openComplaint,
      title: enlarged ? roomAndTenant : description,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!enlarged) roomAndTenant,
          Text(
            '${complaint.property.name} · '
            '${formatDate(complaint.createdAt.toLocal())}',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (complaint.withdrawnAt != null)
                ComplaintBadge.withdrawn()
              else
                ComplaintBadge.status(complaint.status),
              if (complaint.classificationWithheld)
                const Text(_withheld)
              else if (classification != null) ...[
                Text(
                  classification.category,
                  style: theme.textTheme.labelLarge,
                ),
                ComplaintBadge.urgency(classification.urgency),
              ] else if (state != null)
                ComplaintBadge.classification(state),
            ],
          ),
        ],
      ),
    );
    return Focus(
      canRequestFocus: false,
      includeSemantics: false,
      onKeyEvent: _handleTab,
      child: Card(
        child: MergeSemantics(
          child: enlarged
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    tile,
                    InkWell(
                      onTap: openComplaint,
                      canRequestFocus: false,
                      excludeFromSemantics: true,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            NiscalaSpacing.l,
                            NiscalaSpacing.xs,
                            NiscalaSpacing.xxl,
                            NiscalaSpacing.s,
                          ),
                          child: description,
                        ),
                      ),
                    ),
                  ],
                )
              : tile,
        ),
      ),
    );
  }
}

bool _isTraversalTab(KeyEvent event) {
  final keyboard = HardwareKeyboard.instance;
  return (event is KeyDownEvent || event is KeyRepeatEvent) &&
      event.logicalKey == LogicalKeyboardKey.tab &&
      !keyboard.isControlPressed &&
      !keyboard.isAltPressed &&
      !keyboard.isMetaPressed;
}

Future<void> _focusComplaintHeader(FocusNode? focus) async {
  final target = focus?.context;
  if (focus == null || target == null || !target.mounted) return;
  focus.requestFocus();
  final box = target.findRenderObject();
  final viewport = RenderAbstractViewport.maybeOf(box);
  if (box == null || viewport == null) return;
  final pixels = Scrollable.of(target).position.pixels;
  final start = viewport.getOffsetToReveal(box, 0).offset;
  final end = viewport.getOffsetToReveal(box, 1).offset;
  if (pixels < end || pixels > start) {
    // When the header cannot fit, show the room and tenant first.
    final alignToStart = pixels > start || end > start;
    await Scrollable.ensureVisible(target, alignment: alignToStart ? 0 : 1);
  }
}
