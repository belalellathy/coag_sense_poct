import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';

/// Card on `surfaceContainerLow` with a hairline `outlineVariant` border.
class AuthCard extends StatelessWidget {
  const AuthCard({required this.child, this.color, super.key});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.space16.w),
      decoration: BoxDecoration(
        color: color ?? colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppDimensions.borderWidth.w,
        ),
      ),
      child: child,
    );
  }
}

/// Tinted section used for the baseline lab values card.
class TintedSection extends StatelessWidget {
  const TintedSection({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.space16.w),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
      ),
      child: child,
    );
  }
}

/// Inner white card used inside [TintedSection].
class InnerCard extends StatelessWidget {
  const InnerCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.space12.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppDimensions.borderWidth.w,
        ),
      ),
      child: child,
    );
  }
}
