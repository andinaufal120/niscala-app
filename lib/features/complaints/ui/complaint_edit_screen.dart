import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/action_footer.dart';
import 'package:niscala/core/widgets/detail_app_bar.dart';
import 'package:niscala/core/widgets/form_widgets.dart';
import 'package:niscala/core/widgets/labeled_field.dart';
import 'package:niscala/core/widgets/section_card.dart';
import 'package:niscala/features/complaints/data/complaint_repository.dart';
import 'package:niscala/features/complaints/ui/complaint_widgets.dart';
import 'package:niscala_api/api.dart';

class ComplaintEditScreen extends ConsumerStatefulWidget {
  const ComplaintEditScreen({super.key, required this.complaint});
  final Complaint complaint;
  @override
  ConsumerState<ComplaintEditScreen> createState() =>
      _ComplaintEditScreenState();
}

class _ComplaintEditScreenState extends ConsumerState<ComplaintEditScreen> {
  late final _description = TextEditingController(
    text: widget.complaint.description,
  );
  late ComplaintUrgency? _urgency = widget.complaint.tenantUrgency;
  var _busy = false;
  String? _error;
  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final description = _description.text.trim();
    if (description.runes.length < 10 || description.runes.length > 2000) {
      setState(
        () => _error = 'Deskripsi harus berisi 10 sampai 2000 karakter.',
      );
      return;
    }
    final descriptionChanged =
        description != widget.complaint.description.trim();
    final urgencyChanged = _urgency != widget.complaint.tenantUrgency;
    if (!descriptionChanged && !urgencyChanged) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final container = ProviderScope.containerOf(context, listen: false);
    final complaintId = widget.complaint.id;
    try {
      final changedDescription = descriptionChanged ? description : null;
      final ComplaintEditInput input = urgencyChanged && _urgency == null
          ? ClearComplaintUrgencyInput(description: changedDescription)
          : ComplaintEditInput(
              description: changedDescription,
              tenantUrgency: urgencyChanged ? _urgency : null,
            );
      await container
          .read(complaintRepositoryProvider)
          .edit(complaintId, input);
      container.invalidate(complaintDetailProvider(complaintId));
      container.invalidate(complaintListProvider);
      if (mounted) {
        if (ModalRoute.isCurrentOf(context) == true) {
          Navigator.of(context).pop();
        } else {
          setState(() => _busy = false);
        }
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is ApiFailure && error.code == 'COMPLAINT_NOT_NEW'
            ? 'Keluhan hanya dapat diubah saat berstatus Baru.'
            : errorMessageFor(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const DetailAppBar(title: 'Ubah Keluhan'),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(NiscalaSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[FormMessage(_error!), formGap],
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: 'Deskripsi keluhan',
                  required: true,
                  child: TextField(
                    controller: _description,
                    enabled: !_busy,
                    minLines: 4,
                    maxLines: null,
                  ),
                ),
                formGap,
                TenantUrgencyField(
                  value: _urgency,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _urgency = value),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: ActionFooter(
      primary: BusyButton(label: 'Simpan', busy: _busy, onPressed: _save),
    ),
  );
}
