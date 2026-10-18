import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hand_by_hand/core/config/app_colors.dart';
import 'package:hand_by_hand/core/config/app_keys_localization.dart';
import 'package:hand_by_hand/core/utils/helper/theme_cubit.dart';
import 'package:hand_by_hand/core/widgets/custom_snackbar.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  // Tracks the user's in-screen selection before they commit with the button.
  late String _selectedCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedCode = context.locale.languageCode;
  }

  void _apply() {
    final newLocale = Locale(_selectedCode);
    // Already selected → nothing to do.
    if (newLocale.languageCode == context.locale.languageCode) {
      Navigator.of(context).pop();
      return;
    }

    // Persist and apply the new locale through ThemeCubit and EasyLocalization
    context.read<ThemeCubit>().changeLanguage(context, newLocale);

    CustomSnackBar.show(
      context,
      message: AppKeys.langChangedSuccess.tr(),
      backgroundColor: AppColors.success,
      icon: Icons.check_circle_rounded,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: theme.appBarTheme.foregroundColor ?? theme.colorScheme.onSurface,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppKeys.langScreenTitle.tr(),
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: theme.appBarTheme.titleTextStyle?.color ?? theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Hero illustration + subtitle ────────────────────────────
            const _HeroSection(),

            // ── Language cards ──────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LanguageCard(
                      code: 'en',
                      flagEmoji: '🇬🇧',
                      primaryLabel: AppKeys.langEnglishName.tr(),
                      nativeLabel: AppKeys.langEnglishNative.tr(),
                      isSelected: _selectedCode == 'en',
                      onTap: () => setState(() => _selectedCode = 'en'),
                    ),
                    SizedBox(height: 16.h),
                    _LanguageCard(
                      code: 'ar',
                      flagEmoji: '🇸🇦',
                      primaryLabel: AppKeys.langArabicName.tr(),
                      nativeLabel: AppKeys.langArabicNative.tr(),
                      isSelected: _selectedCode == 'ar',
                      onTap: () => setState(() => _selectedCode = 'ar'),
                    ),
                  ],
                ),
              ),
            ),

            // ── Save button ─────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
              child: _SaveButton(
                onPressed: _apply,
                isChanged: _selectedCode != context.locale.languageCode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hero section ──────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.h),
      child: Column(
        children: [
          // Language globe icon with gradient background
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.language_rounded,
              size: 38.sp,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            AppKeys.langScreenTitle.tr(),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 6.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Text(
              AppKeys.langScreenSubtitle.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                color: theme.textTheme.bodyMedium?.color ?? AppColors.greyDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Language card ─────────────────────────────────────────────────────────────

class _LanguageCard extends StatelessWidget {
  final String code;
  final String flagEmoji;
  final String primaryLabel;
  final String nativeLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.code,
    required this.flagEmoji,
    required this.primaryLabel,
    required this.nativeLabel,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final unselectedBorderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.greyLight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: isDark ? 0.15 : 0.08)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isSelected ? AppColors.primary : unselectedBorderColor,
          width: isSelected ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.25)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 18.h,
            ),
            child: Row(
              children: [
                // Flag
                Text(flagEmoji, style: TextStyle(fontSize: 34.sp)),
                SizedBox(width: 16.w),

                // Labels
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryLabel,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        nativeLabel,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: theme.textTheme.bodyMedium?.color ??
                              (isDark ? Colors.white70 : AppColors.greyDark),
                        ),
                      ),
                    ],
                  ),
                ),

                // Selection indicator
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isSelected
                      ? Container(
                          key: const ValueKey('selected'),
                          width: 26.w,
                          height: 26.h,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16.sp,
                            color: Colors.white,
                          ),
                        )
                      : Container(
                          key: const ValueKey('unselected'),
                          width: 26.w,
                          height: 26.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.3)
                                  : AppColors.greyDark.withValues(alpha: 0.4),
                              width: 2,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Save button ───────────────────────────────────────────────────────────────

class _SaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isChanged;

  const _SaveButton({
    required this.onPressed,
    required this.isChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: isChanged ? 4 : 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isChanged
                  ? Icons.check_circle_outline_rounded
                  : Icons.arrow_back_rounded,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              AppKeys.langSaveButton.tr(),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
