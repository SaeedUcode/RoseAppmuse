import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/widgets/paginated_list.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

Future<void> _flushFetch(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  testWidgets('shows an initial fetch failure instead of the empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        PaginatedListView<int>(
          fetchPage: (_) async => throw Exception('offline'),
          itemBuilder: (item) => Text('$item'),
          emptyWidget: const Text('EMPTY'),
        ),
      ),
    );
    await _flushFetch(tester);

    expect(find.byKey(PaginatedListKeys.initialError), findsOneWidget);
    expect(find.byKey(PaginatedListKeys.initialRetry), findsOneWidget);
    expect(find.text('EMPTY'), findsNothing);
  });

  testWidgets('keeps loaded rows when a later page fails', (tester) async {
    await tester.pumpWidget(
      _host(
        PaginatedListView<int>(
          fetchPage: (page) async {
            if (page == 1) {
              return const PaginatedData(items: [1, 2], hasMore: true);
            }
            throw Exception('page failed');
          },
          itemBuilder: (item) => Text('row-$item'),
          collectionBuilder: (children) => ListView(children: children),
        ),
      ),
    );
    await _flushFetch(tester);
    await tester.tap(find.byKey(PaginatedListKeys.loadMore));
    await _flushFetch(tester);

    expect(find.text('row-1'), findsOneWidget);
    expect(find.text('row-2'), findsOneWidget);
    expect(find.byKey(PaginatedListKeys.pageError), findsOneWidget);
    expect(find.byKey(PaginatedListKeys.pageRetry), findsOneWidget);
  });

  testWidgets('deduplicates overlapping pages by stable item identity', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        PaginatedListView<int>(
          fetchPage: (page) async => page == 1
              ? const PaginatedData(items: [1, 2], hasMore: true)
              : const PaginatedData(items: [2, 3], hasMore: false),
          itemBuilder: (item) => Text('row-$item'),
          itemKey: (item) => item,
          collectionBuilder: (children) => ListView(children: children),
        ),
      ),
    );
    await _flushFetch(tester);
    await tester.tap(find.byKey(PaginatedListKeys.loadMore));
    await _flushFetch(tester);

    expect(find.text('row-1'), findsOneWidget);
    expect(find.text('row-2'), findsOneWidget);
    expect(find.text('row-3'), findsOneWidget);
  });
}
