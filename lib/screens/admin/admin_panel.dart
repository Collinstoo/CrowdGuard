import 'package:crowdguard/screens/admin/admin_drawer.dart';
import 'package:crowdguard/screens/admin/users_screen.dart';
import 'package:crowdguard/screens/admin/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_analytics_screen.dart';
import 'admin_settings_screen.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  Widget buildDashboardCard(
      {required String title,
        required IconData icon,
        required Color color,
        required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.albertSans(
                  color: Colors.white,
                  fontSize: 18,
                  // fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildQuickActionButton(
      {required String title, required IconData icon, required VoidCallback onTap}) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20, color: Colors.white,),
        label: Text(title, style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white,)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[900],
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "Admin Panel",
          style: GoogleFonts.albertSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      drawer: const AdminDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Dashboard",
              style: GoogleFonts.albertSans(
                color: Colors.white,
                fontSize: 20,
                // fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Dashboard Cards
            Row(
              children: [
                buildDashboardCard(
                  title: "View Users",
                  icon: Icons.group,
                  color: Colors.lightBlue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const UsersScreen()),
                    );
                  },
                ),
                buildDashboardCard(
                  title: "View Reports",
                  icon: Icons.report,
                  color: Colors.redAccent,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminReportScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            Text(
              "Quick Actions",
              style: GoogleFonts.albertSans(
                color: Colors.white,
                fontSize: 18,
                // fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Quick Action Buttons
            Row(
              children: [
                buildQuickActionButton(
                  title: "Manage Users",
                  icon: Icons.group,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const UsersScreen()),
                    );
                  },
                ),
                const SizedBox(width: 8),
                buildQuickActionButton(
                  title: "Manage Reports",
                  icon: Icons.report,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminReportScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                buildQuickActionButton(
                  title: "Settings",
                  icon: Icons.settings,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminSettingsScreen()),
                    );
                  },
                ),
                const SizedBox(width: 8),
                buildQuickActionButton(
                  title: "Analytics",
                  icon: Icons.analytics,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AdminAnalyticsScreen()),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),
            Text(
              "Recent Activity",
              style: GoogleFonts.albertSans(
                color: Colors.white,
                fontSize: 18,
                // fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Placeholder for recent activity cards
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  "Recent activity will appear here",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
