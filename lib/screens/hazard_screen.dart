import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HazardsScreen extends StatefulWidget {
  const HazardsScreen({super.key});

  @override
  State<HazardsScreen> createState() => _HazardsScreenState();
}

class _HazardsScreenState extends State<HazardsScreen> {
  List<dynamic> _reports = [];
  String apiUrl = "http://172.168.1.120:3000/reports"; // only update this
  late String baseUrl; // derived from apiUrl
  String authToken = "";
  String _selectedFilter = "All";
  String _searchQuery = "";

  final List<String> disasterTypes = ["All", "Flood", "Fire", "Accident", "Earthquake", "Other"];

  @override
  void initState() {
    super.initState();
    baseUrl = apiUrl.replaceAll('/reports', ''); // e.g. http://192.168.1.2:3000
    _loadAuthToken();
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString('jwt_token') ?? '';
    await _fetchReports();
  }

  Future<void> _fetchReports() async {
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        setState(() {
          _reports = json.decode(response.body)['reports'];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load reports: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching reports: $e")),
      );
    }
  }

  Future<void> _voteReport(int reportId, String voteType) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl/$reportId/vote"),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/json'
        },
        body: json.encode({'vote_type': voteType}),
      );

      if (response.statusCode == 200) {
        await _fetchReports(); // refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to vote: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error voting: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> filteredReports = _reports.where((report) {
      final matchesFilter = _selectedFilter == "All" || report['disaster_type'] == _selectedFilter;
      final matchesSearch = report['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          report['description'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          report['username'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 0, 0),
              child: Text(
                "Active Hazards",
                style: GoogleFonts.albertSans(
                    fontSize: 20, fontWeight: FontWeight.normal, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),

            // Search bar
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[900],
                hintText: "Search reports...",
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 12),

            // Filter dropdown
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                DropdownButton<String>(
                  value: _selectedFilter,
                  dropdownColor: Colors.grey[900],
                  style: const TextStyle(color: Colors.white),
                  items: disasterTypes
                      .map((type) => DropdownMenuItem<String>(
                    value: type,
                    child: Text(type, style: const TextStyle(color: Colors.white)),
                  ))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedFilter = value!),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Reports list
            Expanded(
              child: filteredReports.isEmpty
                  ? Center(
                child: Text(
                  "No reports found",
                  style: GoogleFonts.albertSans(color: Colors.grey[400]),
                ),
              )
                  : RefreshIndicator(
                onRefresh: _fetchReports,
                child: ListView.separated(
                  itemCount: filteredReports.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final report = filteredReports[index];
                    return Card(
                      color: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // User & type
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  report['username'] ?? "Anonymous",
                                  style: GoogleFonts.albertSans(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    report['disaster_type'] ?? "Other",
                                    style: GoogleFonts.albertSans(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Title
                            Text(
                              report['title'] ?? "No Title",
                              style: GoogleFonts.albertSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                            const SizedBox(height: 4),

                            // Description
                            Text(
                              report['description'] ?? "",
                              style: GoogleFonts.albertSans(color: Colors.grey[400]),
                            ),
                            const SizedBox(height: 8),

                            // Photo
                            if (report['photo_url'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    "$baseUrl${report['photo_url']}",
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),

                            // Location & Votes
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Location: ${report['latitude']}, ${report['longitude']}",
                                  style: GoogleFonts.albertSans(
                                      color: Colors.grey[400], fontSize: 12),
                                ),
                                Row(
                                  children: [
                                    // Upvote
                                    IconButton(
                                        onPressed: () => _voteReport(report['id'], 'up'),
                                        icon: const Icon(Icons.arrow_circle_up,
                                            color: Colors.greenAccent)),
                                    Text(report['upvotes']?.toString() ?? "0",
                                        style: GoogleFonts.albertSans(color: Colors.white)),
                                    const SizedBox(width: 12),
                                    // Downvote
                                    IconButton(
                                        onPressed: () => _voteReport(report['id'], 'down'),
                                        icon: const Icon(Icons.arrow_circle_down,
                                            color: Colors.redAccent)),
                                    Text(report['downvotes']?.toString() ?? "0",
                                        style: GoogleFonts.albertSans(color: Colors.white)),
                                  ],
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
