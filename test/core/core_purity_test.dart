// core_purity_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lib/src/core purity and layer guards', () {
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
      'ec_sim.dart',
      'ec_sim_alignment.dart',
      'ec_sim_argb.dart',
      'ec_sim_axis.dart',
      'ec_sim_motion.dart',
      'ec_math_buffers.dart',
      'ec_math_common.dart',
      'ec_math_marching_squares.dart',
      'ec_math_noise.dart',
      'ec_math_spatial_hash.dart',
      'ec_sim_aurora.dart',
      'ec_sim_birds.dart',
      'ec_sim_blur.dart',
      'ec_sim_bokeh.dart',
      'ec_sim_caustics.dart',
      'ec_sim_dna_helix.dart',
      'ec_sim_fireflies.dart',
      'ec_sim_flow_field.dart',
      'ec_sim_game_of_life.dart',
      'ec_sim_grid.dart',
      'ec_sim_halftone.dart',
      'ec_sim_lightning.dart',
      'ec_sim_lissajous.dart',
      'ec_sim_low_poly.dart',
      'ec_sim_matrix_rain.dart',
      'ec_sim_metaballs.dart',
      'ec_sim_petals.dart',
      'ec_sim_plexus.dart',
      'ec_sim_radar.dart',
      'ec_sim_rain.dart',
      'ec_sim_ripple.dart',
      'ec_sim_snow.dart',
      'ec_sim_starfield.dart',
      'ec_sim_topographic.dart',
      'ec_sim_tv_noise.dart',
      'ec_sim_vignette.dart',
      'ec_sim_warp.dart',
      'ec_sim_wave.dart',
    ];

    List<File> listCoreFiles(String dirPath) {
      final dir = Directory(dirPath);
      expect(dir.existsSync(), isTrue, reason: 'Missing directory $dirPath.');
      return dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
    }

    final directivePattern = RegExp(
      r'''^\s*(?:import|export|part(?:\s+of)?|///\s*@docImport)\b''',
    );

    test('contains expected pure-Dart ec_sim files', () {
      final dartFiles = listCoreFiles('lib/src/core');
      expect(dartFiles, isNotEmpty);

      final names = dartFiles.map((file) => file.uri.pathSegments.last).toSet();
      expect(
        names,
        unorderedEquals(expectedFiles),
        reason: 'lib/src/core/ must match the exact expected ec_sim file set.',
      );
    });

    test('contains zero filenames with "backdrop"', () {
      final dartFiles = listCoreFiles('lib/src/core');
      final offending = dartFiles
          .map((file) => file.path)
          .where((path) => path.toLowerCase().contains('backdrop'))
          .toList();

      expect(
        offending,
        isEmpty,
        reason:
            'Core files must stay backdrop-agnostic:\n${offending.join('\n')}',
      );
    });

    test('has zero forbidden framework, web, or UI-layer imports', () {
      final dartFiles = listCoreFiles('lib/src/core');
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

    test('math layer stays strictly self-contained (zero ../ or sim/ imports)', () {
      final mathFiles = listCoreFiles('lib/src/core/math');
      final violations = <String>[];

      for (final file in mathFiles) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (!directivePattern.hasMatch(line)) continue;
          if (line.contains('../') || line.contains('sim/')) {
            violations.add('${file.path}:${i + 1}: $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'lib/src/core/math must depend only on dart:* and sibling math files:\n${violations.join('\n')}',
      );
    });

    test('sim layer stays decoupled from ec_sim_motion.dart', () {
      final simFiles = listCoreFiles('lib/src/core/sim');
      final violations = <String>[];

      for (final file in simFiles) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (!directivePattern.hasMatch(line)) continue;
          if (line.contains('ec_sim_motion.dart')) {
            violations.add('${file.path}:${i + 1}: $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'lib/src/core/sim must not depend on ec_sim_motion.dart:\n${violations.join('\n')}',
      );
    });
  });
}
