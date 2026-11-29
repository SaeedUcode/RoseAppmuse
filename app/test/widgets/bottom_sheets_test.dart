import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/bottom_sheets.dart';

void main() {
  testWidgets('opens a draggable sheet and renders its builder content', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showSafeBottomSheet<void>(
                context,
                builder: (scrollController) => ListView(
                  controller: scrollController,
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: TextField(decoration: InputDecoration(labelText: 'Name')),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
