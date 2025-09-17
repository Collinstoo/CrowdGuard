import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminReportScreen extends StatefulWidget {
  const AdminReportScreen({super.key});

  @override
  State<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends State<AdminReportScreen> {
  List reports = [];
  List filteredReports = [];
  bool isLoading = true;
  String errorMessage = "";
  final TextEditingController _searchController = TextEditingController();
  String authToken = "";
  final String baseUrl = "http://172.168.1.120:3000";

  @override
  void initState() {
    super.initState();
    _loadAuthToken();
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => authToken = prefs.getString('jwt_token') ?? '');
    fetchReports();
  }

  Future<void> fetchReports() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/reports"),
        headers: {"Authorization": "Bearer $authToken"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          reports = data["reports"];
          filteredReports = reports;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Failed to load reports: ${response.body}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching reports: $e";
        isLoading = false;
      });
    }
  }

  Future<void> approveReport(String id, bool approved) async {
    final response = await http.put(
      Uri.parse("$baseUrl/admin/reports/$id/approve"),
      headers: {
        "Authorization": "Bearer $authToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"approved": approved}),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(approved ? "Report approved" : "Report disapproved")),
      );
      fetchReports();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update: ${response.body}")),
      );
    }
  }

  void filterReports(String query) {
    setState(() {
      filteredReports = reports.where((report) {
        final email = (report['email'] ?? '').toString().toLowerCase();
        final type = (report['disaster_type'] ?? '').toString().toLowerCase();
        return email.contains(query.toLowerCase()) || type.contains(query.toLowerCase());
      }).toList();
    });
  }

  Widget buildReportCard(Map report) {
    final reportId = report['id'].toString();
    final photoUrl = report['photo_url'] != null && report['photo_url'].isNotEmpty
        ? "$baseUrl${report['photo_url']}"
        : null;

    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report['title'] ?? "Untitled",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 6),
            if (photoUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  photoUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 150,
                    color: Colors.grey[900],
                    child: const Center(
                      child: Icon(Icons.broken_image, color: Colors.white54),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              "Description: ${report['description'] ?? 'N/A'}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "Disaster Type: ${report['disaster_type'] ?? 'Unknown'}",
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              "Reported by: ${report['username'] ?? 'Unknown'} (${report['email'] ?? 'No Email'})",
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              "Location: ${report['latitude'] ?? '-'}, ${report['longitude'] ?? '-'}",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.arrow_circle_up, color: Colors.greenAccent),
                    const SizedBox(width: 4),
                    Text("${report['upvotes'] ?? 0}",
                        style: const TextStyle(color: Colors.greenAccent)),
                    const SizedBox(width: 12),
                    const Icon(Icons.arrow_circle_down, color: Colors.redAccent),
                    const SizedBox(width: 4),
                    Text("${report['downvotes'] ?? 0}",
                        style: const TextStyle(color: Colors.redAccent)),
                  ],
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => approveReport(reportId, true),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Approve"),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => approveReport(reportId, false),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Disapprove"),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: const Color(0xFF121212),
        title: const Text("Admin Reports", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by email or disaster type',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: filterReports,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(
                child: CircularProgressIndicator(color: Colors.redAccent))
                : errorMessage.isNotEmpty
                ? Center(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            )
                : filteredReports.isEmpty
                ? const Center(
              child: Text(
                "No reports found",
                style: TextStyle(color: Colors.white),
              ),
            )
                : RefreshIndicator(
              onRefresh: fetchReports,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 12, bottom: 12),
                itemCount: filteredReports.length,
                itemBuilder: (context, index) =>
                    buildReportCard(filteredReports[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
