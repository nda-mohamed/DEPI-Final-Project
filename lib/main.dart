import 'package:depi_final_project/auth/screens/verify_screen/verify_screen.dart';
import 'package:depi_final_project/ui/home_screen/home_navigator.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/profile_tap.dart';
import 'package:depi_final_project/ui/intro/onboarding_screen/onboarding_screen.dart';
import 'package:depi_final_project/ui/intro/select_language/language_screen.dart';
import 'package:depi_final_project/ui/intro/splash_screen/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_cubit/auth_cubit.dart';
import 'auth/screens/forget_password_screen/forget_password_screen.dart';
import 'auth/screens/login_screen/login_screen.dart';
import 'auth/screens/signup_screen/signup_screen.dart';
import 'core/routes/app_routes.dart';
import 'data/learning/language_repository.dart';
import 'data/learning/learning_language_cubit.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final repo = DataRepository('en');
  debugPrint('Scenarios: ${(await repo.scenarios()).length}');
  debugPrint('Words: ${(await repo.dictionary()).length}');
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: Locale('en'),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => LearningLanguageCubit()..load()),
      ],
      child: MaterialApp(
        title: 'AI_Longo',
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        //home: LanguageScreen(),
        initialRoute: AppRoutes.SplashScreen.name,
        routes: {
          AppRoutes.SplashScreen.name: (context) =>  SplashScreen(),
          AppRoutes.OnBoardingScreen.name: (context) =>  OnBoardingScreen(),
          AppRoutes.LoginScreen.name: (context) =>  LoginScreen(),
          AppRoutes.SignupScreen.name: (context) =>  SignupScreen(),
          AppRoutes.ForgetPasswordScreen.name: (context) =>  ForgetPasswordScreen(),
          AppRoutes.VerifyScreen.name: (context) =>  VerifyScreen(),
          AppRoutes.VerifyScreen.name: (context) =>  LanguageScreen(),
          AppRoutes.HomeNavigator.name: (context) =>  HomeNavigator(),
        }
      ),
    );
  }
}
