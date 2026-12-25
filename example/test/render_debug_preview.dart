import 'dart:io';

import 'package:example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'quests.dart';

/// Explicit capture only, not part of the default test discovery:
/// flutter test test/render_debug_preview.dart --update-goldens
void main() {
  testWidgets('capture debug geometry, path and step panel', (t) async {
    await t.binding.setSurfaceSize(const Size(520, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(() async {
      final font = FontLoader('Roboto');
      for (final weight in ['Regular', 'Bold', 'Black']) {
        final file = File(
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
        );
        font.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
      await font.load();
      final monoCandidates = [
        if (Platform.isWindows) r'C:\Windows\Fonts\consola.ttf',
        if (Platform.isLinux)
          '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',
        if (Platform.isMacOS) '/System/Library/Fonts/Menlo.ttc',
      ];
      final monoFile = monoCandidates
          .map(File.new)
          .firstWhere(
            (file) => file.existsSync(),
            orElse: () => File(
              '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
            ),
          );
      final mono = FontLoader('monospace')
        ..addFont(
          Future.value(ByteData.sublistView(monoFile.readAsBytesSync())),
        );
      await mono.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    const key = ValueKey('debug-preview');
    await t.pumpWidget(
      const RepaintBoundary(key: key, child: GameTutorialExample()),
    );
    await layout(t);
    await t.tap(find.byKey(const ValueKey('game2')));
    await layout(t);
    await t.tap(find.byTooltip('Enable debug overlay'));
    await layout(t);
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 350)),
    );
    await t.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('../../doc/images/debug-overlay.png'),
    );
  });
}
