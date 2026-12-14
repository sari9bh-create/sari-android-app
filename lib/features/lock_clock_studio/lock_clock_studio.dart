import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ClockStyleOption {
  tallAdaptive,
  slimMinimal,
  ringCountdown,
  splitEditorial,
  glassDepth,
}

class LockClockStudioScreen extends StatefulWidget {
  const LockClockStudioScreen({super.key});

  @override
  State<LockClockStudioScreen> createState() => _LockClockStudioScreenState();
}

class _LockClockStudioScreenState extends State<LockClockStudioScreen> {
  ClockStyleOption _style = ClockStyleOption.tallAdaptive;
  double _scale = 1.0;
  double _topRatio = 0.14;
  double _opacity = 0.95;
  FontWeight _weight = FontWeight.w800;
  bool _depthEnabled = true;
  bool _darkPreview = true;
  Color _color = const Color(0xFFE5A93C);

  final List<Color> _colors = const [
    Color(0xFFE5A93C),
    Color(0xFF2EC4B6),
    Color(0xFFFFFFFF),
    Color(0xFFFFB703),
    Color(0xFFE07A5F),
  ];

  @override
  Widget build(BuildContext context) {
    final textColor = _darkPreview ? Colors.white : const Color(0xFF1B4332);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('استوديو الساعة المتكيّفة'),
          actions: [
            IconButton(
              icon: Icon(
                _darkPreview ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: _color,
              ),
              onPressed: () => setState(() => _darkPreview = !_darkPreview),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: _buildPreview(),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('شكل الساعة', style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, color: textColor)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _chip('طولية متكيّفة', ClockStyleOption.tallAdaptive, textColor),
                            _chip('رفيعة هادئة', ClockStyleOption.slimMinimal, textColor),
                            _chip('دائرية', ClockStyleOption.ringCountdown, textColor),
                            _chip('مقسّمة', ClockStyleOption.splitEditorial, textColor),
                            _chip('زجاجية', ClockStyleOption.glassDepth, textColor),
                          ],
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: _color,
                        title: Text(
                          'تأثير العمق (مرور الساعة خلف العنصر الأمامي)',
                          style: GoogleFonts.tajawal(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
                        ),
                        value: _depthEnabled,
                        onChanged: (v) => setState(() => _depthEnabled = v),
                      ),
                      _slider('حجم الساعة', _scale, 0.75, 1.35, (v) => setState(() => _scale = v), textColor),
                      _slider('الموضع العمودي', _topRatio, 0.04, 0.32, (v) => setState(() => _topRatio = v), textColor),
                      _slider('الشفافية', _opacity, 0.35, 1.0, (v) => setState(() => _opacity = v), textColor),
                      const SizedBox(height: 6),
                      Row(
                        children: _colors.map((c) {
                          final selected = _color == c;
                          return GestureDetector(
                            onTap: () => setState(() => _color = c),
                            child: Container(
                              margin: const EdgeInsets.only(left: 10),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected ? textColor : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final boxHeight = MediaQuery.of(context).size.height * 0.45;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white24, width: 2.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _darkPreview
                      ? const [Color(0xFF0E1B33), Color(0xFF192B47), Color(0xFF080C14)]
                      : const [Color(0xFFE7EFEA), Color(0xFFF6F2E6), Color(0xFFDAD1BC)],
                ),
              ),
            ),
            Positioned(
              top: boxHeight * _topRatio,
              left: 0,
              right: 0,
              child: Transform.scale(
                scale: _scale,
                child: Opacity(
                  opacity: _opacity,
                  child: _buildClockWidget(),
                ),
              ),
            ),
            if (_depthEnabled)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: CustomPaint(
                    size: const Size(double.infinity, 165),
                    painter: _ForegroundDomePainter(
                      color: _darkPreview ? const Color(0xFF070B12) : const Color(0xFF28372F),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildClockWidget() {
    switch (_style) {
      case ClockStyleOption.tallAdaptive:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ساري • شاشة القفل',
              style: GoogleFonts.tajawal(fontSize: 13, fontWeight: FontWeight.w600, color: _color),
            ),
            Transform.scale(
              scaleY: 1.25,
              child: Text(
                '05:27',
                style: GoogleFonts.tajawal(fontSize: 72, height: 0.95, fontWeight: _weight, color: _color),
              ),
            ),
          ],
        );
      case ClockStyleOption.slimMinimal:
        return Text(
          '05:27',
          textAlign: TextAlign.center,
          style: GoogleFonts.tajawal(fontSize: 66, fontWeight: FontWeight.w300, color: _color, letterSpacing: 3),
        );
      case ClockStyleOption.ringCountdown:
        return Center(
          child: Container(
            width: 142,
            height: 142,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _color, width: 4),
              color: Colors.black.withOpacity(0.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('05:27', style: GoogleFonts.tajawal(fontSize: 32, fontWeight: _weight, color: _color)),
                Text('متكيّفة', style: GoogleFonts.tajawal(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
        );
      case ClockStyleOption.splitEditorial:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('05', style: GoogleFonts.tajawal(fontSize: 56, fontWeight: _weight, color: _color)),
              Text('27', style: GoogleFonts.tajawal(fontSize: 56, fontWeight: FontWeight.w400, color: _color.withOpacity(0.85))),
            ],
          ),
        );
      case ClockStyleOption.glassDepth:
        return Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withOpacity(0.25)),
                ),
                child: Text('05:27', style: GoogleFonts.tajawal(fontSize: 58, fontWeight: _weight, color: _color)),
              ),
            ),
          ),
        );
    }
  }

  Widget _chip(String label, ClockStyleOption value, Color textColor) {
    final active = _style == value;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: GoogleFonts.tajawal(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: active ? Colors.black : textColor,
          ),
        ),
        selected: active,
        selectedColor: _color,
        onSelected: (_) => setState(() => _style = value),
      ),
    );
  }

  Widget _slider(String label, double val, double min, double max, ValueChanged<double> onChanged, Color textColor) {
    return Row(
      children: [
        SizedBox(
          width: 105,
          child: Text(label, style: GoogleFonts.tajawal(fontSize: 12, color: textColor)),
        ),
        Expanded(
          child: Slider(
            value: val,
            min: min,
            max: max,
            activeColor: _color,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _ForegroundDomePainter extends CustomPainter {
  final Color color;
  _ForegroundDomePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.5, -size.height * 0.15, size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ForegroundDomePainter oldDelegate) => oldDelegate.color != color;
}
