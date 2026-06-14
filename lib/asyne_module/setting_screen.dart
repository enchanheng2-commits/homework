import 'package:flutter/material.dart';
import 'dark_logic.dart';
import 'gridstyle_logic.dart';
import 'package:provider/provider.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    final pic =
    "https://i.pinimg.com/474x/23/ec/f6/23ecf6a0b07f3f818e3ec4c5035af3bc.jpg";

    bool isGridStyle = context.watch<GridstyleLogic>().isGridStyle;
    bool dark = context.watch<DarkLogic>().dark;

    return Scaffold(
      appBar: AppBar(title: Text("Settings")),
      body: ListView(
        padding: EdgeInsets.all(8),
        children: [
          Padding(padding: const EdgeInsets.all(8.0), 
          child: CircleAvatar(radius: 100,backgroundImage: NetworkImage(pic)),
          ),
          Divider(),
          Card(
            child: ListTile(
              leading: Icon(Icons.lightbulb),
              title: Text("Switched to ${dark ? "Dark" : "Light"} Mode"),
              trailing: Icon(dark ? Icons.dark_mode : Icons.light_mode),
              onTap: () {
                context.read<DarkLogic>().toggleDark();
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.style),
              title: Text("Switched to ${isGridStyle ? "Gride" : "List"} Style"),
              trailing: Icon(isGridStyle ? Icons.grid_view : Icons.list),
              onTap: () {
                context.read<GridstyleLogic>().toggleStyle();
              },
            ),
          )
        ],
      ),
    );
  }
}