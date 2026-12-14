import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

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
  /// حساب مواقيت الصلاة حسب إحداثيات المستخدم (أو المحرق كقيمة احتياطية آمنة)
  static Future<PrayerTimesResult> getPrayerTimes() async {
    double latitude = 26.2572;
    double longitude = 50.6119;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
          );
          latitude = pos.latitude;
          longitude = pos.longitude;
        }
      }
    } catch (_) {
      // استخدام الإحداثيات الاحتياطية في حال تعذّر الوصول للموقع
    }

    final coordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.umm_al_qura.getParameters();
    params.madhab = Madhab.shafi;

    final now = DateTime.now();
    final dateComponents = DateComponents.from(now);
    final prayerTimes = PrayerTimes(coordinates, dateComponents, params);

    final formatter = DateFormat('hh:mm a', 'ar');
    final Map<String, String> formatted = {
      'الفجر': formatter.format(prayerTimes.fajr),
      'الشروق': formatter.format(prayerTimes.sunrise),
      'الظهر': formatter.format(prayerTimes.dhuhr),
      'العصر': formatter.format(prayerTimes.asr),
      'المغرب': formatter.format(prayerTimes.maghrib),
      'العشاء': formatter.format(prayerTimes.isha),
    };

    final next = prayerTimes.nextPrayer();
    DateTime nextTime = prayerTimes.nextPrayerTime() ??
        prayerTimes.fajr.add(const Duration(days: 1));
    String nextName = _arabicPrayerName(next);

    if (next == Prayer.none) {
      nextName = 'الفجر';
      nextTime = prayerTimes.fajr.add(const Duration(days: 1));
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
