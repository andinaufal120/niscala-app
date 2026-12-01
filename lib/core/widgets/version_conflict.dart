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
    .family<_VersionConflict, String?, _Record>((_) => _VersionConflict());

class _VersionConflict extends Notifier<String?> {
  @override
  String? build() => null;

  void show(ApiFailure failure) => state = errorMessageFor(failure);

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

/// Shows a persistent edit conflict in this record's scrollable detail.
class VersionConflictBody extends ConsumerWidget {
  const VersionConflictBody({
    super.key,
    required this.resource,
    required this.id,
    required this.child,
  });

  final VersionedResource resource;
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _versionConflictProvider((resource, id));
    final message = ref.watch(provider);
    if (message == null) return child;

    final colors = Theme.of(context).colorScheme;
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
          child: ColoredBox(
            color: colors.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NiscalaSpacing.gutter,
                NiscalaSpacing.m,
                NiscalaSpacing.gutter,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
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
        ),
      ],
      body: child,
    );
  }
}
