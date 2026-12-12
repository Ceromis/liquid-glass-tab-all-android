import 'package:liquid_glass_tab_all_android/liquid_glass_tab_all_android.dart';
import 'package:flutter/material.dart';

void main() => runApp(const Gallery());

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  int selected = 0;
  bool dark = false;
  bool tilt = true;
  static const tabs = [
    (Icons.landscape_rounded, 'Explore'),
    (Icons.layers_rounded, 'Layers'),
    (Icons.bookmark_rounded, 'Saved'),
    (Icons.tune_rounded, 'Adjust'),
  ];
  static const palettes = [
    ('Blue hour', 0xff192c76, 0xff5786ed, 0xffffcbab),
    ('Still water', 0xff08464b, 0xff27a997, 0xffccf2ae),
    ('Afterglow', 0xff512473, 0xffe06885, 0xffffc377),
    ('Indigo', 0xff24185b, 0xff8463dc, 0xffcfe6ff),
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff365cde),
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
    ),
    home: Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text(
          'Liquid Glass Tab',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Tilt lighting',
            icon: Icon(
              tilt
                  ? Icons.screen_rotation_rounded
                  : Icons.screen_lock_rotation_rounded,
            ),
            onPressed: () => setState(() => tilt = !tilt),
          ),
          IconButton(
            tooltip: 'Switch theme',
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => setState(() => dark = !dark),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          Text(
            tabs[selected].$2,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          const Text('Hold and drag across the navigation bar.'),
          const SizedBox(height: 20),
          for (var i = 0; i < palettes.length; i++)
            _Swatch(palettes[(i + selected) % palettes.length]),
        ],
      ),
      bottomNavigationBar: GlassNavBar(
        enableTilt: tilt,
        items: [
          for (var i = 0; i < tabs.length; i++)
            GlassNavItem(
              icon: tabs[i].$1,
              label: tabs[i].$2,
              selected: i == selected,
              onTap: () => setState(() => selected = i),
            ),
        ],
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);
  final (String, int, int, int) palette;
  @override
  Widget build(BuildContext context) {
    final (name, a, b, c) = palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 202,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(a), Color(b), Color(c)],
        ),
      ),
      child: Stack(
        children: [
          for (var n = 0; n < 6; n++)
            Positioned(
              right: -62.0 + n * 19,
              bottom: -116.0 + n * 14,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white54, width: 1.4),
                ),
              ),
            ),
          Positioned(
            top: 24,
            left: 24,
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Positioned(
            bottom: 22,
            left: 24,
            child: Row(
              children: [
                for (final color in [a, b, c])
                  Container(
                    width: 26,
                    height: 26,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white70),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
