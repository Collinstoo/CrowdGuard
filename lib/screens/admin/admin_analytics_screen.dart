import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  int totalUsers = 0;
  int totalReports = 0;
  List users = [];
  List reports = [];
  String authToken = "";
  bool isLoading = true;
  String errorMessage = "";
  final String baseUrl = "http://192.168.1.2:3000";

  @override
  void initState() {
    super.initState();
    _loadAuthToken();
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString('jwt_token') ?? '';
    fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      // Fetch Users
      final usersResponse = await http.get(
        Uri.parse("$baseUrl/admin/users"),
        headers: {"Authorization": "Bearer $authToken"},
      );

      // Fetch Reports
      final reportsResponse = await http.get(
        Uri.parse("$baseUrl/reports"),
        headers: {"Authorization": "Bearer $authToken"},
      );

      if (usersResponse.statusCode == 200 && reportsResponse.statusCode == 200) {
        final usersData = jsonDecode(usersResponse.body);
        final reportsData = jsonDecode(reportsResponse.body);

        setState(() {
          users = usersData['users'];
          reports = reportsData['reports'];
          totalUsers = users.length;
          totalReports = reports.length;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Failed to fetch analytics.";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
        isLoading = false;
      });
    }
  }

  Map<String, int> _groupUsersByRole() {
    final Map<String, int> roleCounts = {};
    for (var user in users) {
      final role = user['role'] ?? 'Unknown';
      roleCounts[role] = (roleCounts[role] ?? 0) + 1;
    }
    return roleCounts;
  }

  Map<String, int> _groupReportsByType() {
    final Map<String, int> typeCounts = {};
    for (var report in reports) {
      final type = report['disaster_type'] ?? 'Unknown';
      typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    }
    return typeCounts;
  }

  List<PieChartSectionData> _generateUserPieChartData() {
    final roleCounts = _groupUsersByRole();
    final colors = [Colors.redAccent, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent];
    int i = 0;

    return roleCounts.entries.map((entry) {
      final section = PieChartSectionData(
        color: colors[i % colors.length],
        value: entry.value.toDouble(),
        title: '${entry.key}\n${entry.value}',
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      );
      i++;
      return section;
    }).toList();
  }

  List<BarChartGroupData> _generateReportBarChartData() {
    final typeCounts = _groupReportsByType();
    int x = 0;

    return typeCounts.entries.map((entry) {
      final bar = BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: entry.value.toDouble(),
            color: Colors.blueAccent,
            width: 18,
            borderRadius: BorderRadius.circular(4),
          )
        ],
        showingTooltipIndicators: [0],
      );
      x++;
      return bar;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Admin Analytics", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.redAccent))
          : errorMessage.isNotEmpty
          ? Center(child: Text(errorMessage, style: const TextStyle(color: Colors.redAccent)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Summary Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryCard("Total Users", totalUsers, Colors.redAccent),
                _buildSummaryCard("Total Reports", totalReports, Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 24),
            // Users Pie Chart
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: _generateUserPieChartData(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Reports Bar Chart
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
              ),
              height: 250,
              child: BarChart(
                BarChartData(
                  barGroups: _generateReportBarChartData(),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (val, meta) {
                      return Text(val.toInt().toString(), style: const TextStyle(color: Colors.white, fontSize: 12));
                    })),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, meta) {
                      final typeCounts = _groupReportsByType();
                      if (val.toInt() < typeCounts.length) {
                        return Text(typeCounts.keys.elementAt(val.toInt()), style: const TextStyle(color: Colors.white, fontSize: 12));
                      }
                      return const Text("");
                    })),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, int value, Color color) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.45,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 16)),
          const SizedBox(height: 8),
          Text("$value", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
