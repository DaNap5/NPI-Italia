import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'miscellaneous/miscellaneous_page.dart';

class NpiApp extends StatelessWidget {
  const NpiApp({super.key, this.loadPreferences});
  final Future<SharedPreferences> Function()? loadPreferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NPI Student View',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
      useMaterial3: true,
    ),
    home: const MiscellaneousPage(),
  );
}