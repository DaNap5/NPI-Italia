import 'package:flutter/material.dart';

import 'screens/unregistered_page.dart';
import 'screens/registered_page.dart';

import 'database/user_session.dart';

void main() async {
  // Needed to user SharedPreferences before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  final String? activeUsername = await UserSession().getUserSession();

  runApp(MyApp(activeUsername: activeUsername));
}

class MyApp extends StatelessWidget {
  final String? activeUsername;

  const MyApp({super.key, this.activeUsername});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi aplicación',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: activeUsername != null
          ? RegisteredPage(username: activeUsername!)
          : const UnregisteredPage(),
    );
  }
}
