import 'dart:convert';
import 'package:crowdguard/screens/admin/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/loading_button.dart';
import 'admin/admin_panel.dart';
import 'home_screen.dart';

class CrowdGuardLoginScreen extends StatefulWidget {
  const CrowdGuardLoginScreen({super.key});

  @override
  State<CrowdGuardLoginScreen> createState() => _CrowdGuardLoginScreenState();
}

class _CrowdGuardLoginScreenState extends State<CrowdGuardLoginScreen> {
  bool _obscurePassword = true;
  bool _isLoading = false;
  String _selectedRole = "user";
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final String apiUrl = "http://172.168.1.120:3000/login";

  // Function to handle login
  // Future<void> _login() async {
  //   if (!_formKey.currentState!.validate()) return;
  //
  //   setState(() => _isLoading = true);
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse(apiUrl),
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode({
  //         "email": _emailController.text.trim(),
  //         "password": _passwordController.text.trim(),
  //         "role": _selectedRole,
  //       }),
  //     );
  //
  //     // Debug: print response
  //     print("Response status: ${response.statusCode}");
  //     print("Response body: ${response.body}");
  //
  //     final data = jsonDecode(response.body);
  //
  //     if (response.statusCode == 200 && data["token"] != null) {
  //       // Store JWT token
  //       final prefs = await SharedPreferences.getInstance();
  //       await prefs.setString("jwt_token", data["token"]);
  //       await prefs.setString("user_role", data["user"]["role"]);
  //
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("Welcome back, ${data["user"]["username"]}!")),
  //       );
  //
  //       // Navigate based on role
  //       if (data["user"]["role"] == "admin") {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
  //         );
  //       } else {
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => const HomeScreen()),
  //         );
  //       }
  //     } else {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(data["message"] ?? "Login failed")),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: $e")),
  //     );
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": _emailController.text.trim(),
          "password": _passwordController.text.trim(),
          "role": _selectedRole,
        }),
      );

      // Debug: print response
      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["token"] != null) {
        // Store JWT token and user info
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("jwt_token", data["token"]);
        await prefs.setString("user_role", data["user"]["role"]);
        await prefs.setString("username", data["user"]["username"]); // <-- added
        await prefs.setString("email", data["user"]["email"]);       // <-- added

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Welcome back, ${data["user"]["username"]}!")),
        );

        // Navigate based on role
        if (data["user"]["role"] == "admin") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AdminPanelScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Login failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 80),
                  Text(
                    "CrowdGuard",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.albertSans(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Stay informed. Stay safe.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.albertSans(
                      fontSize: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Email
                  TextFormField(
                    controller: _emailController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$')
                          .hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[900],
                      hintText: "Email",
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.email, color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: Colors.white),
                    validator: (value) =>
                    value == null || value.isEmpty ? "Enter password" : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[900],
                      hintText: "Password",
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Role dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    dropdownColor: Colors.grey[900],
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[900],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "user",
                        child: Text("User", style: TextStyle(color: Colors.white)),
                      ),
                      DropdownMenuItem(
                        value: "admin",
                        child: Text("Admin", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedRole = value!);
                    },
                  ),
                  const SizedBox(height: 24),
                  // Login button
                  LoadingButton(
                    isLoading: _isLoading,
                    text: "Login",
                    onPressed: _login,
                  ),
                  const SizedBox(height: 16),
                  // Forgot password
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                      );
                    },
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: Colors.redAccent, fontSize: 14),
                    ),
                  ),
                  // TextButton(
                  //   onPressed: () {},
                  //   child: const Text(
                  //     "Forgot Password?",
                  //     style: TextStyle(color: Colors.redAccent, fontSize: 14),
                  //   ),
                  // ),
                  const SizedBox(height: 16),
                  // Register link
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: Text(
                        "New here? Create an account",
                        style: GoogleFonts.albertSans(
                          color: const Color(0xFFD32F2F),
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
