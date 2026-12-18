import '../../../core/constants/app_strings.dart';
import '../../../core/constants/time_constants.dart';

/// Device-local greeting and first-name extraction.
///
/// The clock is injectable so the time boundaries are testable. Pure Dart.
class GreetingService {
  GreetingService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// `Good morning` before 12:00, `Good afternoon` from 12:00 to 16:59,
  /// `Good evening` from 17:00.
  String greeting({DateTime? at}) {
    final time = (at ?? _clock()).toLocal();
    if (time.hour < TimeConstants.afternoonStartHour) {
      return AppStrings.greetingMorning;
    }
    if (time.hour < TimeConstants.eveningStartHour) {
      return AppStrings.greetingAfternoon;
    }
    return AppStrings.greetingEvening;
  }

  /// The first whitespace-separated token of [fullName].
  String firstName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }
}
