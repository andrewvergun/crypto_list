import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:crypto_list/features/home_page/presentation/pages/home_page.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'SFProText',
      ),
      home: HomePage(),
    );
  }
}
