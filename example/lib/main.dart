import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BirdsBackdropExampleApp());
}

/// Minimal `pub.dev` example showcasing [EcBackdrop.birds] with optional
/// [EcBackdropController] playback control.
///
/// The `controller` parameter is **optional**. Omit it (`const EcBackdrop.birds()`)
/// for a zero-boilerplate backdrop that starts animating automatically.
///
/// When you do pass a controller, manage its lifecycle in a [StatefulWidget]
/// (`initState` / `dispose`, as shown below) or with a hook-based lifecycle
/// package such as `flutter_hooks` (`HookWidget`).
class BirdsBackdropExampleApp extends StatelessWidget {
  /// Creates the example app.
  const BirdsBackdropExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'flutter_ec_backdrop Example',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const _BirdsExamplePage(),
  );
}

class _BirdsExamplePage extends StatefulWidget {
  const _BirdsExamplePage();

  @override
  State<_BirdsExamplePage> createState() => _BirdsExamplePageState();
}

class _BirdsExamplePageState extends State<_BirdsExamplePage> {
  // Optional: omit `controller` if you do not need imperative playback control.
  // In best practice, create and dispose it inside a StatefulWidget (or a
  // HookWidget when using `flutter_hooks`).
  late final EcBackdropController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EcBackdropController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B1120),
    body: Stack(
      fit: .expand,
      children: [
        EcBackdrop.birds(controller: _controller, birdCount: 28, speed: 1.0),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.tonal(
                      onPressed: _controller.isRunning
                          ? null
                          : _controller.start,
                      child: const Text('Start'),
                    ),
                    FilledButton.tonal(
                      onPressed: _controller.isPaused
                          ? null
                          : _controller.pause,
                      child: const Text('Pause'),
                    ),
                    FilledButton.tonal(
                      onPressed: _controller.isStopped
                          ? null
                          : _controller.stop,
                      child: const Text('Stop'),
                    ),
                    OutlinedButton(
                      onPressed: _controller.restart,
                      child: const Text('Restart'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
