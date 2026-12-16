import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala/core/format.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/section_card.dart';
import 'package:niscala/core/widgets/status_badge.dart';
import 'package:niscala/features/complaints/complaint_labels.dart';
import 'package:niscala_api/api.dart';

/// A complaint status, urgency or classification state as a text badge.
class ComplaintBadge extends StatelessWidget {
  ComplaintBadge.withdrawn({super.key})
    : _style = (label: 'Ditarik', colors: (tokens) => tokens.readOnly);

  ComplaintBadge.status(ComplaintStatus status, {super.key})
    : _style = complaintStatusStyles[status]!;

  ComplaintBadge.urgency(ComplaintUrgency urgency, {super.key})
    : _style = complaintUrgencyStyles[urgency]!;

  ComplaintBadge.classification(ComplaintClassificationState state, {super.key})
    : _style = complaintClassificationStyles[state]!;

  final ComplaintBadgeStyle _style;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(
      label: _style.label,
      colors: _style.colors(NiscalaTokens.of(context)),
    );
  }
}

/// The three steps of a complaint, from new to done: one bar per step, filled
/// up to the current status, with its label under the bar. Read as one item,
/// "Status: <label>".
class ComplaintStatusSteps extends StatelessWidget {
  const ComplaintStatusSteps({super.key, required this.status});

  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium;
    final current = ComplaintStatus.values.indexOf(status);
    return Semantics(
      label: 'Status: ${complaintStatusStyles[status]!.label}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (i, _) in ComplaintStatus.values.indexed) ...[
                if (i > 0) const SizedBox(width: NiscalaSpacing.xs),
                Expanded(
                  child: SizedBox(
                    height: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i <= current
                            ? NiscalaColors.primary
                            : NiscalaColors.neutralSoft,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: NiscalaSpacing.xs),
          Row(
            children: [
              for (final (i, step) in ComplaintStatus.values.indexed) ...[
                if (i > 0) const SizedBox(width: NiscalaSpacing.xs),
                Expanded(
                  child: Text(
                    complaintStatusStyles[step]!.label,
                    style: i == current
                        ? labelStyle?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: NiscalaColors.text,
                          )
                        : labelStyle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The Kategori and Urgensi of a classification side by side, each under its
/// muted label.
class ComplaintClassificationValues extends StatelessWidget {
  const ComplaintClassificationValues({
    super.key,
    required this.classification,
  });

  final ComplaintClassification classification;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _LabelledValue(
            label: 'Kategori',
            child: Text(classification.category),
          ),
        ),
        const SizedBox(width: NiscalaSpacing.l),
        Expanded(
          child: _LabelledValue(
            label: 'Urgensi',
            child: ComplaintBadge.urgency(classification.urgency),
          ),
        ),
      ],
    );
  }
}

/// A note about AI output: a divider, then [text] in small muted type.
class AiDisclaimerNote extends StatelessWidget {
  const AiDisclaimerNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: NiscalaSpacing.s),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _LabelledValue extends StatelessWidget {
  const _LabelledValue({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: NiscalaSpacing.xs),
        child,
      ],
    );
  }
}

/// Shown in place of a complaint photo whose bytes cannot be decoded.
const unreadablePhotoMessage = 'Foto tidak dapat ditampilkan.';

/// The photo of a complaint as a row that opens it full screen. Assistive
/// technology reads the photo with the day the complaint was sent, e.g. "Foto
/// keluhan, 18 Okt 2026".
class ComplaintPhotoTile extends ConsumerWidget {
  const ComplaintPhotoTile({
    super.key,
    required this.sentAt,
    required this.complaintId,
    required this.onOpen,
  });

  final DateTime sentAt;
  final String complaintId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(complaintPhotoBytesProvider(complaintId));
    // A container of its own, so the label is not folded into the card around
    // the tile, and TalkBack reads the photo as one button.
    return Semantics(
      container: true,
      button: true,
      label: 'Foto keluhan, ${formatDate(sentAt.toLocal())}',
      excludeSemantics: true,
      onTap: onOpen,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: photo.when(
          data: (bytes) => Image.memory(
            bytes,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const Icon(Icons.photo_outlined),
          ),
          loading: () => const Icon(Icons.photo_outlined),
          error: (_, _) => const Icon(Icons.photo_outlined),
        ),
        title: const Text('Foto keluhan'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onOpen,
      ),
    );
  }
}

/// The current complaint status on the main detail surface.
class ComplaintStatusPanel extends StatelessWidget {
  const ComplaintStatusPanel({
    super.key,
    required this.status,
    required this.withdrawn,
    this.announceChanges = false,
  });

  final ComplaintStatus status;
  final bool withdrawn;
  final bool announceChanges;

  @override
  Widget build(BuildContext context) => CardTheme(
    data: Theme.of(context).cardTheme.copyWith(
      color: NiscalaColors.primarySoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NiscalaRadius.card),
      ),
    ),
    child: SectionCard(
      title: 'Status',
      child: Semantics(
        container: true,
        liveRegion: announceChanges,
        child: withdrawn
            ? ComplaintBadge.withdrawn()
            : ComplaintStatusSteps(status: status),
      ),
    ),
  );
}

/// Recorded status changes, shown in the order received with handling notes.
class ComplaintStatusHistory extends StatelessWidget {
  const ComplaintStatusHistory({super.key, required this.changes});

  final List<ComplaintStatusChange> changes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Riwayat status',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final change in changes)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: NiscalaColors.fieldBorder),
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: NiscalaSpacing.m,
                  top: NiscalaSpacing.xs,
                  bottom: NiscalaSpacing.m,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      change.event == ComplaintHistoryEvent.withdrawn
                          ? 'Ditarik'
                          : complaintStatusStyles[change.status]!.label,
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      formatDate(change.changedAt.toLocal()),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (change.handlingNote case final note?) ...[
                      const SizedBox(height: NiscalaSpacing.xs),
                      Text(
                        note,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

/// The tenant's optional assessment, independent of management triage.
class TenantUrgencyField extends StatelessWidget {
  const TenantUrgencyField({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final ComplaintUrgency? value;
  final ValueChanged<ComplaintUrgency?>? onChanged;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: 'Urgensi menurut Anda',
    required: false,
    child: DropdownButton<ComplaintUrgency?>(
      value: value,
      isExpanded: true,
      items: [
        const DropdownMenuItem<ComplaintUrgency?>(
          value: null,
          child: Text('Tidak dipilih'),
        ),
        for (final urgency in ComplaintUrgency.values)
          DropdownMenuItem<ComplaintUrgency?>(
            value: urgency,
            child: Text(complaintUrgencyStyles[urgency]!.label),
          ),
      ],
      onChanged: onChanged,
    ),
  );
}
