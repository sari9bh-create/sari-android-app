import 'package:adhan/adhan.dart';

class PrayerTimesResult {
  final String nextPrayerName;
  final DateTime nextPrayerTime;
  final Duration remaining;
  final Map<String, String> allPrayersFormatted;

  PrayerTimesResult({
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.remaining,
    required this.allPrayersFormatted,
  });
}

class PrayerService {
  static Future<PrayerTimesResult> getPrayerTimes({
    double latitude = 26.2572,
    double longitude = 50.6119,
  }) async {
    final coordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.umm_al_qura.getParameters();
    params.madhab = Madhab.shafi;

    final now = DateTime.now();
    final prayerTimes = PrayerTimes(coordinates, DateComponents.from(now), params);

    String fmt(DateTime dt) {
      final hour24 = dt.hour;
      final period = hour24 >= 12 ? 'م' : 'ص';
      final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
      final h = hour12.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m $period';
    }

    final Map<String, String> formatted = {
      'الفجر': fmt(prayerTimes.fajr),
      'الشروق': fmt(prayerTimes.sunrise),
      'الظهر': fmt(prayerTimes.dhuhr),
      'العصر': fmt(prayerTimes.asr),
      'المغرب': fmt(prayerTimes.maghrib),
      'العشاء': fmt(prayerTimes.isha),
    };

    final next = prayerTimes.nextPrayer();
    DateTime nextTime;
    String nextName;

    if (next == Prayer.none) {
      nextName = 'الفجر';
      nextTime = prayerTimes.fajr.add(const Duration(days: 1));
    } else {
      nextName = _arabicPrayerName(next);
      nextTime = prayerTimes.timeForPrayer(next) ??
          prayerTimes.fajr.add(const Duration(days: 1));
    }

    final diff = nextTime.difference(now);
    final remaining = diff.isNegative ? Duration.zero : diff;

    return PrayerTimesResult(
      nextPrayerName: nextName,
      nextPrayerTime: nextTime,
      remaining: remaining,
      allPrayersFormatted: formatted,
    );
  }

  static String _arabicPrayerName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return 'الفجر';
      case Prayer.sunrise:
        return 'الشروق';
      case Prayer.dhuhr:
        return 'الظهر';
      case Prayer.asr:
        return 'العصر';
      case Prayer.maghrib:
        return 'المغرب';
      case Prayer.isha:
        return 'العشاء';
      case Prayer.none:
        return 'الفجر';
    }
  }

  static String formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
