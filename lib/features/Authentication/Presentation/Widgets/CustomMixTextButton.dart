import 'package:flutter/material.dart';

class CustomMixTextButton extends StatelessWidget {
  String mainText;
  String buttonText;
  VoidCallback? ontap;

  CustomMixTextButton({
    required this.mainText,
    required this.buttonText,
    this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          mainText,
          style:  TextStyle(
            color: Color(0xFF3E4947),
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w400,
          ),
        ),

         SizedBox(width: 4),

        TextButton(
          onPressed: ontap,
          child: Text(
            buttonText,
            style:  TextStyle(
              color: Color(0xFF0F766E),
              fontSize: 14,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}