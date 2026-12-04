import 'package:family_financial/features/Authentication/Presentation/Pages/signup.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';
import '../../../../core/widgets/customAppBar.dart';
import '../../../Home/Presentation/Pages/home_view.dart';
import '../Widgets/CustomMixTextButton.dart';
import '../Widgets/customButton.dart';
import '../Widgets/customFormFields.dart';
import '../Widgets/customGreenText.dart';
import '../Widgets/customWallet.dart';
import '../Widgets/customTextfield.dart';
import 'forgotpassword.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      showAppMessage(context, 'Enter your email and password');
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeView(recentTransactions: []),
        ),
        (_) => false,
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
      appBar: CustomAppBar(title: 'login'),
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
                  MainText: 'Welcome back',
                  HinText: 'Sign in to Masroofy',
                ),
                SizedBox(height: 15),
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
                      Customtextfield(
                        title: 'Password',
                        hint: 'Enter your password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _password,
                      ),
                      SizedBox(height: 2),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Customgreentext(
                          text: 'Forgot Password?',
                          ontap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgotPassword(),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 2),
                      CustomButton(
                        text: _loading ? 'Please wait...' : 'log in',
                        ontap: _loading ? null : _submit,
                      ),
                      SizedBox(height: 2),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                CustomMixTextButton(
                  mainText: 'Dont have an account?',
                  buttonText: 'Sign Up',
                  ontap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Signup()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}