import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final String baseReportsUrl = "http://172.168.1.120:3000/my-reports";
  String authToken = "";
  List<Map<String, dynamic>> reports = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTokenAndFetch();
  }

  Future<void> _loadTokenAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString('jwt_token') ?? '';
    await _fetchMyReports();
  }

  Future<void> _fetchMyReports() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse("$baseReportsUrl"),
        headers: {"Authorization": "Bearer $authToken"},
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);

        // Accept either `{reports: [...]}` or `[...]`
        final List data = body is Map && body['reports'] is List ? body['reports'] : (body as List);

        setState(() => reports = data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList());
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch reports (${res.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching reports: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _deleteReport(dynamic id) async {
    try {
      final res = await http.delete(
        Uri.parse("$baseReportsUrl/$id"),
        headers: {"Authorization": "Bearer $authToken"},
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (!mounted) return;
        setState(() => reports.removeWhere((r) => (r['id'] ?? r['_id']) == id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Report deleted successfully")),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete report (${res.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting report: $e")),
      );
    }
  }

  Future<void> _showEditDialog(Map<String, dynamic> report) async {
    final id = report['id'] ?? report['_id'];
    final titleController = TextEditingController(text: report['title'] ?? '');
    final descriptionController = TextEditingController(text: report['description'] ?? '');
    final typeController = TextEditingController(text: report['disaster_type'] ?? '');
    final latController = TextEditingController(text: "${report['latitude'] ?? ''}");
    final lngController = TextEditingController(text: "${report['longitude'] ?? ''}");

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text("Edit Report", style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _dialogTextField("Title", titleController),
                const SizedBox(height: 12),
                _dialogTextField("Description", descriptionController, maxLines: 3),
                const SizedBox(height: 12),
                _dialogTextField("Disaster Type", typeController),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _dialogTextField("Latitude", latController)),
                    const SizedBox(width: 8),
                    Expanded(child: _dialogTextField("Longitude", lngController)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(dialogCtx).pop();
                await _updateReport(
                  id: id.toString(),
                  title: titleController.text,
                  description: descriptionController.text,
                  type: typeController.text,
                  lat: latController.text,
                  lng: lngController.text,
                );
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateReport({
    required String id,
    required String title,
    required String description,
    required String type,
    required String lat,
    required String lng,
  }) async {
    try {
      final body = jsonEncode({
        "title": title,
        "description": description,
        "disaster_type": type,
        "latitude": lat,
        "longitude": lng,
      });

      final res = await http.put(
        Uri.parse("$baseReportsUrl/$id"),
        headers: {
          "Authorization": "Bearer $authToken",
          "Content-Type": "application/json",
        },
        body: body,
      );

      if (res.statusCode >= 200 && res.statusCode < 300) {
        await _fetchMyReports(); // refresh
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Report updated successfully")),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update report (${res.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating report: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.albertSans(color: Colors.white, fontWeight: FontWeight.bold);
    final subStyle = GoogleFonts.albertSans(color: Colors.grey[400]);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Center(
          child: const Text("My Reports",
          style:TextStyle(
            color: Colors.white,
            fontSize: 20,
          ) ,
          ),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _fetchMyReports,
            icon: const Icon(Icons.refresh),
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : reports.isEmpty
          ? const Center(child: Text("No reports found", style: TextStyle(color: Colors.white)))
          : ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: reports.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, idx) {
          final r = reports[idx];
          final id = r['id'] ?? r['_id'];
          return Card(
            color: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              title: Text(r['title'] ?? 'Untitled', style: titleStyle),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((r['description'] ?? '').toString().isNotEmpty)
                    Text(r['description'], style: subStyle),
                  Text("Type: ${r['disaster_type'] ?? 'N/A'}", style: subStyle),
                  Text("Location: ${r['latitude'] ?? '—'}, ${r['longitude'] ?? '—'}", style: subStyle),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => _showEditDialog(r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: const Text("Delete report?"),
                          content: const Text("This action cannot be undone."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(dCtx).pop(false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(dCtx).pop(true),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await _deleteReport(id);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dialogTextField(String hint, TextEditingController controller, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
