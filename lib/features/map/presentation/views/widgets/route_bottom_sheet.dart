import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hand_by_hand/core/config/app_keys_localization.dart';

import 'package:hand_by_hand/features/accessible_places/domain/entities/place_entitiy.dart';
import 'package:hand_by_hand/features/map/domain/entities/route_info.dart';
import '../../utils/route_formatter.dart';

/// Bottom sheet shown once a route is computed: place name, distance, ETA.
class RouteBottomSheet extends StatelessWidget {
  final PlaceEntitiy place;
  final RouteInfo route;
  final VoidCallback onClear;

  const RouteBottomSheet({
    super.key,
    required this.place,
    required this.route,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();

    final distance = RouteFormatter.formatDistance(
      route.distanceMeters,
      locale: locale,
      kmUnit: MapKeys.km.tr(),
      mUnit: MapKeys.m.tr(),
    );
    final eta = RouteFormatter.formatDuration(
      route.durationSeconds,
      locale: locale,
      minUnit: MapKeys.min.tr(),
      hourUnit: MapKeys.hour.tr(),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.place, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    place.name,
                    style: theme.textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: MapKeys.clearRoute.tr(),
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    onClear();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            if (place.description?.isNotEmpty ?? false) ...[
              const SizedBox(height: 4),
              Text(
                place.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _RouteMetric(
                    icon: Icons.route,
                    label: MapKeys.distance.tr(),
                    value: distance,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RouteMetric(
                    icon: Icons.schedule,
                    label: MapKeys.eta.tr(),
                    value: eta,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _RouteMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RouteMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
