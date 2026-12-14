import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hijri/hijri_calendar.dart';

enum IslamicSeason {
  regular,
  ramadan,
  eid,
  hajj,
  friday,
}

class SariTheme {
  static IslamicSeason detectCurrentSeason() {
    final hijri = HijriCalendar.now();
    final now = DateTime.now();

    if (hijri.hMonth == 9) return IslamicSeason.ramadan;
    if ((hijri.hMonth == 10 && hijri.hDay <= 3) ||
        (hijri.hMonth == 12 && hijri.hDay >= 10 && hijri.hDay <= 13)) {
      return IslamicSeason.eid;
    }
    if (hijri.hMonth == 12 && hijri.hDay <= 9) return IslamicSeason.hajj;
    if (now.weekday == DateTime.friday) return IslamicSeason.friday;

    return IslamicSeason.regular;
  }

  static Color getAccentColor(IslamicSeason season, bool isDark) {
    switch (season) {
      case IslamicSeason.ramadan:
        return const Color(0xFFFFB703);
      case IslamicSeason.eid:
        return const Color(0xFF2EC4B6);
      case IslamicSeason.hajj:
        return const Color(0xFFD4AF37);
      case IslamicSeason.friday:
        return isDark ? const Color(0xFF52B788) : const Color(0xFF2E6F40);
      case IslamicSeason.regular:
        return isDark ? const Color(0xFFE5A93C) : const Color(0xFF1B4332);
    }
  }

  static String getSeasonMessage(IslamicSeason season) {
    switch (season) {
      case IslamicSeason.ramadan:
        return 'رمضان مبارك • نفحات الإيمان والقرآن';
      case IslamicSeason.eid:
        return 'عيدكم مبارك • فرحة الطاعة والقبول';
      case IslamicSeason.hajj:
        return 'لبّيك اللهم لبّيك • أيام ذي الحجة المباركة';
      case IslamicSeason.friday:
        return 'جمعة مباركة • سورة الكهف والصلاة على النبي ﷺ';
      case IslamicSeason.regular:
        return 'ساري • سكينة اليوم والليلة';
    }
  }

  static ThemeData buildTheme({required bool isDark, required IslamicSeason season}) {
    final accent = getAccentColor(season, isDark);
    final bg = isDark ? const Color(0xFF0B101B) : const Color(0xFFFBF9F4);
    final surface = isDark ? const Color(0xFF141D2E) : const Color(0xFFFFFFFF);
    final base = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      cardColor: surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: accent,
        surface: surface,
      ),
      textTheme: GoogleFonts.tajawalTextTheme(base),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.tajawal(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : const Color(0xFF1B4332),
        ),
      ),
    );
  }
}
