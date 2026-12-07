import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../domain/password_validation.dart';

/// Live checklist of password requirements shown below the password field.
/// Requirements turn green with a check as the user satisfies them.
class PasswordRequirementsHint extends StatelessWidget {
  const PasswordRequirementsHint({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final requirements = PasswordValidation.evaluate(password);

    return Padding(
      padding: EdgeInsets.only(top: 8.h, left: 4.w, right: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'auth.password_requirements_title'.tr(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: 4.h),
          ...requirements.map(
            (requirement) => Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Row(
                children: [
                  Icon(
                    requirement.isMet ? Icons.check_circle : Icons.cancel,
                    size: 16.r,
                    color: requirement.isMet ? Colors.green : Colors.red,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      requirement.key.tr(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: requirement.isMet
                                ? Colors.green
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
