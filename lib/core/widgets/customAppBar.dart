import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final String title;
  final IconData? icon;
  final VoidCallback? ontap;
  final bool showDot;

  const CustomAppBar({
    required this.title,
    this.icon,
    this.ontap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: icon != null
          ? IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon),
                  if (showDot)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5484D),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: ontap,
            )
          : null,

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