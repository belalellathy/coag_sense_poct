import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';

/// Rounded teal badge with a water-drop icon.
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
        ),
        child: Icon(
          Icons.water_drop_outlined,
          color: colorScheme.primary,
          size: (size / 2).r,
        ),
      ),
    );
  }
}
