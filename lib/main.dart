import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'features/lock_clock_studio/lock_clock_studio.dart';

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
      _HomeScreen(
        isDark: widget.isDark,
        season: widget.season,
        onToggleTheme: widget.onToggleTheme,
        onOpenClock: () => setState(() => _index = 1),
      ),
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
            icon: const Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time_filled_rounded, color: accent),
            label: 'الساعة',
          ),
        ],
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  final bool isDark;
  final IslamicSeason season;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenClock;

  const _HomeScreen({
    required this.isDark,
    required this.season,
    required this.onToggleTheme,
    required this.onOpenClock,
  });

  @override
  Widget build(BuildContext context) {
    final accent = SariTheme.getAccentColor(season, isDark);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ساري', style: GoogleFonts.tajawal(fontSize: 28, fontWeight: FontWeight.w800)),
                      Text(
                        SariTheme.getSeasonMessage(season),
                        style: GoogleFonts.tajawal(fontSize: 13, color: accent, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: onToggleTheme,
                    icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: accent),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              InkWell(
                onTap: onOpenClock,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: accent.withOpacity(0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.watch_later_rounded, size: 34, color: accent),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('استوديو الساعة المتكيّفة', style: GoogleFonts.tajawal(fontSize: 16, fontWeight: FontWeight.bold)),
                            Text(
                              'تخصيص الحجم، الشفافية، وتأثير العمق بخط تجوال',
                              style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 16, color: accent),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
