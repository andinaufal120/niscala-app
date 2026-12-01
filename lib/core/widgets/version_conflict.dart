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

/// Shows a persistent edit conflict in this record's scrollable detail.
class VersionConflictBody extends ConsumerStatefulWidget {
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
  ConsumerState<VersionConflictBody> createState() =>
      _VersionConflictBodyState();
}

class _VersionConflictBodyState extends ConsumerState<VersionConflictBody> {
  final _scrollController = ScrollController(keepScrollOffset: false);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _versionConflictProvider((widget.resource, widget.id));
    ref.listen(provider, (_, next) {
      if (next == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _scrollController.hasClients &&
            ref.read(provider) == next) {
          _scrollController.jumpTo(0);
        }
      });
    });
    final notice = ref.watch(provider);

    final colors = Theme.of(context).colorScheme;
    // A stable scroll body lets detail actions finish when the notice changes.
    return NestedScrollView(
      controller: _scrollController,
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        if (notice != null)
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
          ),
      ],
      body: widget.child,
    );
  }
}
