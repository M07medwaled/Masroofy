
import 'package:flutter/material.dart';

class CustomWalletHeader extends StatelessWidget {
  String MainText;
  String HinText;

  CustomWalletHeader({required this.MainText, required this.HinText});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        // Green Circle + Wallet Icon
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color:  Color(0xFF0F766E),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:  Color(0x0C000000),
                blurRadius: 2,
                offset:  Offset(0, 1),
              ),
            ],
          ),
          child:  Center(
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),

         SizedBox(height: 16),

        // Main Title
         Text(
          MainText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF191C1E),
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 1.33,
            letterSpacing: -0.36,
          ),
        ),

        const SizedBox(height: 4),

        // Hinttitle

         Text(
          HinText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF3E4947),
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.43,
          ),
        ),
      ],
    );
  }
}
