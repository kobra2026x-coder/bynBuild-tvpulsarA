import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const PulsarRebuildApp());

class PulsarRebuildApp extends StatelessWidget {
  const PulsarRebuildApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TVPulsar',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF080B13),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B5CF6), brightness: Brightness.dark),
      useMaterial3: true,
      fontFamily: 'Inter',
    ),
    home: const BrowseScreen(),
  );
}

class Channel {
  final String name, category, country, program, logoAsset;
  final bool featured;
  Channel.fromJson(Map<String, dynamic> j)
    : name = (j['name'] ?? 'Channel').toString(),
      category = (j['category'] ?? 'Other').toString(),
      country = (j['country'] ?? '').toString(),
      program = (j['program'] ?? '').toString(),
      logoAsset = (j['logoAsset'] ?? '').toString(),
      featured = j['isFeatured'] == true;
}

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  List<Channel> channels = [];
  String selected = 'All';
  String query = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/data/channels.json').then((s) {
      final data = (jsonDecode(s) as List).cast<Map<String, dynamic>>();
      if (mounted) setState(() { channels = data.map(Channel.fromJson).toList(); loading = false; });
    }).catchError((_) { if (mounted) setState(() => loading = false); });
  }

  List<String> get categories => ['All', ...channels.map((c) => c.category).toSet().toList()..sort()];
  List<Channel> get filtered => channels.where((c) =>
    (selected == 'All' || c.category == selected) &&
    c.name.toLowerCase().contains(query.toLowerCase())).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: loading ? const Center(child: CircularProgressIndicator()) :
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _topBar()),
            SliverToBoxAdapter(child: _hero()),
            SliverToBoxAdapter(child: _sectionTitle('Live Channels', '${filtered.length} channels')),
            SliverToBoxAdapter(child: _categoryRail()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, i) => ChannelCard(
                  channel: filtered[i],
                  onTap: () => _showInfo(filtered[i]),
                ), childCount: filtered.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.sizeOf(context).width > 1050 ? 6 :
                    MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
                  childAspectRatio: 1.18, crossAxisSpacing: 12, mainAxisSpacing: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
    child: Row(children: [
      const Icon(Icons.bolt_rounded, color: Color(0xFFA78BFA), size: 30),
      const SizedBox(width: 8),
      const Text('TVPULSAR', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      const Spacer(),
      SizedBox(width: MediaQuery.sizeOf(context).width > 600 ? 280 : 145,
        child: TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(
            hintText: 'Search channels',
            prefixIcon: const Icon(Icons.search),
            filled: true, fillColor: const Color(0xFF141A27),
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
          ),
        ),
      ),
    ]),
  );

  Widget _hero() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(height: MediaQuery.sizeOf(context).width > 700 ? 235 : 170,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/art/matches-hero.jpg', fit: BoxFit.cover,
            errorBuilder: (_,__,___) => Container(color: const Color(0xFF20243A))),
          Container(decoration: const BoxDecoration(gradient: LinearGradient(
            colors: [Color(0xEE080B13), Color(0x11080B13)], begin: Alignment.centerLeft, end: Alignment.centerRight))),
          Padding(padding: const EdgeInsets.all(22), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('LIVE SPORTS & TV', style: TextStyle(color: Color(0xFFC4B5FD), fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 8),
              const Text('Your screen.\\nYour lineup.', style: TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Browse channels by category', style: TextStyle(color: Colors.white70)),
            ],
          )),
        ]),
      ),
    ),
  );

  Widget _sectionTitle(String title, String trailing) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
    child: Row(children: [
      Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const Spacer(), Text(trailing, style: const TextStyle(color: Colors.white54)),
    ]),
  );

  Widget _categoryRail() => SizedBox(height: 48, child: ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    scrollDirection: Axis.horizontal,
    itemCount: categories.length,
    separatorBuilder: (_,__) => const SizedBox(width: 8),
    itemBuilder: (_,i) {
      final cat = categories[i]; final active = selected == cat;
      return ChoiceChip(label: Text(cat), selected: active,
        onSelected: (_) => setState(() => selected = cat),
        selectedColor: const Color(0xFF7C3AED),
        backgroundColor: const Color(0xFF141A27),
        labelStyle: TextStyle(color: active ? Colors.white : Colors.white70));
    },
  ));

  void _showInfo(Channel c) => showDialog<void>(context: context, builder: (_) => AlertDialog(
    title: Text(c.name),
    content: Text('${c.category}${c.program.isNotEmpty ? '\\n${c.program}' : ''}\\n\\nThis reconstructed project includes channel metadata only. Add a stream URL that you own or are authorized to use to enable playback.'),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
  ));
}

class ChannelCard extends StatelessWidget {
  final Channel channel;
  final VoidCallback onTap;
  const ChannelCard({super.key, required this.channel, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF141A27),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16), onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(12), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Center(child: channel.logoAsset.isEmpty
            ? const Icon(Icons.live_tv_rounded, size: 44, color: Color(0xFFA78BFA))
            : Image.asset('assets/${channel.logoAsset}', fit: BoxFit.contain,
                errorBuilder: (_,__,___) => const Icon(Icons.live_tv_rounded, size: 44, color: Color(0xFFA78BFA))))),
          const SizedBox(height: 8),
          Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text(channel.category, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      )),
    ),
  );
}
