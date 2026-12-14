import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SurahInfo {
  final int number;
  final String name;
  final String type;
  final int versesCount;

  const SurahInfo(this.number, this.name, this.type, this.versesCount);
}

class QuranScreen extends StatefulWidget {
  final Color accentColor;
  final bool isDark;

  const QuranScreen({
    super.key,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  SurahInfo _selectedSurah = const SurahInfo(1, 'الفاتحة', 'مكية', 7);
  double _fontSize = 22.0;

  final List<SurahInfo> _surahs = const [
    SurahInfo(1, 'الفاتحة', 'مكية', 7),
    SurahInfo(18, 'الكهف', 'مكية', 110),
    SurahInfo(36, 'يس', 'مكية', 83),
    SurahInfo(55, 'الرحمن', 'مدنية', 78),
    SurahInfo(56, 'الواقعة', 'مكية', 96),
    SurahInfo(67, 'الملك', 'مكية', 30),
    SurahInfo(112, 'الإخلاص', 'مكية', 4),
    SurahInfo(113, 'الفلق', 'مكية', 5),
    SurahInfo(114, 'الناس', 'مكية', 6),
  ];

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1B4332);

    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
        actions: [
          IconButton(
            icon: Icon(Icons.text_increase_rounded, color: widget.accentColor),
            onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(18.0, 32.0)),
          ),
          IconButton(
            icon: Icon(Icons.text_decrease_rounded, color: widget.accentColor),
            onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(18.0, 32.0)),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: widget.accentColor.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  'سورة ${_selectedSurah.name} • ${_selectedSurah.type} (${_selectedSurah.versesCount} آية)',
                  style: GoogleFonts.tajawal(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: widget.accentColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.tajawal(
                    fontSize: _fontSize,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _surahs.length,
              itemBuilder: (context, idx) {
                final s = _surahs[idx];
                final isCurrent = s.number == _selectedSurah.number;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  child: ListTile(
                    onTap: () => setState(() => _selectedSurah = s),
                    leading: CircleAvatar(
                      backgroundColor: widget.accentColor.withOpacity(0.18),
                      child: Text(
                        '${s.number}',
                        style: GoogleFonts.tajawal(
                          fontWeight: FontWeight.bold,
                          color: widget.accentColor,
                        ),
                      ),
                    ),
                    title: Text(
                      'سورة ${s.name}',
                      style: GoogleFonts.tajawal(
                        fontWeight: FontWeight.bold,
                        color: isCurrent ? widget.accentColor : textColor,
                      ),
                    ),
                    subtitle: Text(
                      '${s.type} • ${s.versesCount} آية',
                      style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
