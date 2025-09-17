import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      backgroundColor: const Color(0xFF121212),
      selectedItemColor: const Color(0xFFD32F2F),
      unselectedItemColor: Colors.grey[500],
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedLabelStyle: GoogleFonts.albertSans(fontSize: 12, fontWeight: FontWeight.bold),
      unselectedLabelStyle: GoogleFonts.albertSans(fontSize: 12),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.map),
          label: "Map",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.report),
          label: "Report",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.warning),
          label: "Hazards",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.school),
          label: "Training",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.call),
          label: "SOS",
        ),
      ],
    );
  }
}
