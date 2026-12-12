import 'package:depi_final_project/auth/screens/verify_screen.dart';
import 'package:depi_final_project/ui/home_screen/home_navigator.dart';
import 'package:depi_final_project/ui/intro/onboarding_screen/onboarding_screen.dart';
import 'package:depi_final_project/ui/intro/select_language/language_screen.dart';
import 'package:depi_final_project/ui/intro/splash_screen/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_cubit/auth_cubit.dart';
import 'auth/screens/forget_password_screen.dart';
import 'auth/screens/login_screen.dart';
import 'auth/screens/signup_screen.dart';
import 'core/routes/app_routes.dart';
import 'data/learning/learning_language_cubit.dart';
import 'data/progress/progress_store.dart';
import 'data/saved_words.dart';
import 'ui/home_screen/taps/vault_tap/data/word_progress.dart';
import 'auth/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SavedWords.load();
  await ProgressStore.load();
  await WordProgressStore.load();

  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
    );
  } catch (e) {
    debugPrint('App Check activation failed: $e');
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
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
        key: ValueKey(context.locale.languageCode),
        onGenerateTitle: (_) => 'appName'.tr(),
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.HomeNavigator.name,
        routes: {
          AppRoutes.SplashScreen.name: (context) => SplashScreen(),
          AppRoutes.OnBoardingScreen.name: (context) => OnBoardingScreen(),
          AppRoutes.LoginScreen.name: (context) => LoginScreen(),
          AppRoutes.SignupScreen.name: (context) => SignupScreen(),
          AppRoutes.ForgetPasswordScreen.name: (context) => ForgetPasswordScreen(),
          AppRoutes.VerifyScreen.name: (context) => VerifyScreen(),
          AppRoutes.LanguageScreen.name: (context) => LanguageScreen(),
          AppRoutes.HomeNavigator.name: (context) => HomeNavigator(),
        },
      ),
    );
  }
}