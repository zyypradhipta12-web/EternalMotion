import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

const bg = Color(0xFF090811);
const panel = Color(0xFF171426);
const violet = Color(0xFF9B6BFF);
const cyan = Color(0xFF48D9E8);

void main() => runApp(const EternalMotionApp());

class EternalMotionApp extends StatelessWidget {
  const EternalMotionApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'EternalMotion',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: Brightness.dark),
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    home: const MainShell(),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  final pages = const [HomePage(), EditorPage(), MusicPage(), DesignPage(), WalletPage()];
  final labels = ['Home', 'Editor', 'Music', 'AI Studio', 'Celenganku'];
  final icons = [Icons.grid_view_rounded, Icons.movie_creation_outlined, Icons.graphic_eq, Icons.auto_awesome, Icons.savings_outlined];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: tab, children: pages)),
    bottomNavigationBar: NavigationBar(
      backgroundColor: const Color(0xFF11101B),
      indicatorColor: violet.withOpacity(.22),
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: List.generate(5, (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
    children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(gradient: const LinearGradient(colors: [violet, cyan]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.all_inclusive, color: Colors.white)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ETERNALMOTION', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 16)),
          Text('Create beyond limits', style: TextStyle(color: Colors.white54, fontSize: 12)),
        ])),
        const Icon(Icons.notifications_none_rounded, color: Colors.white70),
      ]),
      const SizedBox(height: 26),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF39206C), Color(0xFF17162B), Color(0xFF102D3A)])),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('YOUR CREATIVE UNIVERSE', style: TextStyle(color: cyan, letterSpacing: 1.4, fontSize: 10, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text('One studio.\\nEndless creations.', style: TextStyle(fontSize: 29, height: 1.1, fontWeight: FontWeight.w800)),
          SizedBox(height: 12),
          Text('Edit, listen, design, and save — all in one place.', style: TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 24),
      const Text('CREATIVE TOOLS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white60, fontSize: 11)),
      const SizedBox(height: 12),
      _HomeTile(icon: Icons.movie_filter_outlined, title: 'Motion Editor', sub: 'Import photo or video and preview your project', color: violet, onTap: () => _go(context, 1)),
      _HomeTile(icon: Icons.library_music_outlined, title: 'EternalMusic', sub: 'Your own audio library, playlists, and player', color: cyan, onTap: () => _go(context, 2)),
      _HomeTile(icon: Icons.auto_awesome, title: 'EternalDesign AI', sub: 'Create poster layouts from a text prompt', color: const Color(0xFFFFB86B), onTap: () => _go(context, 3)),
      _HomeTile(icon: Icons.savings_outlined, title: 'Celenganku', sub: 'Track savings goals and deposits', color: const Color(0xFF71D6A4), onTap: () => _go(context, 4)),
      const SizedBox(height: 14),
      const Text('Everything you create belongs in your own workspace.', style: TextStyle(color: Colors.white38, fontSize: 12)),
    ],
  );
  static void _go(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainShellState>();
    state?.setState(() => state.tab = index);
  }
}
class _HomeTile extends StatelessWidget {
  final IconData icon; final String title, sub; final Color color; final VoidCallback onTap;
  const _HomeTile({required this.icon, required this.title, required this.sub, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(color: panel, borderRadius: BorderRadius.circular(18), child: InkWell(
      borderRadius: BorderRadius.circular(18), onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 3), Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ])),
        const Icon(Icons.chevron_right, color: Colors.white38),
      ])),
    )),
  );
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});
  @override
  State<EditorPage> createState() => _EditorPageState();
}
class _EditorPageState extends State<EditorPage> {
  File? imageFile, videoFile;
  VideoPlayerController? video;
  bool busy = false;
  String status = 'Import media to start a project.';
  Future<void> pickImage() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (x == null) return;
    await video?.dispose(); video = null;
    setState(() { imageFile = File(x.path); videoFile = null; status = 'Photo imported'; });
  }
  Future<void> pickVideo() async {
    final x = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (x == null) return;
    await video?.dispose();
    final c = VideoPlayerController.file(File(x.path));
    try { await c.initialize(); } catch (e) { if (mounted) setState(() => status = 'Video preview error: $e'); return; }
    if (!mounted) { await c.dispose(); return; }
    setState(() { video = c; videoFile = File(x.path); imageFile = null; status = 'Video imported'; });
  }
  Future<void> applyFilter(bool mono) async {
    if (imageFile == null || busy) return;
    setState(() { busy = true; status = 'Processing image…'; });
    try {
      final bytes = await imageFile!.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw Exception('Unsupported image format');
      final processed = mono ? img.grayscale(decoded) : img.adjustColor(decoded, contrast: 1.18, saturation: 1.2);
      final dir = await getApplicationDocumentsDirectory();
      final out = File('${dir.path}/eternal_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await out.writeAsBytes(img.encodeJpg(processed, quality: 94), flush: true);
      if (!mounted) return;
      setState(() { imageFile = out; status = mono ? 'Monochrome filter applied' : 'Vivid filter applied'; });
    } catch (e) { if (mounted) setState(() => status = 'Edit failed: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  void dispose() { video?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const _PageHeading(kicker: 'ETERNALMOTION', title: 'Motion Editor', detail: 'Your creative timeline starts here.'),
    const SizedBox(height: 18),
    Container(height: 330, decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white10)), clipBehavior: Clip.antiAlias, child: Center(
      child: imageFile != null ? Image.file(imageFile!, fit: BoxFit.contain, width: double.infinity, height: double.infinity)
        : video != null ? GestureDetector(onTap: () => setState(() => video!.value.isPlaying ? video!.pause() : video!.play()), child: Stack(alignment: Alignment.center, children: [AspectRatio(aspectRatio: video!.value.aspectRatio, child: VideoPlayer(video!)), Icon(video!.value.isPlaying ? Icons.pause_circle : Icons.play_circle, size: 58, color: Colors.white)]))
        : const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_photo_alternate_outlined, size: 54, color: violet), SizedBox(height: 12), Text('Your preview appears here', style: TextStyle(color: Colors.white54))]),
    )),
    const SizedBox(height: 12),
    Text(status, style: const TextStyle(color: Colors.white54, fontSize: 12)),
    const SizedBox(height: 14),
    Row(children: [
      Expanded(child: _ActionButton(icon: Icons.image_outlined, label: 'Photo', onTap: pickImage)),
      const SizedBox(width: 10),
      Expanded(child: _ActionButton(icon: Icons.video_library_outlined, label: 'Video', onTap: pickVideo)),
    ]),
    const SizedBox(height: 20),
    const Text('PHOTO EFFECTS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white60, fontSize: 11)),
    const SizedBox(height: 10),
    Row(children: [
      Expanded(child: _ActionButton(icon: Icons.filter_b_and_w, label: 'Mono', onTap: () => applyFilter(true))),
      const SizedBox(width: 10),
      Expanded(child: _ActionButton(icon: Icons.auto_fix_high, label: 'Vivid', onTap: () => applyFilter(false))),
    ]),
    const SizedBox(height: 12),
    const Text('This first build includes photo filters and video preview. Multi-track editing, keyframes, transitions, and export rendering are not included yet.', style: TextStyle(color: Colors.white38, fontSize: 11)),
  ]);
}

class MusicPage extends StatefulWidget {
  const MusicPage({super.key});
  @override
  State<MusicPage> createState() => _MusicPageState();
}
class _MusicPageState extends State<MusicPage> {
  final player = AudioPlayer();
  final List<File> tracks = [];
  String? current;
  bool loading = false;
  Future<void> addTracks() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio, allowMultiple: true);
    if (result == null) return;
    setState(() { for (final f in result.files) { if (f.path != null && !tracks.any((e) => e.path == f.path)) tracks.add(File(f.path!)); } });
  }
  Future<void> play(File file) async {
    try {
      setState(() { loading = true; current = file.path; });
      await player.setFilePath(file.path);
      await player.play();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot play this audio: $e')));
    } finally { if (mounted) setState(() => loading = false); }
  }
  @override
  void dispose() { player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const _PageHeading(kicker: 'ETERNALMUSIC', title: 'Your Library', detail: 'Play audio files stored on your device.'),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF143B49), Color(0xFF242044)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.graphic_eq, color: cyan, size: 34), const SizedBox(height: 12),
      const Text('PERSONAL MUSIC SPACE', style: TextStyle(color: cyan, fontSize: 10, letterSpacing: 1.3)),
      const SizedBox(height: 6), const Text('Your sound. Your library.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14), _ActionButton(icon: Icons.add, label: 'Import audio files', onTap: addTracks),
    ])),
    const SizedBox(height: 22),
    Row(children: [const Expanded(child: Text('YOUR TRACKS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2))), Text('${tracks.length} files', style: const TextStyle(color: Colors.white38, fontSize: 11))]),
    const SizedBox(height: 10),
    if (tracks.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('No tracks yet. Import audio from your device.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38)))),
    ...tracks.map((f) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: violet.withOpacity(.15), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.music_note, color: violet)),
      title: Text(f.uri.pathSegments.isEmpty ? f.path : f.uri.pathSegments.last, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(current == f.path ? (loading ? 'Loading…' : 'Selected') : 'Local audio', style: const TextStyle(color: Colors.white38, fontSize: 11)),
      trailing: IconButton(icon: Icon(current == f.path && player.playing ? Icons.pause_circle : Icons.play_circle, color: cyan, size: 30), onPressed: () => current == f.path && player.playing ? player.pause() : play(f)),
      onTap: () => play(f),
    )),
  ]);
}

class DesignPage extends StatefulWidget {
  const DesignPage({super.key});
  @override
  State<DesignPage> createState() => _DesignPageState();
}
class _DesignPageState extends State<DesignPage> {
  final prompt = TextEditingController();
  final title = TextEditingController(text: 'MAKE IT\nHAPPEN');
  final subtitle = TextEditingController(text: 'Create something unforgettable.');
  Color accent = violet;
  String preset = 'Futuristic';
  final presets = ['Futuristic', 'Minimal', 'Neon', 'Elegant'];
  @override
  void dispose() { prompt.dispose(); title.dispose(); subtitle.dispose(); super.dispose(); }
  void generate() {
    final p = prompt.text.trim();
    if (p.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Write a design prompt first.'))); return; }
    final words = p.split(RegExp(r'\s+'));
    title.text = words.take(5).join(' ').toUpperCase();
    subtitle.text = 'A ${preset.toLowerCase()} design created from your prompt.';
    setState(() {});
  }
  Future<void> exportPoster() async {
    final recorder = await _posterBytes(title.text, subtitle.text, accent, preset);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/eternal_poster_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(recorder, flush: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Poster saved: ${file.path}')));
  }
  Future<Uint8List> _posterBytes(String t, String s, Color c, String style) async {
    final canvas = img.Image(width: 1080, height: 1350);
    final col = img.ColorRgb8(c.red, c.green, c.blue);
    img.fill(canvas, color: img.ColorRgb8(12, 10, 22));
    img.fillRect(canvas, x1: 0, y1: 0, x2: 1080, y2: 18, color: col);
    img.fillCircle(canvas, x: 900, y: 250, radius: 220, color: img.ColorRgba8(c.red, c.green, c.blue, 90));
    img.drawString(canvas, 'ETERNALMOTION  /  DESIGN STUDIO', font: img.arial24, x: 70, y: 90, color: img.ColorRgb8(220, 220, 235));
    final lines = t.split('\n');
    var y = 520;
    for (final line in lines.take(4)) {
      img.drawString(canvas, line.toUpperCase(), font: img.arial48, x: 70, y: y, color: img.ColorRgb8(255, 255, 255));
      y += 82;
    }
    img.drawString(canvas, s, font: img.arial24, x: 70, y: y + 30, color: img.ColorRgb8(190, 185, 210));
    img.drawString(canvas, style.toUpperCase(), font: img.arial24, x: 70, y: 1220, color: col);
    return Uint8List.fromList(img.encodePng(canvas));
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const _PageHeading(kicker: 'ETERNALDESIGN AI', title: 'Design Studio', detail: 'Turn a prompt into a poster concept.'),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('DESCRIBE YOUR DESIGN', style: TextStyle(fontSize: 11, color: Colors.white60, letterSpacing: 1)),
      const SizedBox(height: 10),
      TextField(controller: prompt, maxLines: 3, decoration: const InputDecoration(hintText: 'Example: futuristic gaming tournament poster, purple neon…', filled: true, fillColor: bg, border: OutlineInputBorder(borderSide: BorderSide.none))),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: preset, decoration: const InputDecoration(labelText: 'Visual style'), items: presets.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => preset = v ?? preset)),
      const SizedBox(height: 12),
      _ActionButton(icon: Icons.auto_awesome, label: 'Generate poster concept', onTap: generate),
    ])),
    const SizedBox(height: 18),
    const Text('POSTER PREVIEW', style: TextStyle(fontSize: 11, color: Colors.white60, letterSpacing: 1)),
    const SizedBox(height: 10),
    AspectRatio(aspectRatio: 4/5, child: Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accent.withOpacity(.65), const Color(0xFF0D0B19), const Color(0xFF15132B)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('ETERNALMOTION  /  STUDIO', style: TextStyle(fontSize: 9, letterSpacing: 2, color: Colors.white70)),
      const Spacer(),
      Text(title.text, style: const TextStyle(fontSize: 31, height: 1.05, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14), Text(subtitle.text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      const Spacer(), Text(preset.toUpperCase(), style: TextStyle(color: accent, letterSpacing: 3, fontWeight: FontWeight.bold)),
    ]))),
    const SizedBox(height: 12),
    _ActionButton(icon: Icons.download_outlined, label: 'Export poster PNG', onTap: exportPoster),
    const SizedBox(height: 10),
    const Text('Prompt-based layout generation works offline in this build. It does not call a cloud image-generation model; generated poster artwork is a typographic design.', style: TextStyle(color: Colors.white38, fontSize: 11)),
  ]);
}

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});
  @override
  State<WalletPage> createState() => _WalletPageState();
}
class _WalletPageState extends State<WalletPage> {
  double balance = 0;
  double target = 1000000;
  final name = TextEditingController(text: 'Celengan Impian');
  final amount = TextEditingController();
  final targetInput = TextEditingController(text: '1000000');
  final List<String> history = [];
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      balance = p.getDouble('balance') ?? 0;
      target = p.getDouble('target') ?? 1000000;
      history.addAll(p.getStringList('history') ?? []);
    });
  }
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble('balance', balance);
    await p.setDouble('target', target);
    await p.setStringList('history', history);
  }
  String money(double n) => 'Rp ${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  Future<void> deposit() async {
    final n = double.tryParse(amount.text.replaceAll('.', '').replaceAll(',', '.'));
    if (n == null || n <= 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid deposit amount.'))); return; }
    setState(() { balance += n; history.insert(0, '+ ${money(n)} • ${DateTime.now().toString().substring(0, 16)}'); amount.clear(); });
    await save();
  }
  Future<void> setTarget() async {
    final n = double.tryParse(targetInput.text.replaceAll('.', '').replaceAll(',', '.'));
    if (n == null || n <= 0) return;
    setState(() => target = n); await save();
  }
  @override
  void dispose() { name.dispose(); amount.dispose(); targetInput.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const _PageHeading(kicker: 'ETERNALWALLET', title: 'Celenganku', detail: 'Small steps build big dreams.'),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF1B654C), Color(0xFF142D36), Color(0xFF242044)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('TOTAL SAVINGS', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.5)),
      const SizedBox(height: 8), Text(money(balance), style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: target <= 0 ? 0 : (balance/target).clamp(0, 1), minHeight: 9, backgroundColor: Colors.white24, color: const Color(0xFF71D6A4))),
      const SizedBox(height: 8), Text('${(target <= 0 ? 0 : (balance/target*100)).clamp(0,100).toStringAsFixed(1)}% of ${money(target)} goal', style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ])),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('ADD SAVINGS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
      const SizedBox(height: 10),
      TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: 'Rp ', hintText: 'Amount', filled: true, fillColor: bg, border: OutlineInputBorder(borderSide: BorderSide.none))),
      const SizedBox(height: 10), _ActionButton(icon: Icons.add, label: 'Save money', onTap: deposit),
    ])),
    const SizedBox(height: 14),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('SAVINGS TARGET', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
      const SizedBox(height: 10),
      TextField(controller: targetInput, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: 'Rp ', filled: true, fillColor: bg, border: OutlineInputBorder(borderSide: BorderSide.none))),
      const SizedBox(height: 10), _ActionButton(icon: Icons.flag_outlined, label: 'Update target', onTap: setTarget),
    ])),
    const SizedBox(height: 20),
    const Text('TRANSACTION HISTORY', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11, color: Colors.white60)),
    const SizedBox(height: 8),
    if (history.isEmpty) const Text('No savings activity yet.', style: TextStyle(color: Colors.white38, fontSize: 12)),
    ...history.take(30).map((h) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.south_west, color: Color(0xFF71D6A4)), title: Text(h, style: const TextStyle(fontSize: 12)))),
  ]);
}

class _PageHeading extends StatelessWidget {
  final String kicker, title, detail;
  const _PageHeading({required this.kicker, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(kicker, style: const TextStyle(color: cyan, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
    const SizedBox(height: 6), Text(title, style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4), Text(detail, style: const TextStyle(color: Colors.white54, fontSize: 12)),
  ]);
}
class _ActionButton extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _ActionButton({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(height: 48, child: FilledButton.icon(
    style: FilledButton.styleFrom(backgroundColor: violet.withOpacity(.22), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
    onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
  ));
}
