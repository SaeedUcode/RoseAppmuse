import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/featured_card.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: child),
      );

  testWidgets('renders title, hero metric, unit and subtitle (gradient mode)', (tester) async {
    await tester.pumpWidget(wrap(const FeaturedCard(
      title: 'Today',
      primaryValue: '1,240',
      secondaryLabel: 'steps',
      subtitle: 'On a 7-day streak',
      icon: Icons.local_fire_department,
    )));

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1,240'), findsOneWidget);
    expect(find.text('steps'), findsOneWidget);
    expect(find.text('On a 7-day streak'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invokes onTap when pressed', (tester) async {
    var tapped = false;
    await tester.pumpWidget(wrap(FeaturedCard(
      title: 'Goal',
      onTap: () => tapped = true,
    )));

    await tester.tap(find.byType(FeaturedCard));
    expect(tapped, isTrue);
  });
}
