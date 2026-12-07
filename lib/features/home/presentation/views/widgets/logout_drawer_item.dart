import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../core/config/app_keys_localization.dart';
import '../../../../../core/config/routes.dart';
import '../../../../auth/presentation/logic/auth_cubit.dart';

class LogoutDrawerItem extends StatelessWidget {
  const LogoutDrawerItem({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(General.logoutConfirmTitle.tr()),
        content: Text(General.logoutConfirmMessage.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(General.cancel.tr()),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.logout, color: Colors.white),
            label: Text(General.logout.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await authCubit.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (context.mounted) {
        GoRouter.of(context).go(AppRoutes.kSignInView);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: Text(tr(General.logout)),
        onTap: () => _confirmLogout(context),
      ),
    );
  }
}
