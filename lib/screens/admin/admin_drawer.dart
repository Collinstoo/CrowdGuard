import 'package:crowdguard/screens/admin/admin_panel.dart';
import 'package:crowdguard/screens/admin/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'admin_panel_screen.dart';
import 'users_screen.dart';
// import 'admin_report_screen.dart';
import 'admin_settings_screen.dart';

class AdminDrawer extends StatefulWidget {
  const AdminDrawer({super.key});

  @override
  State<AdminDrawer> createState() => _AdminDrawerState();
}

class _AdminDrawerState extends State<AdminDrawer> {
  String username = "";
  String email = "";

  @override
  void initState() {
    super.initState();
    loadUserDetails();
  }

  Future<void> loadUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("username") ?? "Admin User";
      email = prefs.getString("email") ?? "admin@example.com";
    });
  }

  String getInitials(String name) {
    if (name.trim().isEmpty) return "?";
    List<String> parts = name.trim().split(" ");
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return parts[0][0].toUpperCase() + parts[1][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF121212),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFFD32F2F),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Text(
                    getInitials(username),
                    style: GoogleFonts.albertSans(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  username,
                  style: GoogleFonts.albertSans(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  style: GoogleFonts.albertSans(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          // Dashboard
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.white),
            title: Text("Dashboard",
                style: GoogleFonts.albertSans(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
              );
            },
          ),

          // Users
          ListTile(
            leading: const Icon(Icons.group, color: Colors.white),
            title: Text("Users",
                style: GoogleFonts.albertSans(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const UsersScreen()),
              );
            },
          ),

          // Reports
          ListTile(
            leading: const Icon(Icons.report, color: Colors.white),
            title: Text("Reports",
                style: GoogleFonts.albertSans(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdminReportScreen()),
              );
            },
          ),

          const Divider(color: Colors.white24),

          // Settings
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white),
            title: Text("Settings",
                style: GoogleFonts.albertSans(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
              );
            },
          ),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white),
            title: Text("Logout",
                style: GoogleFonts.albertSans(color: Colors.white)),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear(); // clear session
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}
