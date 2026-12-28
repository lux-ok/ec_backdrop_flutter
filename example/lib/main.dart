import 'package:flutter_ec_backdrop/demo.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const EcBackdropExampleApp());
}

/// Interactive gallery showcasing all 28 backdrops in `flutter_ec_backdrop`.
class EcBackdropExampleApp extends StatelessWidget {
  /// Creates the example application.
  const EcBackdropExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_ec_backdrop Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const _BackdropGalleryPage(),
    );
  }
}

class _DemoEntry {
  const _DemoEntry({
    required this.name,
    required this.isStatic,
    required this.builder,
  });

  final String name;
  final bool isStatic;
  final WidgetBuilder builder;
}

final List<_DemoEntry> _demos = [
  // Animated backdrops (25)
  _DemoEntry(
    name: 'Aurora',
    isStatic: false,
    builder: (_) => const EcAuroraDemo(),
  ),
  _DemoEntry(
    name: 'Birds',
    isStatic: false,
    builder: (_) => const EcBirdsDemo(),
  ),
  _DemoEntry(
    name: 'Bokeh',
    isStatic: false,
    builder: (_) => const EcBokehDemo(),
  ),
  _DemoEntry(
    name: 'Caustics',
    isStatic: false,
    builder: (_) => const EcCausticsDemo(),
  ),
  _DemoEntry(
    name: 'DNA Helix',
    isStatic: false,
    builder: (_) => const EcDnaHelixDemo(),
  ),
  _DemoEntry(
    name: 'Fireflies',
    isStatic: false,
    builder: (_) => const EcFirefliesDemo(),
  ),
  _DemoEntry(
    name: 'Flow Field',
    isStatic: false,
    builder: (_) => const EcFlowFieldDemo(),
  ),
  _DemoEntry(
    name: 'Game of Life',
    isStatic: false,
    builder: (_) => const EcGameOfLifeDemo(),
  ),
  _DemoEntry(
    name: 'Halftone',
    isStatic: false,
    builder: (_) => const EcHalftoneDemo(),
  ),
  _DemoEntry(
    name: 'Lightning',
    isStatic: false,
    builder: (_) => const EcLightningDemo(),
  ),
  _DemoEntry(
    name: 'Lissajous',
    isStatic: false,
    builder: (_) => const EcLissajousDemo(),
  ),
  _DemoEntry(
    name: 'Low Poly',
    isStatic: false,
    builder: (_) => const EcLowPolyDemo(),
  ),
  _DemoEntry(
    name: 'Matrix Rain',
    isStatic: false,
    builder: (_) => const EcMatrixRainDemo(),
  ),
  _DemoEntry(
    name: 'Metaballs',
    isStatic: false,
    builder: (_) => const EcMetaballsDemo(),
  ),
  _DemoEntry(
    name: 'Petals',
    isStatic: false,
    builder: (_) => const EcPetalsDemo(),
  ),
  _DemoEntry(
    name: 'Plexus',
    isStatic: false,
    builder: (_) => const EcPlexusDemo(),
  ),
  _DemoEntry(
    name: 'Radar',
    isStatic: false,
    builder: (_) => const EcRadarDemo(),
  ),
  _DemoEntry(name: 'Rain', isStatic: false, builder: (_) => const EcRainDemo()),
  _DemoEntry(
    name: 'Ripple',
    isStatic: false,
    builder: (_) => const EcRippleDemo(),
  ),
  _DemoEntry(name: 'Snow', isStatic: false, builder: (_) => const EcSnowDemo()),
  _DemoEntry(
    name: 'Starfield',
    isStatic: false,
    builder: (_) => const EcStarfieldDemo(),
  ),
  _DemoEntry(
    name: 'Topographic',
    isStatic: false,
    builder: (_) => const EcTopographicDemo(),
  ),
  _DemoEntry(
    name: 'TV Noise',
    isStatic: false,
    builder: (_) => const EcTvNoiseDemo(),
  ),
  _DemoEntry(name: 'Warp', isStatic: false, builder: (_) => const EcWarpDemo()),
  _DemoEntry(name: 'Wave', isStatic: false, builder: (_) => const EcWaveDemo()),
  // Static backdrops (3)
  _DemoEntry(name: 'Blur', isStatic: true, builder: (_) => const EcBlurDemo()),
  _DemoEntry(name: 'Grid', isStatic: true, builder: (_) => const EcGridDemo()),
  _DemoEntry(
    name: 'Vignette',
    isStatic: true,
    builder: (_) => const EcVignetteDemo(),
  ),
];

class _BackdropGalleryPage extends StatefulWidget {
  const _BackdropGalleryPage();

  @override
  State<_BackdropGalleryPage> createState() => _BackdropGalleryPageState();
}

class _BackdropGalleryPageState extends State<_BackdropGalleryPage> {
  int _selectedIndex = 0;

  void _select(int index, {bool closeDrawer = false}) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
    if (closeDrawer) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildList({required bool closeDrawer}) {
    final animatedCount = _demos.where((d) => !d.isStatic).length;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _demos.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const _SectionHeader(title: 'Animated (25)');
        }
        if (index == animatedCount + 1) {
          return const _SectionHeader(title: 'Static (3)');
        }
        final demoIndex = index <= animatedCount ? index - 1 : index - 2;
        final demo = _demos[demoIndex];
        final selected = demoIndex == _selectedIndex;
        return ListTile(
          dense: true,
          selected: selected,
          title: Text(demo.name),
          onTap: () => _select(demoIndex, closeDrawer: closeDrawer),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _demos[_selectedIndex];
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final canvas = KeyedSubtree(
          key: ValueKey(current.name),
          child: current.builder(context),
        );

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          'flutter_ec_backdrop',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(child: _buildList(closeDrawer: false)),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: canvas),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(current.name)),
          drawer: Drawer(child: SafeArea(child: _buildList(closeDrawer: true))),
          body: canvas,
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: Color(0x99FFFFFF),
        ),
      ),
    );
  }
}
