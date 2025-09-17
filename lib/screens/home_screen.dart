import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'report_screen.dart';
import 'hazard_screen.dart';
import 'training_screen.dart';
import 'sos_screen.dart';
import 'home_drawer.dart';
import 'home_notifications.dart';
import '../widgets/bottom_navigation_bar.dart';
import '../widgets/top_navigation_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Default selected index to Hazards screen
  int _selectedIndex = 2; // HazardsScreen index

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<String> _titles = [
    "Map",
    "Report",
    "Hazards",
    "Training",
    "SOS",
  ];

  final List<Widget> _pages = [
    const MapScreen(),
    const ReportScreen(),
    const HazardsScreen(),
    TrainingScreen(),
    const SOSScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: HomeTopAppBar(
        title: _titles[_selectedIndex],
        onDrawerTap: () => _scaffoldKey.currentState?.openDrawer(),
        onNotificationTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomeNotifications()),
          );
        },
      ),
      drawer: const HomeDrawer(), // removed onSelectPage
      body: _pages[_selectedIndex],
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
