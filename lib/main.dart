import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'firebase_options.dart'; // dihasilkan oleh `flutterfire configure`
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Izinkan semua orientasi (portrait & landscape).
  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  await initDependencies();
  runApp(const ENesaApp());
}
