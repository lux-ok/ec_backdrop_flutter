// core_purity_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lib/src/core purity guard', () {
    const forbiddenTokens = <String>[
      'dart:ui',
      'package:flutter/',
      'package:material_ui/',
      'package:web/',
      'dart:html',
      'dart:js_interop',
      '../backdrop/',
      '../widget/',
      '../demo/',
    ];

    const expectedFiles = <String>[
      'ec_backdrop_core.dart',
      'ec_argb.dart',
      'ec_backdrop_alignment.dart',
      'ec_backdrop_enums.dart',
      'ec_backdrop_playback_state.dart',
      'ec_math_common.dart',
      'ec_math_marching_squares.dart',
      'ec_math_noise.dart',
      'ec_math_spatial_hash.dart',
    ];

    test('contains expected pure-Dart foundation files', () {
      final coreDir = Directory('lib/src/core');
      expect(coreDir.existsSync(), isTrue);

      final dartFiles =
          coreDir
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      expect(dartFiles, isNotEmpty);

      final names = dartFiles.map((file) => file.uri.pathSegments.last).toSet();
      for (final expected in expectedFiles) {
        expect(
          names,
          contains(expected),
          reason: 'Missing expected core file $expected in lib/src/core/.',
        );
      }
    });

    test('has zero forbidden framework, web, or UI-layer imports', () {
      final coreDir = Directory('lib/src/core');
      final dartFiles =
          coreDir
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      final directivePattern = RegExp(
        r'''^\s*(?:import|export|part(?:\s+of)?|///\s*@docImport)\b''',
      );
      final violations = <String>[];

      for (final file in dartFiles) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (!directivePattern.hasMatch(line)) continue;
          for (final token in forbiddenTokens) {
            if (line.contains(token)) {
              violations.add(
                '${file.path}:${i + 1}: forbidden "$token" -> $line',
              );
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason: 'lib/src/core must remain pure Dart:\n${violations.join('\n')}',
      );
    });
  });
}
