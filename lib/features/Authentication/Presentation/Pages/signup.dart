import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';
import '../../../../core/widgets/customAppBar.dart';
import '../../../Home/Presentation/Pages/home_view.dart';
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
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _balance = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;

    if (name.isEmpty) {
      showAppMessage(context, 'Enter your full name');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      showAppMessage(context, 'Enter a valid email');
      return;
    }
    if (password.length < 6) {
      showAppMessage(context, 'Password must be at least 6 characters');
      return;
    }
    if (password != _confirm.text) {
      showAppMessage(context, 'Passwords do not match');
      return;
    }

    final balanceText = _balance.text.trim().replaceAll(',', '');
    final balance = balanceText.isEmpty ? 0.0 : double.tryParse(balanceText);
    if (balance == null || balance < 0) {
      showAppMessage(context, 'Enter a valid initial balance');
      return;
    }

    setState(() => _loading = true);
    try {
      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'initial_balance': balance},
      );
      if (!mounted) return;

      if (res.session != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeView(recentTransactions: []),
          ),
          (_) => false,
        );
      } else {
        setState(() => _loading = false);
        showAppMessage(
          context,
          'Account created. Check your email to confirm it, then log in.',
          isError: false,
        );
      }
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
        title: 'Sign Up',
        icon: Icons.arrow_back_ios,
        ontap: () {
          Navigator.pop(context);
        },
      ),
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
                        controller: _name,
                      ),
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
                      Customtextfield(
                        title: 'Confirm Password',
                        hint: 'Confirm your password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _confirm,
                      ),
                      Customtextfield(
                        title: 'Initial balance (EGP)',
                        hint: '0',
                        icon: Icons.account_balance_wallet_outlined,
                        controller: _balance,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                      ),
                      SizedBox(height: 2),
                      CustomButton(
                        text: _loading ? 'Please wait...' : 'Sign Up',
                        ontap: _loading ? null : _submit,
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
                      MaterialPageRoute(builder: (context) => Login()),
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