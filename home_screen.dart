import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/server_account.dart';
import '../services/device_helper.dart';
import '../services/iptv_service.dart';
import '../widgets/tv_focusable_card.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  final ServerAccount account;
  final bool isTv;

  const HomeScreen({super.key, required this.account, required this.isTv});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SpeechToText _speech = SpeechToText();
  String _searchQuery = '';
  bool _isListening = false;
  int _selectedSection = 0; // 0: البث المباشر, 1: الأفلام, 2: المسلسلات

  final List<MediaItem> _sampleItems = [
    MediaItem(
      id: '1',
      title: 'بث مباشر تجريبي HD',
      category: 'قنوات عامة',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      posterUrl: '',
      type: 'live',
    ),
    MediaItem(
      id: '2',
      title: 'الهيبة - الموسم الكامل',
      category: 'مسلسلات عربية',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      posterUrl: '',
      type: 'series',
    ),
    MediaItem(
      id: '3',
      title: 'بقعة ضوء',
      category: 'كوميديا ودراما',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      posterUrl: '',
      type: 'series',
    ),
    MediaItem(
      id: '4',
      title: 'فيلم الأكشن والمغامرة 4K',
      category: 'أفلام أجنبية',
      streamUrl: 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
      posterUrl: '',
      type: 'movie',
    ),
  ];

  Future<void> _toggleVoiceSearch() async {
    if (!_isListening) {
      final available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: 'ar_SA',
          onResult: (result) {
            setState(() {
              _searchQuery = result.recognizedWords;
            });
          },
        );
      }
    } else {
      await _speech.stop();
      setState(() => _isListening = false);
    }
  }

  Future<void> _runSpeedTestDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => FutureBuilder<double>(
        future: IptvService.measureSpeedMbps(),
        builder: (context, snapshot) {
          return AlertDialog(
            backgroundColor: const Color(0xFF171424),
            title: const Text('فحص سرعة الإنترنت'),
            content: snapshot.connectionState == ConnectionState.waiting
                ? const Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('جاري قياس السرعة...'),
                    ],
                  )
                : Text(
                    'السرعة الحالية: ${snapshot.data?.toStringAsFixed(1) ?? "0.0"} Mbps
'
                    '${(snapshot.data ?? 0) >= 15 ? "ممتازة لتشغيل 4K بدون تقطيع" : "مناسبة لجودة HD"}',
                  ),
            actions: [
              if (snapshot.connectionState != ConnectionState.waiting)
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إغلاق'),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openWhatsAppSupport() async {
    final uri = Uri.parse('https://wa.me/?text=مرحباً%20دعم%20Bayram33Tv%20AI');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final useTvLayout = widget.isTv || DeviceHelper.isLargeScreen(context);
    final types = ['live', 'movie', 'series'];
    final filtered = _sampleItems.where((item) {
      final matchesType = item.type == types[_selectedSection];
      final matchesQuery =
          _searchQuery.isEmpty || item.title.contains(_searchQuery);
      return matchesType && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF171424),
        title: Text('Bayram33Tv AI — ${widget.account.serverName}'),
        actions: [
          IconButton(
            tooltip: 'بحث صوتي',
            icon: Icon(_isListening ? Icons.mic : Icons.mic_none,
                color: _isListening ? Colors.redAccent : Colors.white),
            onPressed: _toggleVoiceSearch,
          ),
          IconButton(
            tooltip: 'فحص سرعة الإنترنت',
            icon: const Icon(Icons.speed),
            onPressed: _runSpeedTestDialog,
          ),
          IconButton(
            tooltip: 'الدعم الفني عبر واتساب',
            icon: const Icon(Icons.support_agent, color: Color(0xFF25D366)),
            onPressed: _openWhatsAppSupport,
          ),
        ],
      ),
      body: Row(
        children: [
          if (useTvLayout)
            NavigationRail(
              backgroundColor: const Color(0xFF13101E),
              selectedIndex: _selectedSection,
              onDestinationSelected: (idx) =>
                  setState(() => _selectedSection = idx),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.live_tv),
                  label: Text('مباشر'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.movie),
                  label: Text('أفلام'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.tv),
                  label: Text('مسلسلات'),
                ),
              ],
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن قناة، فيلم، مسلسل أو ممثل...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFF171424),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: useTvLayout ? 4 : 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.35,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return TvFocusableCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PlayerScreen(item: item),
                              ),
                            );
                          },
                          child: Container(
                            color: const Color(0xFF1E1A2E),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_circle_fill,
                                    size: 42, color: Color(0xFF00E5FF)),
                                const SizedBox(height: 10),
                                Text(
                                  item.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.category,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: useTvLayout
          ? null
          : NavigationBar(
              backgroundColor: const Color(0xFF171424),
              selectedIndex: _selectedSection,
              onDestinationSelected: (idx) =>
                  setState(() => _selectedSection = idx),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.live_tv), label: 'مباشر'),
                NavigationDestination(icon: Icon(Icons.movie), label: 'أفلام'),
                NavigationDestination(icon: Icon(Icons.tv), label: 'مسلسلات'),
              ],
            ),
    );
  }
}
