import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Connection pill with a dot. The dot pulses only while connected and only
/// when the platform allows motion.
class ConnectionStatusPill extends StatefulWidget {
  const ConnectionStatusPill({
    required this.isConnected,
    this.connectedLabel = AppStrings.connectionSynced,
    super.key,
  });

  final bool isConnected;
  final String connectedLabel;

  @override
  State<ConnectionStatusPill> createState() => _ConnectionStatusPillState();
}

class _ConnectionStatusPillState extends State<ConnectionStatusPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.livePulse,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant ConnectionStatusPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    if (widget.isConnected && !_reduceMotion) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
      return;
    }
    _pulse.stop();
    _pulse.value = 1;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final connected = widget.isConnected;
    final background = connected
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainer;
    final foreground = connected
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;
    final label = connected
        ? widget.connectedLabel
        : AppStrings.connectionOffline;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${AppStrings.connectionPillSemanticsLabel}: $label',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.space12.w,
          vertical: AppDimensions.space8.h,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: _opacity,
              child: Container(
                width: AppDimensions.space8.w,
                height: AppDimensions.space8.w,
                decoration: BoxDecoration(
                  color: foreground,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(width: AppDimensions.space8.w),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.labelSm(color: foreground),
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
