import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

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
  final AudioPlayer _player = AudioPlayer();
  SurahInfo _selectedSurah = const SurahInfo(1, 'الفاتحة', 'مكية', 7);
  String _reciterServer = 'https://server8.mp3quran.net/afs';
  String _reciterName = 'مشاري راشد العفاسي';
  double _fontSize = 22.0;
  double _playbackSpeed = 1.0;
  bool _isRepeat = false;
  bool _isPlaying = false;
  bool _isLoadingAudio = false;

  final Map<String, String> _reciters = const {
    'مشاري راشد العفاسي': 'https://server8.mp3quran.net/afs',
    'ماهر المعيقلي': 'https://server12.mp3quran.net/maher',
    'ياسر الدوسري': 'https://server11.mp3quran.net/yasser',
    'عبدالرحمن السديس': 'https://server11.mp3quran.net/sds',
  };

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
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
        _isLoadingAudio = state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;
      });
    });
  }

  Future<void> _playSurah(SurahInfo surah) async {
    setState(() {
      _selectedSurah = surah;
      _isLoadingAudio = true;
    });
    final paddedNumber = surah.number.toString().padLeft(3, '0');
    final url = '$_reciterServer/$paddedNumber.mp3';
    try {
      await _player.setUrl(url);
      await _player.setSpeed(_playbackSpeed);
      await _player.setLoopMode(_isRepeat ? LoopMode.one : LoopMode.off);
      await _player.play();
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingAudio = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذّر تشغيل التلاوة حالياً، تأكد من الاتصال بالإنترنت',
              style: GoogleFonts.tajawal(),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1B4332);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('القرآن الكريم'),
          actions: [
            IconButton(
              icon: Icon(Icons.text_increase_rounded, color: widget.accentColor),
              onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(18.0, 32.0)),
              tooltip: 'تكبير الخط',
            ),
            IconButton(
              icon: Icon(Icons.text_decrease_rounded, color: widget.accentColor),
              onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(18.0, 32.0)),
              tooltip: 'تصغير الخط',
            ),
          ],
        ),
        body: Column(
          children: [
            // اختيار القارئ
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<String>(
                value: _reciterName,
                dropdownColor: Theme.of(context).cardColor,
                decoration: InputDecoration(
                  labelText: 'القارئ',
                  labelStyle: GoogleFonts.tajawal(color: widget.accentColor),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _reciters.keys
                    .map((name) => DropdownMenuItem(
                          value: name,
                          child: Text(name, style: GoogleFonts.tajawal(color: textColor)),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _reciterName = val;
                      _reciterServer = _reciters[val]!;
                    });
                    if (_isPlaying) _playSurah(_selectedSurah);
                  }
                },
              ),
            ),

            // بطاقة القراءة والتدبر
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                    style: GoogleFonts.amiri(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),

            // قائمة السور
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: _surahs.length,
                itemBuilder: (context, idx) {
                  final s = _surahs[idx];
                  final isCurrent = s.number == _selectedSurah.number;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: ListTile(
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
                      trailing: IconButton(
                        icon: Icon(
                          isCurrent && _isPlaying
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_fill_rounded,
                          size: 32,
                          color: widget.accentColor,
                        ),
                        onPressed: () {
                          if (isCurrent && _isPlaying) {
                            _player.pause();
                          } else {
                            _playSurah(s);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            // شريط التحكم الصوتي (تكرار الحفظ + السرعة)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.repeat_one_rounded,
                      color: _isRepeat ? widget.accentColor : Colors.grey,
                    ),
                    onPressed: () {
                      setState(() => _isRepeat = !_isRepeat);
                      _player.setLoopMode(_isRepeat ? LoopMode.one : LoopMode.off);
                    },
                    tooltip: 'تكرار السورة للحفظ',
                  ),
                  _isLoadingAudio
                      ? SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: widget.accentColor),
                        )
                      : IconButton(
                          icon: Icon(
                            _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                            size: 42,
                            color: widget.accentColor,
                          ),
                          onPressed: () {
                            if (_isPlaying) {
                              _player.pause();
                            } else {
                              _playSurah(_selectedSurah);
                            }
                          },
                        ),
                  TextButton(
                    onPressed: () {
                      final nextSpeed = _playbackSpeed == 1.0
                          ? 1.25
                          : (_playbackSpeed == 1.25 ? 0.75 : 1.0);
                      setState(() => _playbackSpeed = nextSpeed);
                      _player.setSpeed(_playbackSpeed);
                    },
                    child: Text(
                      '${_playbackSpeed}x',
                      style: GoogleFonts.tajawal(
                        fontWeight: FontWeight.bold,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
