/// All user-facing copy. Neutral, clinical wording only.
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
  static const String liveMonitorTitle = 'Live Monitor';
  static const String historyTitle = 'History';

  // Monitoring copy
  static const String latestReadingLabel = 'Latest reading';
  static const String secondsUnit = 'sec';
  static const String inrUnit = 'INR';
  static const String baselineAlignmentCopy =
      'Readings align with your calibrated baseline.';

  // Neutral status labels
  static const String statusNormal = 'Normal';
  static const String statusClottingRisk = 'Clotting Risk';
  static const String statusBleedingRisk = 'Bleeding Risk';

  // Live Monitor
  static const String greetingMorning = 'Good morning';
  static const String greetingAfternoon = 'Good afternoon';
  static const String greetingEvening = 'Good evening';
  static const String lastUpdatedPrefix = 'Last updated: ';
  static const String noReadingsYet = 'No readings yet';
  static const String connectionSynced = 'Synced via Firebase';
  static const String connectionOffline = 'Offline';
  static const String sensorBannerCopy =
      'Insert test strip & press start on your POCT device to sync new '
      'readings automatically.';
  static const String ptLabel = 'PT';
  static const String inrLabel = 'INR';
  static const String ptCaption = 'Prothrombin Time';
  static const String inrCaption = 'Intl. Norm. Ratio';
  static const String liveBadgeLabel = 'Live';
  static const String lastReadingBadgeLabel = 'Last reading';
  static const String emptyValue = '--';
  static const String statusCardNormalTitle = 'Status: Normal Coagulation';
  static const String statusCardClottingTitle = 'Status: Clotting Risk';
  static const String statusCardBleedingTitle = 'Status: Bleeding Risk';
  static const String clottingStatusCopy =
      "Recent readings suggest faster clotting than your reference range. "
      "Follow your clinician's guidance.";
  static const String bleedingStatusCopy =
      "Recent readings suggest slower clotting than your reference range. "
      "Follow your clinician's guidance.";
  static const String recentReadingsTitle = 'Recent 5 Readings';
  static const String recentReadingsSubtitle =
      'Synced from Firebase Realtime DB';
  static const String recentReadingsMockSubtitle = 'Simulated readings (debug)';
  static String ptDeltaLine(String delta, String baseline) =>
      '${delta}s vs $baseline base';
  static String inrDeltaLine(String delta, String baseline) =>
      '$delta vs $baseline base';
  static const String invalidReadingNotice = 'Latest reading was invalid.';
  static const String readingsLoadFailed =
      "We couldn't load your readings. Check your connection and try again.";
  static const String chartSemanticsLabel = 'INR trend for recent readings';
  static const String connectionPillSemanticsLabel = 'Connection status';
  static const String statusCardSemanticsLabel = 'Coagulation status';

  // Sign in
  static const String signInTitle = 'Sign In';
  static const String signInHelper =
      'Connect to your calibrated POCT patient profile.';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Password';
  static const String forgotPasswordLink = 'Forgot Password?';
  static const String loginButton = 'Login';
  static const String encryptedSyncNotice =
      'Encrypted Firebase Realtime Health Sync';
  static const String noAccountPrompt = "Don't have an account?";
  static const String signUpLink = 'Sign Up';

  // Forgot password dialog
  static const String forgotPasswordDialogTitle = 'Reset Password';
  static const String forgotPasswordDialogHelper =
      'Enter your account email to receive a reset link.';
  static const String sendAction = 'Send';
  static const String cancelAction = 'Cancel';
  static const String closeAction = 'Close';
  static const String resetLinkSentMessage =
      'If an account exists for this address, a reset link has been sent';

  // Create account / recovery
  static const String createAccountTitle = 'Create Account';
  static const String createAccountSubtitle =
      'Patient registration & baseline setup';
  static const String patientInformationTitle = 'Patient Information';
  static const String fullNameLabel = 'Full Name';
  static const String ageLabel = 'Age';
  static const String genderLabel = 'Gender';
  static const String genderSelectHint = 'Select';
  static const String baselineSectionTitle =
      'Baseline Lab Values for Calibration';
  static const String baselineSectionDescription =
      'Your most recent clinical lab values calibrate the monitor to detect '
      'personal clotting or bleeding deviations.';
  static const String lastLabPtLabel = 'Last Lab PT (seconds)';
  static const String lastLabInrLabel = 'Last Lab INR';
  static const String anticoagulantsLabel =
      'Taking Anticoagulants (e.g., Warfarin)';
  static const String anticoagulantsHelper =
      'Indicate if you are currently taking blood-thinning medication';
  static const String createAccountCalibrateButton =
      'Create Account & Calibrate';
  static const String retrySaveProfile = 'Retry saving profile';

  // Reference range helper text (values come from CoagulationConstants)
  static String ptReferenceRange(String minimum, String maximum) =>
      'Typical reference range: $minimum – $maximum sec';
  static String inrReferenceRange(
    String minimum,
    String maximum,
    String therapyMinimum,
    String therapyMaximum,
  ) =>
      'Typical reference range: $minimum – $maximum '
      '(or $therapyMinimum – $therapyMaximum on therapy)';

  // Validation errors
  static const String invalidEmail = 'Enter a valid email address.';
  static String emailTooLong(int maximum) =>
      'Use $maximum characters or fewer for your email.';
  static const String signInPasswordRequired = 'Enter your password.';
  static const String weakPassword =
      'Password is too weak. Use at least 6 characters.';
  static const String fullNameRequired = 'Enter your full name.';
  static String fullNameTooLong(int maximum) =>
      'Use $maximum characters or fewer for your full name.';
  static String ageRangeError(int minimum, int maximum) =>
      'Enter an age between $minimum and $maximum.';
  static const String genderRequired = 'Select a gender.';
  static const String ptRequired = 'Enter your last lab PT.';
  static const String inrRequired = 'Enter your last lab INR.';
  static String ptRangeError(String minimum, String maximum) =>
      'Enter a PT value between $minimum and $maximum seconds.';
  static String inrRangeError(String minimum, String maximum) =>
      'Enter an INR value between $minimum and $maximum.';

  // Auth / profile failures
  static const String invalidCredentials = 'Incorrect email or password.';
  static const String emailAlreadyInUse =
      'An account already exists for this email.';
  static const String networkError =
      'Network error. Check your connection and try again.';
  static const String tooManyRequests =
      'Too many attempts. Please wait a moment and try again.';
  static const String userDisabled =
      'This account has been disabled. Contact support.';
  static const String profileSaveFailed =
      "We couldn't save your profile. Please retry.";
  static const String unknownError = 'Something went wrong. Please try again.';

  // Session screens and actions
  static const String retryAction = 'Retry';
  static const String signOutAction = 'Sign Out';
  static const String backTooltip = 'Back';
  static const String splashSemanticsLabel = 'Loading your session';

  // Configuration failure screen
  static const String configurationErrorTitle = 'Configuration error';

  // History
  static const String historyConnectionSynced = 'Synced';
  static const String historyTrendsTitle = 'PT & INR Trends';
  static const String historyMetricPt = 'PT (s)';
  static const String historyFilterDay = 'Day';
  static const String historyFilterWeek = 'Week';
  static const String historyFilterMonth = 'Month';
  static const String historyBaselineLabel = 'Baseline';
  static const String historyNormalBandLabel = 'Normal Therapeutic Zone';
  static const String historyNoReadings = 'No readings in this range.';
  static const String historyLogsTitle = 'Measurement Logs';
  static const String historyShowMore = 'Show more';
  static const String statusInvalid = 'Invalid';
  static String historyBaselineSubtitle(
    String fullName,
    String ptSeconds,
    String inr,
  ) => '$fullName · Baseline PT $ptSeconds / INR $inr';
  static String historyEntriesCount(int count) =>
      count == 1 ? '1 entry' : '$count entries';
  static String historyLogLine(String pt, String inr) =>
      '$ptLabel $pt • $inrLabel $inr';
  static String historyChartSemanticsLabel(String metric, int count) =>
      '$metric trend chart, $count readings';
  static String historyLogRowSemanticsLabel(
    String timestamp,
    String valueLine,
    String status,
  ) => '$timestamp, $valueLine, $status';
}
