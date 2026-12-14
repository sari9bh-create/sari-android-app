import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QiblaWidgetsScreen extends StatefulWidget {
  final Color accentColor;
  final bool isDark;

  const QiblaWidgetsScreen({
    super.key,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<QiblaWidgetsScreen> createState() => _QiblaWidgetsScreenState();
}

class _QiblaWidgetsScreenState extends State<QiblaWidgetsScreen> {
  double _widgetOpacity = 0.85;
  final double _qiblaAngle = Qibla(Coordinates(26.2572, 50.6119)).direction;

  final List> _widgetsCatalog = const [
    {'size': '2×2', 'name': 'ساعة الأذان التنازلية', 'desc': 'ساعة متكيّفة مع قوس العد التنازلي للصلاة'},
    {'size': '2×2', 'name': 'الورد السريع', 'desc': 'حلقة إنجاز أذكار الصباح والمساء بلمسة واحدة'},
    {'size': '2×2', 'name': 'المسبحة الذكية', 'desc': 'تسبيح مباشر على الشاشة الرئيسية مع التصفير'},
    {'size': '4×2', 'name': 'شريط الصلوات المتكيّف', 'desc': 'مواقيت الصلوات الست مع تمييز الصلاة القادمة'},
    {'size': '4×2', 'name': 'آية اليوم والتدبر', 'desc': 'آية مختارة يومياً مع شريط متابعة الورد'},
    {'size': '4×2', 'name': 'تذكير السنن والنوافل', 'desc': 'الضحى، قيام الليل، الوتر، وصيام الإثنين والخميس'},
    {'size': '4×2', 'name': 'بوصلة القبلة السريعة', 'desc': 'اتجاه الكعبة المشرفة والمسافة من موقعك'},
    {'size': '4×2', 'name': 'التقويم والمناسبات الهجرية', 'desc': 'التاريخ الهجري والعد التنازلي لأقرب مناسبة'},
    {'size': '4×4', 'name': 'لوحة ساري الشاملة', 'desc': 'ساعة متكيّفة + المواقيت + اختصارات سريعة'},
    {'size': '4×4', 'name': 'منارة العبادة اليومية', 'desc': 'ملخص الصلوات والقرآن والأذكار والسنن'},
  ];

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1B4332);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('القبلة والويدجت'),
          bottom: TabBar(
            labelColor: widget.accentColor,
            unselectedLabelColor: Colors.grey,
            indicatorColor: widget.accentColor,
            labelStyle: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'اتجاه القبلة'),
              Tab(text: 'استوديو الويدجت (10)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildQiblaTab(textColor),
            _buildWidgetsStudioTab(textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildQiblaTab(Color textColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_rounded, size: 78, color: widget.accentColor),
            const SizedBox(height: 16),
            Text(
              'اتجاه القبلة الفلكي',
              style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            Text(
              'الزاوية من الشمال: ${_qiblaAngle.toStringAsFixed(1)}°',
              style: GoogleFonts.tajawal(fontSize: 16, fontWeight: FontWeight.w700, color: widget.accentColor),
            ),
            const SizedBox(height: 8),
            Text(
              'سيتم ربط الدوران المباشر بحساس البوصلة بعد اكتمال البناء بنجاح.',
              textAlign: TextAlign.center,
              style: GoogleFonts.tajawal(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWidgetsStudioTab(Color textColor) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'معاينة شفافية الويدجت: ${(_widgetOpacity * 100).round()}%',
                style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, color: textColor),
              ),
              Slider(
                value: _widgetOpacity,
                min: 0.0,
                max: 1.0,
                activeColor: widget.accentColor,
                onChanged: (v) => setState(() => _widgetOpacity = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._widgetsCatalog.map((w) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: _widgetOpacity.clamp(0.15, 1.0)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: widget.accentColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      w['size']!,
                      style: GoogleFonts.tajawal(
                        fontWeight: FontWeight.bold,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w['name']!,
                          style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, color: textColor),
                        ),
                        Text(
                          w['desc']!,
                          style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}