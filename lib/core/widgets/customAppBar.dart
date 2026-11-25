
import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final String title;
  final IconData? icon;
  final VoidCallback? ontap;

  const CustomAppBar({
    required this.title,
    this.icon,
    this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: icon != null ? IconButton(icon : Icon(icon),
          onPressed: ontap) : null,

      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),

      backgroundColor: const Color(0xCCF8F9FB),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
