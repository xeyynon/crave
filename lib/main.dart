import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';
import 'core/storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Clean web addresses (/order instead of /#/order). The host must send
  // every unknown path to index.html; see MD/tasks.md chunk 20.
  usePathUrlStrategy();

  // Browser storage can be blocked (some private modes). The app still
  // works then; it just won't remember anything after a reload.
  LocalStore store;
  try {
    store = await DeviceStore.open();
  } catch (e) {
    debugPrint('Browser storage unavailable, nothing will be saved: $e');
    store = MemoryStore();
  }
  runApp(CraveApp(store: store));
}
