
import 'package:flutter/material.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../Widgets/CustomMixTextButton.dart';
import '../Widgets/customButton.dart';
import '../Widgets/customFormFields.dart';
import '../Widgets/customWallet.dart';
import '../Widgets/customTextfield.dart';
import 'login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Sign Up',
        icon: Icons.arrow_back_ios,
        ontap: (){
        Navigator.pop(context);
        print("Back");
        },),

      backgroundColor: const Color(0xFFF2F4F6),

      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                SizedBox(height: 10),

                CustomWalletHeader(
                  MainText: 'Create your account',
                  HinText: 'Start tracking your expenses with Masroofy',
                ),

                SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),

                  child: CustomFormFields(
                    fields: [

                      Customtextfield(
                        title: 'Full Name',
                        hint: 'Enter your full name',
                        icon: Icons.person_outline,
                      ),

                      Customtextfield(
                        title: 'Email',
                        hint: 'name@example.com',
                        icon: Icons.email_outlined,
                      ),

                      Customtextfield(
                        title: 'Password',
                        hint: 'Enter your password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                      ),

                      Customtextfield(
                        title: 'Confirm Password',
                        hint: 'Confirm your password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                      ),

                      Customtextfield(
                        title: 'inital balance',
                        hint: '0',
                        icon: Icons.account_balance_wallet_outlined,

                      ),

                      SizedBox(height: 2),

                      CustomButton(
                        text: 'Sign Up ',
                        ontap: () {
                          print('Create Account');
                        },
                      ),

                    ],
                  ),
                ),

                SizedBox(height: 20),

                CustomMixTextButton(
                  mainText: 'Already have an account?',
                  buttonText: 'Log In',
                  ontap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Login(),
                        ));
                    print("To Login");
                  },),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
