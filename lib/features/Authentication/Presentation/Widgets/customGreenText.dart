import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class  Customgreentext  extends StatelessWidget{
  String text;
  VoidCallback?  ontap;

  Customgreentext({required this.text,this.ontap});
  @override
  Widget build(BuildContext context) {
    return
        TextButton(onPressed: ontap ,
            child: Text(text,style: TextStyle(color: Colors.green)));
  }

}


