
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class CustomFormFields extends StatelessWidget {

  final List<Widget> fields;

  const CustomFormFields({
    required this.fields,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(15),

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

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // fields
        children: [
          for (int i = 0; i < fields.length; i++) ...[
            fields[i],

            if (i != fields.length - 1)
              const SizedBox(height: 16),
          ],


        ],
      ),
    );
  }
}
