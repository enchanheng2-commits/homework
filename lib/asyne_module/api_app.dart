import 'package:app1/asyne_module/parent_screen.dart';

import 'dark_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'product_screen.dart';

class ApiApp extends StatelessWidget {
  const ApiApp({super.key});

  @override
  Widget build(BuildContext context) {

    bool dark = context.watch<DarkLogic>().dark;

    return MaterialApp(
      home: ParentScreen(),
      themeMode: dark? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        
      ),
    );
  }
}