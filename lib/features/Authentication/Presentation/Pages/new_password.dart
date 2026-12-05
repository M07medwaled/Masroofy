import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';
import '../../../../core/widgets/customAppBar.dart';
import '../../../Home/Presentation/Pages/home_view.dart';
import '../Widgets/customButton.dart';
import '../Widgets/customFormFields.dart';
import '../Widgets/customWallet.dart';
import '../Widgets/customTextfield.dart';

/// Opens automatically when the user taps the reset link in the email.
class NewPassword extends StatefulWidget {
  const NewPassword({super.key});

  @override
  State<NewPassword> createState() => _NewPasswordState();
}

class _NewPasswordState extends State<NewPassword> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.length < 6) {
      showAppMessage(context, 'Password must be at least 6 characters');
      return;
    }
    if (_password.text != _confirm.text) {
      showAppMessage(context, 'Passwords do not match');
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth
          .updateUser(UserAttributes(password: _password.text));
      if (!mounted) return;
      showAppMessage(context, 'Password updated', isError: false);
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
      appBar: CustomAppBar(title: 'New Password'),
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
                  MainText: 'Create a new password',
                  HinText: 'Choose a password you have not used before.',
                ),
                SizedBox(height: 25),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: CustomFormFields(
                    fields: [
                      Customtextfield(
                        title: 'New Password',
                        hint: 'Enter your new password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _password,
                      ),
                      Customtextfield(
                        title: 'Confirm Password',
                        hint: 'Confirm your new password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _confirm,
                      ),
                      SizedBox(height: 5),
                      CustomButton(
                        text: _loading ? 'Saving...' : 'Save password',
                        ontap: _loading ? null : _save,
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