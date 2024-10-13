import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/app.dart';

void main() {
  // Clean web addresses (/order instead of /#/order). The host must send
  // every unknown path to index.html; see MD/tasks.md chunk 20.
  usePathUrlStrategy();
  runApp(const CraveApp());
}
