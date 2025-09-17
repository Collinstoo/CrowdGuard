import 'package:flutter/material.dart';
import 'admin_drawer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int totalUsers = 0;
  int totalReports = 0;
  int totalHazards = 0;

  @override
  void initState() {
    super.initState();
    fetchStats();
  }

  Future<void> fetchStats() async {
    // Example endpoints (replace with your actual)
    final usersResponse = await http.get(Uri.parse("http://localhost:3000/admin/users"));
    final reportsResponse = await http.get(Uri.parse("http://localhost:3000/reports"));
    final hazardsResponse = await http.get(Uri.parse("http://localhost:3000/admin/hazards")); // Create this endpoint

    if (usersResponse.statusCode == 200 && reportsResponse.statusCode == 200 && hazardsResponse.statusCode == 200) {
      setState(() {
        totalUsers = (jsonDecode(usersResponse.body)["users"] as List).length;
        totalReports = (jsonDecode(reportsResponse.body)["reports"] as List).length;
        totalHazards = (jsonDecode(hazardsResponse.body)["hazards"] as List).length;
      });
    }
  }

  Widget statCard(String title, int count, Color color) {
    return Card(
      color: color,
      child: Container(
        padding: const EdgeInsets.all(20),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 8),
            Text(count.toString(), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(title: const Text("Dashboard")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            statCard("Total Users", totalUsers, Colors.blueAccent),
            const SizedBox(height: 16),
            statCard("Total Reports", totalReports, Colors.orangeAccent),
            const SizedBox(height: 16),
            statCard("Total Hazards", totalHazards, Colors.redAccent),
          ],
        ),
      ),
    );
  }
}
