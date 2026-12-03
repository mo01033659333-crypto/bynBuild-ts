import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TasbeehApp());
}

class TasbeehApp extends StatelessWidget {
  const TasbeehApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF176B55);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سَبِّح',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF5F7F3),
        fontFamily: 'Roboto',
      ),
      home: const TasbeehHome(),
    );
  }
}

class TasbeehHome extends StatefulWidget {
  const TasbeehHome({super.key});

  @override
  State<TasbeehHome> createState() => _TasbeehHomeState();
}

class _TasbeehHomeState extends State<TasbeehHome> {
  static const phrases = <String>[
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَٰهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    'سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
    'رَبِّ اغْفِرْ لِي وَارْحَمْنِي',
  ];

  int count = 0;
  String selectedPhrase = phrases.first;
  bool loading = true;
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      prefs = await SharedPreferences.getInstance();
      final savedCount = prefs!.getInt('count') ?? 0;
      final savedPhrase = prefs!.getString('phrase') ?? phrases.first;
      if (!mounted) return;
      setState(() {
        count = savedCount < 0 ? 0 : savedCount;
        selectedPhrase = phrases.contains(savedPhrase) ? savedPhrase : phrases.first;
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _save() async {
    try {
      await prefs?.setInt('count', count);
      await prefs?.setString('phrase', selectedPhrase);
    } catch (_) {
      // يظل العداد يعمل حتى لو تعذر حفظ التفضيلات.
    }
  }

  void _increment() {
    setState(() => count++);
    _save();
  }

  void _reset() {
    setState(() => count = 0);
    _save();
  }

  void _decrement() {
    if (count == 0) return;
    setState(() => count--);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('سَبِّح', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                  child: Column(
                    children: [
                      const Text(
                        'اذكر الله واطمئن قلبك',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF24483D)),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2EAE4)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: selectedPhrase,
                            borderRadius: BorderRadius.circular(16),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded),
                            items: phrases.map((phrase) => DropdownMenuItem(
                              value: phrase,
                              child: Text(phrase, textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                            )).toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                selectedPhrase = value;
                                count = 0;
                              });
                              _save();
                            },
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Text('عدد التسبيحات', style: TextStyle(color: Color(0xFF718078), fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        '$count',
                        style: const TextStyle(fontSize: 58, fontWeight: FontWeight.bold, color: Color(0xFF176B55)),
                      ),
                      const SizedBox(height: 24),
                      Semantics(
                        button: true,
                        label: 'إضافة تسبيحة',
                        child: GestureDetector(
                          onTap: _increment,
                          child: Container(
                            width: 218,
                            height: 218,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF23866B), Color(0xFF10523F)],
                              ),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF176B55).withOpacity(.24),
                                  blurRadius: 24, offset: const Offset(0, 12)),
                              ],
                              border: Border.all(color: Colors.white.withOpacity(.8), width: 7),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.touch_app_rounded, color: Colors.white, size: 43),
                                SizedBox(height: 10),
                                Text('اضغط للتسبيح',
                                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(selectedPhrase, textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 21, height: 1.8, color: Color(0xFF24483D),
                          fontWeight: FontWeight.w700)),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _decrement,
                              icon: const Icon(Icons.remove_rounded),
                              label: const Text('تراجع'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF176B55),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: const BorderSide(color: Color(0xFFB8CEC4)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: count == 0 ? null : _reset,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('تصفير'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF176B55),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('يتم حفظ العدد والذكر تلقائيًا على جهازك',
                        style: TextStyle(color: Color(0xFF89968F), fontSize: 12)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
