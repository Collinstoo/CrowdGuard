import 'package:flutter/material.dart';
import 'admin_drawer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HazardsScreen extends StatefulWidget {
  const HazardsScreen({super.key});

  @override
  State<HazardsScreen> createState() => _HazardsScreenState();
}

class _HazardsScreenState extends State<HazardsScreen> {
  List hazards = [];
  bool isLoading = true;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHazards();
  }

  Future<void> fetchHazards() async {
    final response = await http.get(Uri.parse("http://192.168.1.2:3000/admin/hazards"));
    if (response.statusCode == 200) {
      setState(() {
        hazards = jsonDecode(response.body)["hazards"];
        isLoading = false;
      });
    }
  }

  Future<void> addHazard() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || description.isEmpty) return;

    final response = await http.post(
      Uri.parse("http://172.168.1.120:3000/admin/hazards"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );

    if (response.statusCode == 201) {
      _titleController.clear();
      _descriptionController.clear();
      fetchHazards();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hazard added successfully")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      appBar: AppBar(title: const Text("Manage Hazards")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: addHazard, child: const Text("Add Hazard")),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: hazards.length,
                itemBuilder: (context, index) {
                  final hazard = hazards[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(hazard["title"]),
                      subtitle: Text(hazard["description"]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
