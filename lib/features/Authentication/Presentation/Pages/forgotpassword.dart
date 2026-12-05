import 'package:family_financial/features/Authentication/Presentation/Pages/resetlinksent.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';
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
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      showAppMessage(context, 'Enter a valid email');
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'io.supabase.masroofy://reset-callback/',
      );
      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResetLinkSent(email: email)),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        showAppMessage(context, authErrorMessage(e));
      }
    }
  }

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
                  HinText:
                      'Enter your email address and we will send you a link to reset your password.',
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
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 5),
                      CustomButton(
                        text: _loading ? 'Sending...' : 'Send reset link',
                        ontap: _loading ? null : _send,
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