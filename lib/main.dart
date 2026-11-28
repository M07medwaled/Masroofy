import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'features/Authentication/Presentation/Pages/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  runApp(FamilyAss());
}

class FamilyAss extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Login()

    );
  }
}
