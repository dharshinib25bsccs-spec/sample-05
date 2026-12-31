import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('App shell renders InternHunt navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Applications'), findsWidgets);
    expect(find.text('Reviews'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}
