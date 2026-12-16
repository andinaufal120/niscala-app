import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:niscala/core/api/error_messages.dart';
import 'package:niscala/core/tokens.dart';
import 'package:niscala/core/widgets/empty_state.dart';
import 'package:niscala/core/widgets/error_view.dart';
import 'package:niscala/core/widgets/screen_header.dart';
import 'package:niscala/features/dashboard/data/dashboard_repository.dart';
import 'package:niscala/features/rooms/ui/room_widgets.dart';
import 'package:niscala_api/api.dart';

const _emptyMessage =
    'Belum ada properti. Hunian kamar akan tampil di sini setelah ada '
    'properti yang bisa Anda kelola.';
const _noRooms = 'Belum ada kamar di properti ini.';
const _summaryHeading = 'Ringkasan semua properti';

/// The occupancy of each property, with a summary across them when there are
/// several. Every figure is read from the API as returned.
class OccupancyDashboardScreen extends ConsumerWidget {
  const OccupancyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(occupancyDashboardProvider);
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeader(title: 'Beranda'),
          Expanded(
            child: dashboard.when(
              // Retrying after an error shows the spinner, not the old error.
              skipLoadingOnRefresh: false,
              loading: () => const Center(
                child: CircularProgressIndicator(semanticsLabel: 'Memuat'),
              ),
              error: (error, _) => ErrorView(
                message: errorMessageFor(error),
                onRetry: () => ref.invalidate(occupancyDashboardProvider),
              ),
              data: (dashboard) => _DashboardBody(dashboard: dashboard),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.dashboard});

  final OccupancyDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final items = dashboard.items;
    if (items.isEmpty) return const EmptyState(message: _emptyMessage);
    final summary = dashboard.summary;
    final showSummary = summary.propertyCount > 1;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(NiscalaSpacing.gutter),
          children: [
            if (showSummary) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: NiscalaColors.primarySoft,
                  borderRadius: BorderRadius.circular(NiscalaRadius.card),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(NiscalaSpacing.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Heading(_summaryHeading),
                      const SizedBox(height: NiscalaSpacing.s),
                      _Figures(
                        occupied: summary.occupiedRoomCount,
                        vacant: summary.vacantRoomCount,
                        roomCount: summary.roomCount,
                        percentage: summary.occupancyPercentage,
                        propertyCount: summary.propertyCount,
                        featured: true,
                        trackColor: NiscalaColors.surface,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: NiscalaSpacing.xxl),
            ],
            for (final (index, property) in items.indexed) ...[
              if (index > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: NiscalaSpacing.xl),
                  child: Divider(height: 1),
                ),
              _PropertySection(
                property: property,
                featured: !showSummary && index == 0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      container: true,
      child: Text(label, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _PropertySection extends StatelessWidget {
  const _PropertySection({required this.property, required this.featured});

  final PropertyOccupancy property;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(property.name),
        const SizedBox(height: NiscalaSpacing.xs),
        _Figures(
          occupied: property.occupiedRoomCount,
          vacant: property.vacantRoomCount,
          roomCount: property.roomCount,
          percentage: property.occupancyPercentage,
          featured: featured,
          trackColor: NiscalaColors.neutralSoft,
        ),
        const SizedBox(height: NiscalaSpacing.m),
        if (property.rooms.isEmpty)
          Text(_noRooms, style: Theme.of(context).textTheme.bodyLarge)
        else
          _RoomRoster(rooms: property.rooms),
      ],
    );
  }
}

/// The counts and the occupancy percentage of a property, or of all of them
/// when [propertyCount] is given.
class _Figures extends StatelessWidget {
  const _Figures({
    required this.occupied,
    required this.vacant,
    required this.roomCount,
    required this.percentage,
    required this.featured,
    required this.trackColor,
    this.propertyCount,
  });

  final int occupied;
  final int vacant;
  final int roomCount;
  final int percentage;
  final bool featured;
  final Color trackColor;
  final int? propertyCount;

  @override
  Widget build(BuildContext context) {
    final propertyCount = this.propertyCount;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: '$percentage%',
            children: [TextSpan(text: ' terisi', style: textTheme.labelLarge)],
          ),
          style: textTheme.headlineSmall?.copyWith(
            fontSize: featured ? 40 : 28,
            color: NiscalaColors.primaryStrong,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: NiscalaSpacing.s),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: percentage.clamp(0, 100) / 100,
            minHeight: 8,
            borderRadius: BorderRadius.circular(NiscalaRadius.badge),
            color: NiscalaColors.primary,
            backgroundColor: trackColor,
            trackGap: 0,
            stopIndicatorRadius: 0,
          ),
        ),
        const SizedBox(height: NiscalaSpacing.m),
        Wrap(
          spacing: NiscalaSpacing.l,
          runSpacing: NiscalaSpacing.xs,
          children: [
            Semantics(
              container: true,
              child: Text('$occupied Terisi', style: textTheme.labelLarge),
            ),
            Semantics(
              container: true,
              child: Text('$vacant Kosong', style: textTheme.labelLarge),
            ),
            Text('$roomCount kamar', style: textTheme.bodyLarge),
            if (propertyCount != null)
              Text('$propertyCount properti', style: textTheme.bodyLarge),
          ],
        ),
      ],
    );
  }
}

class _RoomRoster extends StatelessWidget {
  const _RoomRoster({required this.rooms});

  final List<OccupancyRoom> rooms;

  @override
  Widget build(BuildContext context) {
    const gap = NiscalaSpacing.s;
    final minimumWidth = 148 * MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + gap) / (minimumWidth + gap))
            .floor()
            .clamp(1, 3);
        final roomWidth = (constraints.maxWidth + gap) / columns - gap;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final room in rooms)
              SizedBox(
                width: roomWidth,
                child: _RoomTile(room: room),
              ),
          ],
        );
      },
    );
  }
}

/// One room with its number and written occupancy status.
class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room});

  final OccupancyRoom room;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NiscalaColors.surface,
          borderRadius: BorderRadius.circular(NiscalaRadius.small),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NiscalaSpacing.m,
            vertical: NiscalaSpacing.s,
          ),
          child: Wrap(
            spacing: NiscalaSpacing.s,
            runSpacing: NiscalaSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Kamar ${room.number}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              OccupancyBadge(occupancy: room.occupancy),
            ],
          ),
        ),
      ),
    );
  }
}
