import 'package:flutter/widgets.dart';

import '../constants/app_motion.dart';

/// Returns a zero duration when the platform asks for reduced motion, so
/// animations collapse instead of being removed from the widget tree.
Duration respectReducedMotion(BuildContext context, Duration duration) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Motion token for state changes, honouring reduced-motion settings.
Duration stateChangeDuration(BuildContext context) =>
    respectReducedMotion(context, AppMotion.stateChange);
