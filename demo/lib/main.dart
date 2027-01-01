import 'package:flutter_ec_backdrop/demo.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const EcBackdropExampleApp());
}

/// Interactive gallery showcasing all 28 backdrops in `flutter_ec_backdrop`.
class EcBackdropExampleApp extends StatefulWidget {
  /// Creates the example application.
  const EcBackdropExampleApp({super.key});

  @override
  State<EcBackdropExampleApp> createState() => _EcBackdropExampleAppState();
}

class _EcBackdropExampleAppState extends State<EcBackdropExampleApp> {
  static final ThemeData _lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF38BDF8),
      brightness: .light,
      dynamicSchemeVariant: .vibrant,
    ),
    useMaterial3: true,
  );
  static final ThemeData _darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF38BDF8),
      brightness: .dark,
      dynamicSchemeVariant: .vibrant,
    ),
    useMaterial3: true,
  );

  final ValueNotifier<Brightness> _brightness = ValueNotifier(.dark);

  @override
  void dispose() {
    _brightness.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Brightness>(
    valueListenable: _brightness,
    builder: (context, brightness, _) => MaterialApp(
      title: 'flutter_ec_backdrop Demo',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: brightness == .dark ? .dark : .light,
      home: _BackdropGalleryPage(brightness: _brightness),
    ),
  );
}

class _BackdropGalleryPage extends StatefulWidget {
  const _BackdropGalleryPage({required this.brightness});

  final ValueNotifier<Brightness> brightness;

  @override
  State<_BackdropGalleryPage> createState() => _BackdropGalleryPageState();
}

class _BackdropGalleryPageState extends State<_BackdropGalleryPage> {
  final EcBackdropController _controller = EcBackdropController(
    initialStatus: .running,
  );
  final Map<int, EcBackdropDemoModel> _models = {};
  late final ValueNotifier<EcBackdropDemoModel> _activeDemo;
  final ValueNotifier<bool> _showPattern = ValueNotifier(false);
  final ValueNotifier<Color?> _backgroundColor = ValueNotifier(null);
  final ValueNotifier<bool> _expanded = ValueNotifier(false);

  EcBackdropDemoModel _modelFor(int index) => _models.putIfAbsent(
    index,
    () => kEcBackdropDemos[index].createModel(controller: _controller),
  );

  @override
  void initState() {
    super.initState();
    _activeDemo = ValueNotifier(_modelFor(0));
  }

  @override
  void dispose() {
    _activeDemo.dispose();
    _showPattern.dispose();
    _backgroundColor.dispose();
    _expanded.dispose();
    for (final model in _models.values) {
      model.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  void _select(int index, {bool closeDrawer = false}) {
    if (!kEcBackdropDemos[index].isStatic && !_controller.isRunning) {
      _controller.start();
    }
    _activeDemo.value = _modelFor(index);
    if (closeDrawer) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildList({required bool closeDrawer}) {
    final animatedCount = kEcBackdropDemos.where((d) => !d.isStatic).length;
    final staticCount = kEcBackdropDemos.length - animatedCount;
    return ValueListenableBuilder<EcBackdropDemoModel>(
      valueListenable: _activeDemo,
      builder: (context, activeModel, _) => ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: kEcBackdropDemos.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _SectionHeader(title: 'Animated ($animatedCount)');
          }
          if (index == animatedCount + 1) {
            return _SectionHeader(title: 'Static ($staticCount)');
          }
          final demoIndex = index <= animatedCount ? index - 1 : index - 2;
          final demo = kEcBackdropDemos[demoIndex];
          final selected = demo.factoryName == activeModel.factoryName;
          return ListTile(
            dense: !closeDrawer,
            selected: selected,
            title: Text(demo.name),
            onTap: () => _select(demoIndex, closeDrawer: closeDrawer),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final frame = EcBackdropDemoFrame(
      demo: _activeDemo,
      brightness: widget.brightness,
      showPattern: _showPattern,
      backgroundColor: _backgroundColor,
      expanded: _expanded,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: .stretch,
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
                Expanded(child: frame),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: ValueListenableBuilder<EcBackdropDemoModel>(
              valueListenable: _activeDemo,
              builder: (context, model, _) => Text(model.name),
            ),
          ),
          drawer: Drawer(child: SafeArea(child: _buildList(closeDrawer: true))),
          body: frame,
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
