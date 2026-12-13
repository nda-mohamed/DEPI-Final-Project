import 'package:depi_final_project/core/app_images/app_images.dart';
import 'package:depi_final_project/auth/widgets/custom_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_color/app_color.dart';
import '../widgets/custom_button.dart';
import '../widgets/google_button.dart';
import '../widgets/header_auth.dart';
import '../widgets/password_field.dart';
import '../auth_cubit/auth_cubit.dart';
import '../auth_cubit/auth_state.dart';
import 'forget_password_screen.dart';
import 'signup_screen.dart';
import '../auth_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(),
      child: Scaffold(
        backgroundColor: AppColor.background,
        appBar: AppBar(backgroundColor: AppColor.background),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            // Email already verified: straight to Home.
            if (state is LogInSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text('authLoginSuccess'.tr()),
                ),
              );
              goToLanguage(context);
            }
            // Google accounts are already verified: no Verify screen.
            if (state is GoogleSignInSuccess) {
              goToLanguage(context);
            }
            if (state is GoogleSignInFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(backgroundColor: Colors.red, content: Text(state.msg)),
              );
            }
            if (state is LogInFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(state.msg),
                ),
              );
            }
            // Email not verified yet: Verify first, then Verify opens Home.
            if (state is EmailNotVerified) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.blue,
                  content: Text('authEmailNotVerified'.tr()),
                ),
              );
              goToVerify(context);
            }
          },
          builder: (context, state) {
            final cubit = BlocProvider.of<AuthCubit>(context);
            final loadingState = state is LogInLoading;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  spacing: 15,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeaderAuth(
                      image: AppImages.logo,
                      title: 'authWelcomeBack'.tr(),
                      subTitle: 'authStreakWaiting'.tr(namedArgs: {'days': '14'}),
                    ),
              
                    CustomField(
                      controller: cubit.emailLogInController,
                      hintText: 'authEmail'.tr(),
                      icon: Icons.email_outlined,
                    ),
              
                    PasswordField(
                      hintText: 'authPassword'.tr(),
                      controller: cubit.passwordLogInController,
                    ),
              
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Checkbox(
                                    value: rememberMe,
                                    onChanged: (value) =>
                                        setState(() => rememberMe = value!),
                                    fillColor: MaterialStateProperty.all(
                                      Colors.transparent,
                                    ),
                                    checkColor: AppColor.primary,
                                    side: const BorderSide(
                                      color: AppColor.primary,
                                      width: 3,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  'authRememberMe'.tr(),
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColor.primarytext,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => ForgetPasswordScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'authForgotPassword'.tr(),
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
              
                    CustomButton(
                      text: 'authLogin'.tr(),
                      isLoading: loadingState,
                      onPressed: () {
                        if (!loadingState) cubit.logIn();
                      },
                    ),

                    GoogleButton(
                      isLoading: state is GoogleSignInLoading,
                      onPressed: cubit.signInWithGoogle,
                    ),
              
                    SizedBox(height: 5),
              
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'authNewToApp'.tr(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColor.gray1,
                          ),
                        ),

                        SizedBox(width: 5),

                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (context) => SignupScreen()),
                            );
                          },
                          child: Text(
                            'authCreateAccount'.tr(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
