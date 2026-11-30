import 'package:depi_final_project/auth/screens/verify_screen/verify_screen.dart';
import 'package:depi_final_project/ui/home_screen/home_navigator.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/profile_tap.dart';
import 'package:depi_final_project/ui/intro/onboarding_screen/onboarding_screen.dart';
import 'package:depi_final_project/ui/intro/select_language/language_screen.dart';
import 'package:depi_final_project/ui/intro/splash_screen/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_cubit/auth_cubit.dart';
import 'auth/screens/forget_password_screen/forget_password_screen.dart';
import 'auth/screens/login_screen/login_screen.dart';
import 'auth/screens/signup_screen/signup_screen.dart';
import 'core/routes/app_routes.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(),
      child: MaterialApp(
        title: 'AI_Longo',
          debugShowCheckedModeBanner: false,
          home: LanguageScreen(),
          // initialRoute: AppRoutes.SplashScreen.name,
          // routes: {
          //   AppRoutes.SplashScreen.name: (context) =>  SplashScreen(),
          //   AppRoutes.OnBoardingScreen.name: (context) =>  OnBoardingScreen(),
          //   AppRoutes.LoginScreen.name: (context) =>  LoginScreen(),
          //   AppRoutes.SignupScreen.name: (context) =>  SignupScreen(),
          //   AppRoutes.ForgetPasswordScreen.name: (context) =>  ForgetPasswordScreen(),
          //   AppRoutes.VerifyScreen.name: (context) =>  VerifyScreen(),
          //   AppRoutes.VerifyScreen.name: (context) =>  LanguageScreen(),
          //   AppRoutes.HomeNavigator.name: (context) =>  HomeNavigator(),
          // }
      ),
    );
  }
}