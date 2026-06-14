import 'product_screen.dart';
import 'setting_screen.dart';
import 'search_screen.dart';
import 'movie_screen.dart';
import 'people_screen.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';


class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  @override
  Widget build(BuildContext context) {
    return PersistentTabView(
        tabs: [
           PersistentTabConfig(
            screen: MovieScreen(),
            item: ItemConfig(
              icon: Icon(Icons.movie),
              title: "Movie",
              activeForegroundColor: Theme.of( context).colorScheme.primary,
            ),
          ),
           PersistentTabConfig(
            screen: PeopleScreen(),
            item: ItemConfig(
              icon: Icon(Icons.person),
              title: "People",
              activeForegroundColor: Theme.of( context).colorScheme.primary,
            ),
          ),
          PersistentTabConfig(
            screen: ProductScreen(),
            item: ItemConfig(
              icon: Icon(Icons.home),
              title: "Home",
              activeForegroundColor: Theme.of( context).colorScheme.primary,
            ),
          ),
          PersistentTabConfig(
            screen: SearchScreen(), 
            item: ItemConfig(
              icon: Icon(Icons.search),
              title: "Search",
              activeForegroundColor: Theme.of( context).colorScheme.primary,
            ),
          ),
          PersistentTabConfig(
            screen: SettingScreen(),
            item: ItemConfig(
              icon: Icon(Icons.settings),
              title: "Settings",
              activeForegroundColor: Theme.of( context).colorScheme.primary,
            ),
          ),
        ],
        navBarBuilder: (navBarConfig) => Style2BottomNavBar(
          navBarConfig: navBarConfig,
          navBarDecoration: NavBarDecoration(
            color: Theme.of(context).colorScheme.onInverseSurface,
        ),
      ),
    );
  }
}