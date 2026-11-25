
import 'package:family_financial/features/Authentication/Presentation/Pages/resetlinksent.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../Widgets/customButton.dart';
import '../Widgets/customFormFields.dart';
import '../Widgets/customWallet.dart';
import '../Widgets/customTextfield.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Forgot Password',
        icon: Icons.arrow_back_ios,
        ontap: () {
          Navigator.pop(context);
        },
      ),

      backgroundColor: const Color(0xFFF8F9FB),

      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12.0),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                SizedBox(height: 30),

                CustomWalletHeader(
                  MainText: 'Reset Password',
                  HinText: 'Enter your email address and we will send you a link to reset your password.',
                ),

                SizedBox(height: 25),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),

                  child: CustomFormFields(
                    fields: [

                      Customtextfield(
                        title: 'Email',
                        hint: 'name@example.com',
                        icon: Icons.email_outlined,
                      ),

                      SizedBox(height: 5),

                      CustomButton(
                        text: 'Send reset link',
                        ontap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ResetLinkSent(
                                email: 'karim.mansour@example.com',
                              ),
                            ),
                          );
                          debugPrint('Send reset link');
                        },
                      ),

                    ],
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
