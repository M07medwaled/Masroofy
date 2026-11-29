
import 'package:flutter/material.dart';

class TransactionFilterButton extends StatelessWidget {
  final VoidCallback onPressed;

  const TransactionFilterButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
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
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(
          Icons.tune,
          color: Color(0xFF00504A),
        ),
      ),
    );
  }
}
