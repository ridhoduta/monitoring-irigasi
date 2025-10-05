import 'package:flutter/material.dart';
import 'package:irigasi_app/ui/screens/average/average_screen.dart';
import 'home/home_screen.dart';
import 'node1/node1_screen.dart';
import 'node2/node2_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    Node1Screen(),
    Node2Screen(),
    AverageScreen(), // ✅ tambahkan screen baru
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // ✅ biar support >3 item
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sensors),
            label: "Node 1",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sensors_outlined),
            label: "Node 2",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics), // ✅ pakai icon lebih cocok
            label: "Average",
          ),
        ],
      ),
    );
  }
}
