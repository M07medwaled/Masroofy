
import 'package:flutter/material.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../Widgets/customButton.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';

class ResetLinkSent extends StatelessWidget {
  final String email;

  const ResetLinkSent({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),

      appBar: CustomAppBar(
        title: 'Reset Password',
        icon: Icons.arrow_back_ios,
        ontap: () {
          Navigator.pop(context);
          print('Back');
        },
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
            top: 56,
            left: 16,
            right: 16,
            bottom: 24,
          ),

          child: Column(
            children: [

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),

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
                  children: [

                    // Success Icon
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0x66D8E5E2),
                        shape: BoxShape.circle,
                      ),

                      child: Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Color(0xFFD8E5E2),
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.mark_email_read_outlined,
                            color: Color(0xFF005C55),
                            size: 40,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Reset link sent!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF191C1E),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'We have sent password reset instructions to $email. Please check your inbox.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF3E4947),
                        fontSize: 14,
                        height: 1.63,
                        fontFamily: 'Inter',
                      ),
                    ),

                    const SizedBox(height: 24),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F6),
                        borderRadius: BorderRadius.circular(8),
                      ),

                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Padding(
                            padding : EdgeInsets.symmetric(vertical: 6),
                            child: Icon(
                              Icons.info_outline,
                              color: Color(0xFF005C55),
                              size: 20,
                            ),
                          ),

                          SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              "Didn't receive the email? Check your spam folder or try again in a few minutes.",
                              style: TextStyle(
                                color: Color(0xFF3E4947),
                                fontSize: 12,
                                height: 1.5,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'Back to Login',
                ontap: () {
                  print('Back to Login');
                  Navigator.popUntil(
                    context,
                        (route) => route.isFirst,
                  );
                },
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: () {
                                    () async {
                    try {
                      await Supabase.instance.client.auth.resetPasswordForEmail(
                        email,
                        redirectTo: 'io.supabase.masroofy://reset-callback/',
                      );
                      if (context.mounted) {
                        showAppMessage(context, 'Reset link sent again',
                            isError: false);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showAppMessage(context, authErrorMessage(e));
                      }
                    }
                  }();
                },

                child: const Text(
                  'Resend email',
                  style: TextStyle(
                    color: Color(0xFF005C55),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
