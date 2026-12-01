import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/filter_chip_row.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala/features/complaints/ui/complaint_widgets.dart';
import 'package:niscala_api/api.dart';

const _empty = 'Belum ada keluhan dari penyewa.';
const _emptyFilter = 'Tidak ada keluhan dengan status ini.';
const _withheld = 'Klasifikasi AI memerlukan langganan aktif.';

/// A null status shows every complaint.
const _filters = <(String, ComplaintStatus?)>[
  ('Semua', null),
  ('Baru', ComplaintStatus.new_),
  ('Diproses', ComplaintStatus.inProgress),
  ('Selesai', ComplaintStatus.done),
];

/// The complaints on the caller's properties, in the order the API returns
/// them. Filtering happens on the loaded list, so it never sends a request.
class ManagementComplaintListScreen extends ConsumerStatefulWidget {
  const ManagementComplaintListScreen({super.key});

  @override
  ConsumerState<ManagementComplaintListScreen> createState() =>
      _ManagementComplaintListScreenState();
}

class _ManagementComplaintListScreenState
    extends ConsumerState<ManagementComplaintListScreen> {
  /// Null shows every complaint.
  ComplaintStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final complaints = ref.watch(complaintListProvider);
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
      data: (items) {
        if (items.isEmpty) {
          return _listPage(const EmptyState(message: _empty));
        }
        final shown = [
          for (final complaint in items)
            if (_filter == null || complaint.status == _filter) complaint,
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
        const padding = EdgeInsets.all(NiscalaSpacing.gutter);
        return _listPage(
          _complaintScrollView(
            enlarged: enlarged,
            padding: padding,
            children: [
              FilterChipRow(
                chips: [
                  for (final (label, status) in _filters)
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == status,
                      onSelected: (_) => setState(() => _filter = status),
                    ),
                ],
              ),
              formGap,
              if (shown.isEmpty)
                Text(_emptyFilter, style: Theme.of(context).textTheme.bodyLarge)
              else
                for (final complaint in shown) ...[
                  _ComplaintRow(
                    complaint: complaint,
                    enlarged: enlarged,
                    titleStyle: titleStyle,
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}

Widget _complaintScrollView({
  required bool enlarged,
  required EdgeInsets padding,
  required List<Widget> children,
}) {
  if (!enlarged) return ListView(padding: padding, children: children);
  // A tall description can put the next row past the list's build range.
  return SingleChildScrollView(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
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

/// One complaint: its message, the room and tenant, the property and the
/// date, and its status and classification.
class _ComplaintRow extends StatelessWidget {
  const _ComplaintRow({
    required this.complaint,
    required this.enlarged,
    required this.titleStyle,
  });

  final ComplaintSummary complaint;
  final bool enlarged;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) {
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
      style: enlarged ? titleStyle : null,
    );
    void openComplaint() => context.go('/keluhan/${complaint.id}');
    final tile = ListTile(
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
    return Card(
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
    );
  }
}
