import 'package:app1/asyne_module/api_app.dart';
import 'package:app1/asyne_module/dark_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'gridstyle_logic.dart';


Widget apiProvider(){
  return MultiProvider(
    providers: [
      
      ChangeNotifierProvider(create: (context) => DarkLogic()),
      ChangeNotifierProvider(create: (context) => GridstyleLogic()),
      ],
    child: ApiApp(),
  );
} 