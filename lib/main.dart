import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hijri/hijri_calendar.dart';
import 'core/services/prayer_service.dart';
import 'core/theme/app_theme.dart';
import 'features/azkar_tasbeeh/azkar_tasbeeh_screen.dart';
import 'features/lock_clock_studio/lock_clock_studio.dart';
import 'features/qibla_widgets/qibla_widgets_screen.dart';
import 'features/quran/quran_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SariApp());
}

class SariApp extends StatefulWidget {
  const SariApp({super.key});

  @override
  State<SariApp> createState() => _SariAppState();
}

class _SariAppState extends State<SariApp> {
  bool _isDark = true;
  late IslamicSeason _season;

  @override
  void initState() {
    super.initState();
    _season = SariTheme.detectCurrentSeason();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ساري',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: SariTheme.buildTheme(isDark: _isDark, season: _season),
      home: _MainHub(
        isDark: _isDark,
        season: _season,
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

class _MainHub extends StatefulWidget {
  final bool isDark;
  final IslamicSeason season;
  final VoidCallback onToggleTheme;

  const _MainHub({
    required this.isDark,
    required this.season,
    required this.onToggleTheme,
  });

  @override
  State<_MainHub> createState() => _MainHubState();
}

class _MainHubState extends State<_MainHub> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final accent = SariTheme.getAccentColor(widget.season, widget.isDark);

    final pages = [
      _HomeDashboard(
        isDark: widget.isDark,
        season: widget.season,
        accent: accent,
        onToggleTheme: widget.onToggleTheme,
        onNavigate: (i) => setState(() => _index = i),
      ),
      QuranScreen(accentColor: accent, isDark: widget.isDark),
      AzkarTasbeehScreen(accentColor: accent, isDark: widget.isDark),
      QiblaWidgetsScreen(accentColor: accent, isDark: widget.isDark),
      const LockClockStudioScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: accent.withOpacity(0.2),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: accent),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded, color: accent),
            label: 'القرآن',
          ),
          NavigationDestination(
            icon: const Icon(Icons.self_improvement_outlined),
            selectedIcon: Icon(Icons.self_improvement_rounded, color: accent),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: accent),
            label: 'القبلة',
          ),
          NavigationDestination(
            icon: const Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time_filled_rounded, color: accent),
            label: 'الساعة',
          ),
        ],
      ),
    );
  }
}

class _HomeDashboard extends StatefulWidget {
  final bool isDark;
  final IslamicSeason season;
  final Color accent;
  final VoidCallback onToggleTheme;
  final ValueChanged<int> onNavigate;

  const _HomeDashboard({
    required this.isDark,
    required this.season,
    required this.accent,
    required this.onToggleTheme,
    required this.onNavigate,
  });

  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard> {
  PrayerTimesResult? _prayerResult;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadPrayers();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_prayerResult != null && mounted) {
        final rem = _prayerResult!.nextPrayerTime.difference(DateTime.now());
        setState(() {
          _prayerResult = PrayerTimesResult(
            nextPrayerName: _prayerResult!.nextPrayerName,
            nextPrayerTime: _prayerResult!.nextPrayerTime,
            remaining: rem.isNegative ? Duration.zero : rem,
            allPrayersFormatted: _prayerResult!.allPrayersFormatted,
          );
        });
      }
    });
  }

  Future<void> _loadPrayers() async {
    final res = await PrayerService.getPrayerTimes();
    if (mounted) setState(() => _prayerResult = res);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hijri = HijriCalendar.now();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ساري', style: GoogleFonts.tajawal(fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(
                      '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ',
                      style: GoogleFonts.tajawal(fontSize: 13, color: widget.accent, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: widget.onToggleTheme,
                  icon: Icon(
                    widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: widget.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              SariTheme.getSeasonMessage(widget.season),
              style: GoogleFonts.tajawal(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: widget.accent.withOpacity(0.35)),
              ),
              child: _prayerResult == null
                  ? Center(child: CircularProgressIndicator(color: widget.accent))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الصلاة القادمة', style: GoogleFonts.tajawal(fontSize: 13, color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text(
                          _prayerResult!.nextPrayerName,
                          style: GoogleFonts.tajawal(fontSize: 24, fontWeight: FontWeight.w800, color: widget.accent),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'المتبقي: ${PrayerService.formatDuration(_prayerResult!.remaining)}',
                          style: GoogleFonts.tajawal(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 24),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: _prayerResult!.allPrayersFormatted.entries
                              .map((e) => Chip(
                                    label: Text(
                                      '${e.key}: ${e.value}',
                                      style: GoogleFonts.tajawal(fontSize: 12),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            _shortcutCard(
              title: 'القرآن الكريم — قراءة واستماع',
              subtitle: 'تلاوات مختارة مع تكرار السورة للحفظ وتكبير الخط',
              icon: Icons.menu_book_rounded,
              onTap: () => widget.onNavigate(1),
            ),
            const SizedBox(height: 10),
            _shortcutCard(
              title: 'الأذكار والمسبحة الإلكترونية',
              subtitle: 'أذكار الصباح وعداد تسبيح تفاعلي بالاهتزاز',
              icon: Icons.self_improvement_rounded,
              onTap: () => widget.onNavigate(2),
            ),
            const SizedBox(height: 10),
            _shortcutCard(
              title: 'بوصلة القبلة واستوديو الويدجت',
              subtitle: 'تحديد القبلة وتخصيص شفافية الويدجت الـ 10',
              icon: Icons.explore_rounded,
              onTap: () => widget.onNavigate(3),
            ),
            const SizedBox(height: 10),
            _shortcutCard(
              title: 'استوديو الساعة المتكيّفة',
              subtitle: 'تخصيص الساعة بتأثير العمق والحجم والشفافية',
              icon: Icons.watch_later_rounded,
              onTap: () => widget.onNavigate(4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: widget.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.tajawal(fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 15, color: widget.accent),
          ],
        ),
      ),
    );
  }
}
