import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/node1/node1_screen.dart';
import '../screens/node2/node2_screen.dart';

class AppRoutes {
  static const home = '/';
  static const node1 = '/node1';
  static const node2 = '/node2';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case node1:
        return MaterialPageRoute(builder: (_) => const Node1Screen());
      case node2:
        return MaterialPageRoute(builder: (_) => const Node2Screen());
      default:
        return MaterialPageRoute(
            builder: (_) => const Scaffold(body: Center(child: Text('404'))));
    }
  }
}
