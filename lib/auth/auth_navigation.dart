import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../ui/home_screen/home_navigator.dart';
import 'auth_cubit/auth_cubit.dart';
import 'screens/verify_screen.dart';


/// Where the auth screens go next:
///   Sign up  -> Verify -> Home
///   Log in   -> Home (email verified) or Verify -> Home (not verified yet)

/// Opens the Home screen and removes every auth screen behind it,
/// so the back button can't return to Login / Verify.
void goToHome(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomeNavigator()),
    (route) => false,
  );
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
