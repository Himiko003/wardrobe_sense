import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dynamically race Emulator (10.0.2.2), USB adb-reverse (127.0.0.1),
  // and Wireless LAN (UDP broadcast + known LAN IP) in parallel (<15ms)
  // before the first frame renders.
  await AppConfig.discoverBestHost();

  runApp(const ProviderScope(child: WardrobeSenseApp()));
}
