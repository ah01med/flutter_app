import 'package:belajarhub/models/user_model.dart';

double _roundCurrency(double value) {
  // Adding a small epsilon before rounding avoids floating point drift around .5 boundaries
  const double epsilon = 1e-10;
  const double factor = 100;
  return ((value + epsilon) * factor).round() / factor;
}

/// Calculates the final price of a tutoring session based on the hourly rate
/// and the session duration in minutes. The result is rounded to two decimals.
double calculateSessionPrice({
  required double hourlyRate,
  required int durationMinutes,
}) {
  if (hourlyRate < 0) {
    throw ArgumentError.value(hourlyRate, 'hourlyRate', 'Cannot be negative');
  }
  if (durationMinutes <= 0) {
    throw ArgumentError.value(
      durationMinutes,
      'durationMinutes',
      'Must be greater than zero',
    );
  }

  final hours = durationMinutes / 60;
  final price = hourlyRate * hours;
  return _roundCurrency(price);
}

/// Validates whether a session duration falls within the supported range and
/// matches the configured interval (default: 30-minute steps).
bool isValidSessionDuration(
  Duration duration, {
  Duration minDuration = const Duration(minutes: 30),
  Duration maxDuration = const Duration(hours: 3),
  int intervalMinutes = 30,
}) {
  if (duration < minDuration || duration > maxDuration) {
    return false;
  }
  final totalMinutes = duration.inMinutes;
  return totalMinutes % intervalMinutes == 0;
}

/// Filters the given list of tutors by optional subject keyword and/or maximum
/// hourly rate. The comparison is case-insensitive for subjects.
List<UserModel> filterTutors({
  required List<UserModel> tutors,
  String? subjectKeyword,
  double? maxHourlyRate,
}) {
  return tutors.where((tutor) {
    final matchesSubject = subjectKeyword == null ||
            subjectKeyword.trim().isEmpty
        ? true
        : tutor.subjects.any(
            (subject) =>
                subject.toLowerCase().contains(subjectKeyword.toLowerCase()),
          );

    final matchesRate =
        maxHourlyRate == null || tutor.hourlyRate <= maxHourlyRate;

    return matchesSubject && matchesRate;
  }).toList();
}

/// Deducts credits from a learner wallet without letting the balance go
/// negative. Returns the new balance or throws if the balance is insufficient.
double deductWalletCredits({
  required double currentBalance,
  required double deduction,
}) {
  if (currentBalance < 0) {
    throw ArgumentError.value(
        currentBalance, 'currentBalance', 'Cannot be negative');
  }
  if (deduction < 0) {
    throw ArgumentError.value(deduction, 'deduction', 'Cannot be negative');
  }
  if (deduction > currentBalance) {
    throw StateError('Insufficient credits');
  }
  final newBalance = currentBalance - deduction;
  return _roundCurrency(newBalance);
}
