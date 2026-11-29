import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'utils/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerTimeagoLocales();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
