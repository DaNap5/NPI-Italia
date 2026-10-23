import 'package:flutter/material.dart';

import 'package:npi/ui/home/home_page.dart';
import 'package:npi/data/repositories/user/user_repository.dart';

void main() async {
  // Needed to user SharedPreferences before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  final String? activeUsername = await UserRepository().getUserSession();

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
      home: HomePage(username: activeUsername),
    );
  }
}
