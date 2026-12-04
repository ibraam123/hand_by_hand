import 'package:flutter/material.dart';

import '../../../../accessible_places/domain/entities/place_entitiy.dart';

/// Tappable map marker for a place. Highlights when selected.
class PlaceMarker extends StatelessWidget {
  final PlaceEntitiy place;
  final bool selected;
  final VoidCallback onTap;

  const PlaceMarker({
    super.key,
    required this.place,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: place.name,
      button: true,
      hint: selected ? null : 'Shows route to ${place.name}',
      child: Tooltip(
        message: place.name,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selected)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                ),
              Icon(
                Icons.location_on,
                size: selected ? 40 : 32,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
