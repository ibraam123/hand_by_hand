import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/config/app_keys_localization.dart';

import '../../logic/map_cubit.dart';

/// Dialogs explaining why location is needed, with a way forward:
/// open device settings, retry the permission request, or open the
/// app's own settings when the permission is permanently denied.
void showLocationServicesDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(MapKeys.locationNeededTitle.tr()),
      content: Text(MapKeys.locationNeededMessage.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(General.cancel.tr()),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.settings),
          label: Text(MapKeys.openLocationSettings.tr()),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            context.read<MapCubit>().openDeviceLocationSettings();
          },
        ),
      ],
    ),
  );
}

void showPermissionDeniedDialog(
  BuildContext context, {
  required bool permanentlyDenied,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(MapKeys.permissionNeededTitle.tr()),
      content: Text(
        permanentlyDenied
            ? MapKeys.permissionDeniedForeverMessage.tr()
            : MapKeys.permissionDeniedMessage.tr(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(General.cancel.tr()),
        ),
        FilledButton.icon(
          icon: Icon(permanentlyDenied
              ? Icons.settings_applications
              : Icons.refresh),
          label: Text(
            permanentlyDenied
                ? MapKeys.openAppSettings.tr()
                : MapKeys.retry.tr(),
          ),
          onPressed: () {
            Navigator.of(dialogContext).pop();
            if (permanentlyDenied) {
              context.read<MapCubit>().openTheAppSettings();
            } else {
              context.read<MapCubit>().retryLocation();
            }
          },
        ),
      ],
    ),
  );
}
