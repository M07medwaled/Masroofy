import 'package:flutter/material.dart';

class Customtextfield extends StatefulWidget {
  String title;
  String hint;
  IconData? icon;
  bool isPassword;
  TextEditingController? controller;
  TextInputType? keyboardType;

  Customtextfield({
    required this.title,
    required this.hint,
    this.icon,
    this.isPassword = false,
    this.controller,
    this.keyboardType,
  });

  @override
  State<Customtextfield> createState() => _CustomtextfieldState();
}

class _CustomtextfieldState extends State<Customtextfield> {

  bool isVisible = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(widget.title),

         SizedBox(height: 4),

        TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.isPassword && !isVisible,

          decoration: InputDecoration(
            hintText: widget.hint,

            prefixIcon: widget.icon != null
                ? Icon(widget.icon)
                : null,

            suffixIcon: widget.isPassword
                ? IconButton(
              onPressed: () {
                setState(() {
                  isVisible = !isVisible;
                });
              },
              icon: Icon(
                isVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
            )
                : null,

            filled: true,
            fillColor: const Color(0xFFF2F4F6),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}