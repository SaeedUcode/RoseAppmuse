import 'package:flutter_test/flutter_test.dart';

import 'package:app/providers/toast_provider.dart';

void main() {
  group('ToastNotifier', () {
    test('show() sets the active toast', () {
      final notifier = ToastNotifier();
      expect(notifier.state, isNull);
      notifier.show(const Toast(message: 'Hej'));
      expect(notifier.state?.message, 'Hej');
      expect(notifier.state?.kind, ToastKind.info);
      notifier.dismiss();
    });

    test('success/warning/error helpers pick the right kind', () {
      final notifier = ToastNotifier();
      notifier.success('S');
      expect(notifier.state?.kind, ToastKind.success);
      notifier.warning('W');
      expect(notifier.state?.kind, ToastKind.warning);
      notifier.error('E');
      expect(notifier.state?.kind, ToastKind.error);
      notifier.dismiss();
    });

    test('showing a new toast cancels the previous auto-dismiss timer', () async {
      final notifier = ToastNotifier();
      notifier.show(const Toast(message: 'First', duration: Duration(milliseconds: 50)));
      notifier.show(const Toast(message: 'Second', duration: Duration(seconds: 30)));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(notifier.state?.message, 'Second', reason: 'First toast should not have dismissed Second');
      notifier.dismiss();
    });

    test('dismiss() clears the active toast', () {
      final notifier = ToastNotifier();
      notifier.show(const Toast(message: 'Going away'));
      notifier.dismiss();
      expect(notifier.state, isNull);
    });
  });
}
