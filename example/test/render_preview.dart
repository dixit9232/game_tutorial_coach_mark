import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:example/main.dart';

import 'quests.dart';

void main() {
  testWidgets('capture', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 780));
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
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    const key = ValueKey('demo');
    await t.pumpWidget(
      const RepaintBoundary(key: key, child: GameTutorialExample()),
    );
    await layout(t);
    for (int i = 0; i < 4; i++) {
      if (i > 0) await t.tap(find.byKey(ValueKey('game$i')));
      await layout(t);
      if (i == 1) {
        await t.tapAt(const Offset(195, 314));
        await layout(t);
      }
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 180)),
      );
      await t.pump();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('../../doc/images/quest$i.png'),
      );
    }
  });
}
