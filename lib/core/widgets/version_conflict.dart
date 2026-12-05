import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/api_failure.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/error_view.dart';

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
  bool revealed = false;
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

/// Keeps the conflict notice in the record's scroll view across reloads.
class VersionedDetail<T> extends StatefulWidget {
  const VersionedDetail({
    super.key,
    required this.record,
    required this.resource,
    required this.id,
    required this.onRetry,
    required this.data,
  });

  final AsyncValue<T> record;
  final VersionedResource resource;
  final String id;
  final VoidCallback onRetry;
  final Widget Function(T record, Widget notice) data;

  @override
  State<VersionedDetail<T>> createState() => _VersionedDetailState<T>();
}

class _VersionedDetailState<T> extends State<VersionedDetail<T>> {
  final _noticeKey = GlobalKey<_VersionConflictNoticeState>();
  final _retryFocus = FocusNode();

  @override
  void dispose() {
    _retryFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant VersionedDetail<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record != widget.record) {
      _noticeKey.currentState?._revealReloadFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _VersionConflictNotice(
      key: _noticeKey,
      resource: widget.resource,
      id: widget.id,
      retryFocus: _retryFocus,
    );
    return widget.record.when(
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
      ),
      error: (error, _) => ErrorView(
        leading: notice,
        message: errorMessageFor(error),
        onRetry: widget.onRetry,
        retryFocusNode: _retryFocus,
      ),
      data: (record) => widget.data(record, notice),
    );
  }
}

class _VersionConflictNotice extends ConsumerStatefulWidget {
  const _VersionConflictNotice({
    super.key,
    required this.resource,
    required this.id,
    required this.retryFocus,
  });

  final VersionedResource resource;
  final String id;
  final FocusNode retryFocus;

  @override
  ConsumerState<_VersionConflictNotice> createState() =>
      _VersionConflictNoticeState();
}

class _VersionConflictNoticeState
    extends ConsumerState<_VersionConflictNotice> {
  final _noticeFocus = FocusNode();
  final _dismissFocus = FocusNode();
  bool _showFocusHighlight = false;

  void _revealReloadFocus() {
    // Reloading can move the notice or resize its scroll view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      final focusManager = FocusManager.instance;
      focusManager.applyFocusChangesIfNeeded();
      final focus = focusManager.primaryFocus;
      if (focus != _dismissFocus && focus != widget.retryFocus) return;
      final target = focus?.context;
      if (target != null && target.mounted) _revealFocus(target);
    });
  }

  @override
  void dispose() {
    _noticeFocus.dispose();
    _dismissFocus.dispose();
    super.dispose();
  }

  void _dismiss(_VersionConflict conflict) {
    final restoreKeyboardFocus =
        _noticeFocus.hasPrimaryFocus || _dismissFocus.hasPrimaryFocus;
    if (restoreKeyboardFocus && widget.retryFocus.context?.mounted == true) {
      widget.retryFocus.requestFocus();
    }
    conflict.dismiss();
    if (!restoreKeyboardFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      final focusManager = FocusManager.instance;
      focusManager.applyFocusChangesIfNeeded();
      final scope = FocusScope.of(context);
      final restored = focusManager.primaryFocus;
      if (restored == null || restored is FocusScopeNode) {
        scope.nextFocus();
        return;
      }
      final restoredContext = restored.context;
      if (restoredContext == null ||
          !restoredContext.mounted ||
          restored.enclosingScope != scope) {
        return;
      }
      _revealFocus(restoredContext);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = _versionConflictProvider((widget.resource, widget.id));
    final notice = ref.watch(provider);
    if (notice == null) return const SizedBox.shrink();
    if (!notice.revealed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || notice.revealed || ref.read(provider) != notice) return;
        // The detail and its reload error share this occurrence.
        notice.revealed = true;
        final position = Scrollable.maybeOf(context)?.position;
        if (position != null) position.jumpTo(position.minScrollExtent);
        if (ModalRoute.isCurrentOf(context) == false) return;
        _noticeFocus.requestFocus();
      });
    }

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
              FocusableActionDetector(
                focusNode: _noticeFocus,
                onShowFocusHighlight: (show) =>
                    setState(() => _showFocusHighlight = show),
                child: Semantics(
                  liveRegion: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: _showFocusHighlight
                          ? Border.all(color: colors.onSecondaryContainer)
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(NiscalaSpacing.xs),
                      child: Text(
                        notice.message,
                        style: TextStyle(color: colors.onSecondaryContainer),
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  focusNode: _dismissFocus,
                  onPressed: () => _dismiss(ref.read(provider.notifier)),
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

void _revealFocus(BuildContext context) {
  final box = context.findRenderObject();
  final viewport = RenderAbstractViewport.maybeOf(box);
  final position = Scrollable.maybeOf(context)?.position;
  if (box == null || viewport == null || position == null) return;
  final start = viewport.getOffsetToReveal(box, 0).offset;
  final end = viewport.getOffsetToReveal(box, 1).offset;
  if (position.pixels < end || position.pixels > start) {
    Scrollable.ensureVisible(
      context,
      alignment: position.pixels > start ? 0 : 1,
    );
  }
}
