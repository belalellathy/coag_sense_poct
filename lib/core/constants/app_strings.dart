/// All user-facing copy. Neutral wording only: no "AI" branding anywhere.
abstract final class AppStrings {
  // App identity
  static const String appName = 'CoagSense POCT';
  static const String appSubtitle = 'Point-of-Care PT/INR & Impedance Monitor';

  // Navigation
  static const String liveMonitorTabLabel = 'Live Monitor';
  static const String historyTabLabel = 'History';
  static const String historyLinkLabel = 'History >';

  // Phase 1 placeholders
  static const String phase1Placeholder = 'Phase 1 placeholder';
  static const String signInTitle = 'Sign In';
  static const String createAccountTitle = 'Create Account';
  static const String liveMonitorTitle = 'Live Monitor';
  static const String historyTitle = 'History';

  // Temporary Phase 1 navigation buttons
  static const String goToCreateAccount = 'Go to Create Account';
  static const String goToMainShell = 'Go to Main Shell';

  // Monitoring copy
  static const String latestReadingLabel = 'Latest reading';
  static const String secondsUnit = 'sec';
  static const String previewRiskStatesLabel = 'Preview Risk States';
  static const String baselineAlignmentCopy =
      'Readings align with your calibrated baseline.';

  // Neutral status labels
  static const String statusNormal = 'Normal';
  static const String statusClottingRisk = 'Clotting Risk';
  static const String statusBleedingRisk = 'Bleeding Risk';

  // Registration
  static const String createAccountSubtitle =
      'Patient registration & baseline setup';
  static const String baselineSectionTitle =
      'Baseline Lab Values for Calibration';

  // Configuration failure screen
  static const String configurationErrorTitle = 'Configuration error';
}
