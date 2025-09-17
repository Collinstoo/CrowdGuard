import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onDrawerTap;
  final VoidCallback onNotificationTap;

  const HomeTopAppBar({
    super.key,
    required this.title,
    required this.onDrawerTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF121212),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.white),
        onPressed: onDrawerTap,
      ),
      title: Text(
        title,
        style: GoogleFonts.albertSans(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications, color: Colors.white),
          onPressed: onNotificationTap,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
