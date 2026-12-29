import 'package:flutter_ec_backdrop/demo.dart';
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const EcBackdropExampleApp());
}

/// Interactive gallery showcasing all 28 backdrops in `flutter_ec_backdrop`.
class EcBackdropExampleApp extends StatelessWidget {
  /// Creates the example application.
  const EcBackdropExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'flutter_ec_backdrop Demo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const _BackdropGalleryPage(),
  );
}

class _BackdropGalleryPage extends StatefulWidget {
  const _BackdropGalleryPage();

  @override
  State<_BackdropGalleryPage> createState() => _BackdropGalleryPageState();
}

class _BackdropGalleryPageState extends State<_BackdropGalleryPage> {
  final EcBackdropController _controller = EcBackdropController(
    initialStatus: .running,
  );
  final Map<int, EcBackdropDemoModel> _models = {};
  late final ValueNotifier<EcBackdropDemoModel> _activeDemo;
  final ValueNotifier<EcDemoSurface> _surface = ValueNotifier(.dark);
  final ValueNotifier<Color> _customColor = ValueNotifier(
    const Color(0xFF0F172A),
  );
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
    _surface.dispose();
    _customColor.dispose();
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
      surface: _surface,
      customColor: _customColor,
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
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: Color(0x99FFFFFF),
      ),
    ),
  );
}
