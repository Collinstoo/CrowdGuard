import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'my _reports_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  String? _selectedDisasterType;
  File? _selectedPhoto;
  bool _isSubmitting = false;

  // String apiUrl = "http://192.168.1.3:3000/reports";
  final String apiUrl = "http://172.168.1.120:3000/reports";
  String authToken = "";

  final List<String> disasterTypes = ["Flood", "Fire", "Accident", "Earthquake", "Other"];

  @override
  void initState() {
    super.initState();
    _loadAuthToken();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => authToken = prefs.getString('jwt_token') ?? '');
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.gallery);
    if (photo != null) setState(() => _selectedPhoto = File(photo.path));
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;

    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    if (!mounted) return;
    setState(() => _locationController.text = '${position.latitude}, ${position.longitude}');
  }

  Future<void> _submitReport() async {
    if (_titleController.text.isEmpty || _selectedDisasterType == null || _locationController.text.isEmpty) {
      ScaffoldMessenger.of(context as BuildContext).showSnackBar(
        const SnackBar(content: Text('Please fill all mandatory fields')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final uri = Uri.parse(apiUrl);
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $authToken';
      request.fields['title'] = _titleController.text;
      request.fields['disaster_type'] = _selectedDisasterType!;
      request.fields['description'] =
      _descriptionController.text.isEmpty ? 'No description' : _descriptionController.text;

      final latLng = _locationController.text.split(',');
      request.fields['latitude'] = latLng[0].trim();
      request.fields['longitude'] = latLng.length > 1 ? latLng[1].trim() : '';

      if (_selectedPhoto != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'photo',
          _selectedPhoto!.path,
          filename: basename(_selectedPhoto!.path),
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context as BuildContext).showSnackBar(
          const SnackBar(content: Text('Report submitted successfully!')),
        );
        _titleController.clear();
        _descriptionController.clear();
        _locationController.clear();
        _selectedDisasterType = null;
        setState(() => _selectedPhoto = null);
        _getCurrentLocation();
      } else {
        ScaffoldMessenger.of(context as BuildContext).showSnackBar(
          SnackBar(content: Text('Failed to submit report. Status: ${response.statusCode}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context as BuildContext).showSnackBar(
        SnackBar(content: Text('Error submitting report: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerStyle = GoogleFonts.albertSans(
      fontSize: 20, fontWeight: FontWeight.normal, color: Colors.white,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Report Incident",
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyReportsScreen()),
              );
            },
            icon: const Icon(Icons.list_alt, color: Colors.white),
            label: const Text("My Reports", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Report Incident", style: headerStyle, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Text("Mandatory",
                style: GoogleFonts.albertSans(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.white)),
            const SizedBox(height: 16),

            _buildInputField(label: "Title", controller: _titleController),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedDisasterType,
              dropdownColor: Colors.grey[900],
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none,
                ),
              ),
              hint: const Text("Select Disaster Type", style: TextStyle(color: Colors.grey)),
              items: disasterTypes.map((type) => DropdownMenuItem(
                value: type, child: Text(type, style: const TextStyle(color: Colors.white)),
              )).toList(),
              onChanged: (value) => setState(() => _selectedDisasterType = value),
            ),

            const SizedBox(height: 16),

            _buildInputField(
              label: "Location",
              controller: _locationController,
              icon: Icons.my_location,
              onTapIcon: _getCurrentLocation,
            ),

            const SizedBox(height: 32),
            Text("Optional",
                style: GoogleFonts.albertSans(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.white)),
            const SizedBox(height: 16),

            _buildInputField(
              label: "Photo Documentation",
              controller: TextEditingController(), // display only (readOnly)
              icon: Icons.add_a_photo,
              onTapIcon: _pickPhoto,
              readOnly: true,
              suffixWidget: _selectedPhoto != null
                  ? Image.file(_selectedPhoto!, width: 50, height: 50, fit: BoxFit.cover)
                  : null,
            ),

            const SizedBox(height: 16),

            _buildInputField(
              label: "Damage Assessment",
              controller: _descriptionController,
              icon: Icons.add,
            ),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReport,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                height: 20, width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : Text("Send Report",
                  style: GoogleFonts.albertSans(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    VoidCallback? onTapIcon,
    bool readOnly = false,
    Widget? suffixWidget,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[900],
        hintText: label,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: icon != null ? IconButton(icon: Icon(icon, color: Colors.grey), onPressed: onTapIcon) : null,
        suffixIcon: suffixWidget != null ? Padding(padding: const EdgeInsets.all(8.0), child: suffixWidget) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
