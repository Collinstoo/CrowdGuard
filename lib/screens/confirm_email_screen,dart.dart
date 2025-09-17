// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../widgets/loading_button.dart';
//
// class ConfirmEmailScreen extends StatefulWidget {
//   const ConfirmEmailScreen({super.key});
//
//   @override
//   State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
// }
//
// class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
//   final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
//   final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
//   bool _isLoading = false;
//
//   Future<void> _submitCode() async {
//     setState(() {
//       _isLoading = true;
//     });
//     // Simulate network delay or API call
//     await Future.delayed(const Duration(seconds: 1));
//     setState(() {
//       _isLoading = false;
//     });
//     Navigator.popUntil(context, ModalRoute.withName('/login'));
//   }
//
//   @override
//   void dispose() {
//     for (var c in _controllers) {
//       c.dispose();
//     }
//     for (var f in _focusNodes) {
//       f.dispose();
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF121212),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 "Confirm Your Email",
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.albertSans(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 "Enter the 4-digit code sent to your email.",
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.albertSans(
//                   fontSize: 16,
//                   color: Colors.grey[400],
//                 ),
//               ),
//               const SizedBox(height: 32),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: List.generate(4, (index) {
//                   return SizedBox(
//                     width: 60,
//                     child: TextField(
//                       controller: _controllers[index],
//                       focusNode: _focusNodes[index],
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(color: Colors.white, fontSize: 24),
//                       keyboardType: TextInputType.number,
//                       maxLength: 1,
//                       decoration: InputDecoration(
//                         counterText: "",
//                         filled: true,
//                         fillColor: Colors.grey[900],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Colors.red, width: 2),
//                         ),
//                       ),
//                       onChanged: (value) {
//                         if (value.isNotEmpty && index < 3) {
//                           _focusNodes[index + 1].requestFocus();
//                         } else if (value.isEmpty && index > 0) {
//                           _focusNodes[index - 1].requestFocus();
//                         }
//                       },
//                     ),
//                   );
//                 }),
//               ),
//               const SizedBox(height: 32),
//               SizedBox(
//                 width: 200,
//                 child: LoadingButton(
//                   text: "Submit",
//                   isLoading: _isLoading,
//                   onPressed: _submitCode,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
