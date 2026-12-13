import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_color/app_color.dart';
import '../../core/app_images/app_images.dart';
import '../widgets/custom_button.dart';
import '../widgets/header_auth.dart';
import '../auth_cubit/auth_cubit.dart';
import '../auth_cubit/auth_state.dart';
import '../auth_navigation.dart';
import 'login_screen.dart';

class VerifyScreen extends StatelessWidget {
  VerifyScreen({super.key});

  final String userEmail =
      FirebaseAuth.instance.currentUser?.email ?? 'authYourEmail'.tr();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        backgroundColor: AppColor.background,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
              color: AppColor.primary,
              // Coming from Sign up there is no screen behind Verify:
              // go to Login instead of leaving an empty screen.
              onPressed: () {
                final navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.pop();
                } else {
                  navigator.pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              },
            ),
          ),
        ),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (BuildContext context, state) {
          if (state is EmailSuccessVerification) {
            goToLanguage(context);
          }
          if (state is ResendEmailSuccessVerification) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.green,
                content: Text('authVerificationResent'.tr()),
              ),
            );
          }
          if (state is EmailFailureVerification) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(backgroundColor: Colors.red, content: Text(state.msg)),
            );
          }
        },
        builder: (BuildContext context, state) {
          final cubit = BlocProvider.of<AuthCubit>(context);
          final loadingState = state is EmailLoadingVerification;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 15,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeaderAuth(
                  image: AppImages.check,
                  title: 'authCheckInbox'.tr(),
                  subTitle: 'authCodeSentTo'.tr(),
                ),

                Text(
                  '$userEmail',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: AppColor.gray1,
                    decoration: TextDecoration.underline,
                  ),
                ),

                SizedBox(height: 20),

                CustomButton(
                  text: loadingState ? 'authChecking'.tr() : 'authVerifiedContinue'.tr(),
                  onPressed: () {
                    if (!loadingState) cubit.checkEmailVerified();
                  },
                ),

                TextButton(
                  onPressed: loadingState ? null : cubit.resendVerificationEmail,
                  child: Text(
                    'authResendVerification'.tr(),
                    style: TextStyle(
                      color: AppColor.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
