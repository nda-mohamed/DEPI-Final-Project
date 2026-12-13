import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/learning/learning_language_cubit.dart';
import '../ui/intro/select_language/language_model.dart';
import '../ui/intro/select_language/language_screen.dart';
import 'auth_cubit/auth_cubit.dart';
import 'screens/verify_screen.dart';


/// Where the auth screens go next:
///   Sign up  -> Verify -> Choose a language -> Home
///   Log in   -> Choose a language -> Home (or Verify first, if not verified)

/// Opens the language screen (then Home) and removes every auth screen
/// behind it, so the back button can't return to Login / Verify.
void goToLanguage(BuildContext context) {
  final navigator = Navigator.of(context);
  final current = context.read<LearningLanguageCubit>().state;
  // After logging in or signing up, the learner picks the language first.
  // A language chosen before is already selected, so Continue is one tap.
  LearningLanguageCubit.hasChosen().then((chosen) {
    Language? selected;
    if (chosen) {
      for (final l in allLanguages) {
        if (l.code.toLowerCase() == current) selected = l;
      }
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LanguageScreen(initialSelected: selected),
      ),
      (route) => false,
    );
  });
}

/// Opens the Verify screen with its OWN AuthCubit.
///
/// It must not borrow the current screen's cubit: Sign up is replaced by
/// Verify, and when Sign up closes its BlocProvider closes that cubit, so
/// Verify could no longer emit (Continue would silently do nothing).
/// Verify only needs FirebaseAuth.instance.currentUser, so a new cubit is fine.
void goToVerify(BuildContext context, {bool replace = false}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) => AuthCubit(),
      child: VerifyScreen(),
    ),
  );
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}
