import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeNotifications extends StatelessWidget {
  final List<Map<String, dynamic>> notifications = [
    {"title": "New Hazard Reported", "read": false},
    {"title": "Training Completed", "read": true},
    {"title": "SOS Alert", "read": false},
    {"title": "System Update Available", "read": true},
  ];

  HomeNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    final unreadNotifications =
    notifications.where((n) => n['read'] == false).toList();
    final readNotifications =
    notifications.where((n) => n['read'] == true).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: Text(
          "Notifications",
          style: GoogleFonts.albertSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Unread Section
            if (unreadNotifications.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Unread",
                  style: GoogleFonts.albertSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...unreadNotifications.map((item) => ListTile(
                leading: const Icon(Icons.mark_email_unread,
                    color: Color(0xFFD32F2F)),
                title: Text(
                  item['title'],
                  style: GoogleFonts.albertSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${item['title']} tapped")),
                  );
                },
              )),
              const Divider(color: Colors.white24, thickness: 1),
              const SizedBox(height: 16),
            ],

            // Read Section
            if (readNotifications.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Read",
                  style: GoogleFonts.albertSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...readNotifications.map((item) => ListTile(
                leading:
                const Icon(Icons.mark_email_read, color: Colors.grey),
                title: Text(
                  item['title'],
                  style: GoogleFonts.albertSans(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${item['title']} tapped")),
                  );
                },
              )),
            ],
          ],
        ),
      ),
    );
  }
}
