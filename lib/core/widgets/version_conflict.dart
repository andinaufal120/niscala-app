import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/tokens.dart';

/// Whether [failure] says the record changed since the edit form read it.
bool isVersionConflict(ApiFailure failure) =>
    failure.code == 'RESOURCE_VERSION_CONFLICT';

enum VersionedResource { property, room, tenant, manager, userAccount }

typedef _Record = (VersionedResource, String);

final _versionConflictProvider = NotifierProvider.autoDispose
    .family<_VersionConflict, _ConflictNotice?, _Record>(
      (_) => _VersionConflict(),
    );

class _ConflictNotice {
  _ConflictNotice(this.message);

  final String message;
}

class _VersionConflict extends Notifier<_ConflictNotice?> {
  @override
  _ConflictNotice? build() => null;

  void show(ApiFailure failure) =>
      state = _ConflictNotice(errorMessageFor(failure));

  void dismiss() => state = null;
}

void showVersionConflict(
  WidgetRef ref,
  VersionedResource resource,
  String id,
  ApiFailure failure,
) {
  ref.read(_versionConflictProvider((resource, id)).notifier).show(failure);
}

void clearVersionConflict(
  WidgetRef ref,
  VersionedResource resource,
  String id,
) {
  ref.invalidate(_versionConflictProvider((resource, id)));
}

/// Shows a persistent edit conflict inside this record's scroll view.
class VersionConflictNotice extends ConsumerWidget {
  const VersionConflictNotice({
    super.key,
    required this.resource,
    required this.id,
  });

  final VersionedResource resource;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _versionConflictProvider((resource, id));
    ref.listen(provider, (_, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || ref.read(provider) != next) return;
        final position = Scrollable.maybeOf(context)?.position;
        if (position != null) position.jumpTo(position.minScrollExtent);
      });
    });
    final notice = ref.watch(provider);
    if (notice == null) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: NiscalaSpacing.m),
      child: ColoredBox(
        color: colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NiscalaSpacing.m,
            NiscalaSpacing.m,
            NiscalaSpacing.m,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  notice.message,
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: ref.read(provider.notifier).dismiss,
                  child: Text(
                    'Tutup',
                    style: TextStyle(color: colors.onSecondaryContainer),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
