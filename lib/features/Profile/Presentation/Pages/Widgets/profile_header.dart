import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String userName;
  final String email;
  final VoidCallback? onEditName;

  const ProfileHeader({
    super.key,
    required this.userName,
    required this.email,
    this.onEditName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF191C1E),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF3E4947),
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),
          if (onEditName != null)
            IconButton(
              onPressed: onEditName,
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: Color(0xFF0F766E),
              ),
            ),
        ],
      ),
    );
  }
}