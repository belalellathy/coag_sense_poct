import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Coagulation status semantics. These are reserved for coagulation status and
/// therapeutic-range indicators only — never for generic UI state.
enum SemanticStatus { normal, warning, critical }

/// Semantic status colors, reachable with `Theme.of(context)`.
///
/// ```dart
/// final colors = Theme.of(context).extension<StatusColors>()!;
/// ```
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.normal,
    required this.normalContainer,
    required this.onNormalContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.critical,
    required this.criticalContainer,
    required this.onCriticalContainer,
  });

  /// The single status palette used by the light theme.
  static const StatusColors standard = StatusColors(
    normal: AppColors.statusNormal,
    normalContainer: AppColors.statusNormalContainer,
    onNormalContainer: AppColors.onStatusNormalContainer,
    warning: AppColors.statusWarning,
    warningContainer: AppColors.statusWarningContainer,
    onWarningContainer: AppColors.onStatusWarningContainer,
    critical: AppColors.statusCritical,
    criticalContainer: AppColors.statusCriticalContainer,
    onCriticalContainer: AppColors.onStatusCriticalContainer,
  );

  final Color normal;
  final Color normalContainer;
  final Color onNormalContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color critical;
  final Color criticalContainer;
  final Color onCriticalContainer;

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>() ?? standard;

  /// Container (background) and foreground pair for a status.
  ({Color background, Color foreground}) resolve(SemanticStatus status) {
    return switch (status) {
      SemanticStatus.normal => (
        background: normalContainer,
        foreground: onNormalContainer,
      ),
      SemanticStatus.warning => (
        background: warningContainer,
        foreground: onWarningContainer,
      ),
      SemanticStatus.critical => (
        background: criticalContainer,
        foreground: onCriticalContainer,
      ),
    };
  }

  @override
  StatusColors copyWith({
    Color? normal,
    Color? normalContainer,
    Color? onNormalContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? critical,
    Color? criticalContainer,
    Color? onCriticalContainer,
  }) {
    return StatusColors(
      normal: normal ?? this.normal,
      normalContainer: normalContainer ?? this.normalContainer,
      onNormalContainer: onNormalContainer ?? this.onNormalContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      critical: critical ?? this.critical,
      criticalContainer: criticalContainer ?? this.criticalContainer,
      onCriticalContainer: onCriticalContainer ?? this.onCriticalContainer,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) {
      return this;
    }
    return StatusColors(
      normal: Color.lerp(normal, other.normal, t)!,
      normalContainer: Color.lerp(normalContainer, other.normalContainer, t)!,
      onNormalContainer: Color.lerp(
        onNormalContainer,
        other.onNormalContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalContainer: Color.lerp(
        criticalContainer,
        other.criticalContainer,
        t,
      )!,
      onCriticalContainer: Color.lerp(
        onCriticalContainer,
        other.onCriticalContainer,
        t,
      )!,
    );
  }
}
