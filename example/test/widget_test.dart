import 'package:flutter_test/flutter_test.dart';
import 'package:example/main.dart';

import 'quests.dart';

void main() {
  quests();
  testWidgets('example renders and restarts tutorial', (tester) async {
    await tester.pumpWidget(const GameTutorialExample());
    expect(find.text('Water Sort'), findsOneWidget);
    await tester.tap(find.byTooltip('Start tutorial'));
    await layout(tester);
    expect(find.text('Select a bottle'), findsOneWidget);
  });
}
