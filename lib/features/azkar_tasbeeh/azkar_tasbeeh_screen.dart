import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AzkarTasbeehScreen extends StatefulWidget {
  final Color accentColor;
  final bool isDark;

  const AzkarTasbeehScreen({
    super.key,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<AzkarTasbeehScreen> createState() => _AzkarTasbeehScreenState();
}

class _AzkarTasbeehScreenState extends State<AzkarTasbeehScreen> {
  int _tasbeehCount = 0;
  int _targetCount = 33;
  String _selectedDhikr = 'سبحان الله وبحمده';

  final List<String> _dhikrList = const [
    'سبحان الله وبحمده',
    'سبحان الله العظيم',
    'أستغفر الله وأتوب إليه',
    'لا إله إلا الله وحده لا شريك له',
    'اللهم صلِّ وسلم على نبينا محمد',
  ];

  final List> _morningAzkar = [
    {
      'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      'count': 1,
      'done': 0,
    },
    {
      'text': 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
      'count': 1,
      'done': 0,
    },
    {
      'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      'count': 100,
      'done': 0,
    },
  ];

  void _incrementTasbeeh() {
    HapticFeedback.lightImpact();
    setState(() {
      _tasbeehCount++;
      if (_tasbeehCount == 33 || _tasbeehCount == 100) {
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1B4332);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('الأذكار والمسبحة'),
            bottom: TabBar(
              labelColor: widget.accentColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: widget.accentColor,
              labelStyle: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'المسبحة'),
                Tab(text: 'أذكار الصباح'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildTasbeehTab(textColor),
              _buildAzkarTab(textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasbeehTab(Color textColor) {
    final progress = (_tasbeehCount % _targetCount) / _targetCount;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: _selectedDhikr,
            dropdownColor: Theme.of(context).cardColor,
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: _dhikrList
                .map((d) => DropdownMenuItem(
                      value: d,
                      child: Text(d, style: GoogleFonts.tajawal(fontSize: 14, color: textColor)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedDhikr = v);
            },
          ),
          const Spacer(),
          GestureDetector(
            onTap: _incrementTasbeeh,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).cardColor,
                border: Border.all(color: widget.accentColor, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withValues(alpha: 0.22),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_tasbeehCount',
                    style: GoogleFonts.tajawal(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: widget.accentColor,
                    ),
                  ),
                  Text(
                    'الهدف: $_targetCount',
                    style: GoogleFonts.tajawal(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 110,
                    child: LinearProgressIndicator(
                      value: progress,
                      color: widget.accentColor,
                      backgroundColor: widget.accentColor.withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _targetButton(33),
              const SizedBox(width: 10),
              _targetButton(100),
              const SizedBox(width: 14),
              OutlinedButton.icon(
                onPressed: () => setState(() => _tasbeehCount = 0),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text('تصفير', style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _targetButton(int target) {
    final active = _targetCount == target;
    return ChoiceChip(
      label: Text('$target', style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
      selected: active,
      selectedColor: widget.accentColor,
      onSelected: (_) => setState(() => _targetCount = target),
    );
  }

  Widget _buildAzkarTab(Color textColor) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _morningAzkar.length,
      itemBuilder: (context, index) {
        final item = _morningAzkar[index];
        final int target = item['count'] as int;
        final int done = item['done'] as int;
        final bool completed = done >= target;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: completed
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    setState(() => item['done'] = done + 1);
                  },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['text'] as String,
                    style: GoogleFonts.tajawal(
                      fontSize: 16,
                      height: 1.7,
                      fontWeight: FontWeight.w600,
                      color: completed ? Colors.grey : textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        completed ? 'مكتمل ✓' : 'التكرار: $done / $target',
                        style: GoogleFonts.tajawal(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: completed ? Colors.green : widget.accentColor,
                        ),
                      ),
                      if (!completed)
                        Icon(Icons.touch_app_rounded, color: widget.accentColor),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
