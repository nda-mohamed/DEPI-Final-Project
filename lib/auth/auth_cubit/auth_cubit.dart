import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final fireAuth = FirebaseAuth.instance;

  //////////////signup////////////////////////

  TextEditingController nameSignUpController = TextEditingController();
  TextEditingController emailSignUpController = TextEditingController();
  TextEditingController passwordSignUpController = TextEditingController();
  TextEditingController confirmPasswordLogInController = TextEditingController();

  Future<void> signUp() async {
    emit(SignUpLoading());

    try {
      final data = await fireAuth.createUserWithEmailAndPassword(
        email: emailSignUpController.text,
        password: passwordSignUpController.text,
      );

      await data.user?.updateDisplayName(nameSignUpController.text.trim());

      final user = data.user;

      if (user == null) {
        emit(SignUpFailure('errAuthGeneric'.tr()));
        return;
      }

      await user.updateDisplayName(nameSignUpController.text.trim());
      await user.reload();

      await user?.sendEmailVerification();

      emit(SignUpSuccess());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'errWeakPassword'.tr()) {
        emit(SignUpFailure('The password provided is too weak.'));
      } else if (e.code == 'errEmailInUse'.tr()) {
        emit(SignUpFailure('The account already exists for that email.'));
      } else {
        emit(SignUpFailure('errAuthGeneric'.tr()));
      }
    } catch (E) {
      emit(SignUpFailure(E.toString()));
    }
  }

  //////////////login////////////////////////

  TextEditingController emailLogInController = TextEditingController();
  TextEditingController passwordLogInController = TextEditingController();

  Future<void> logIn() async {
    emit(LogInLoading());

    try {
      final data = await fireAuth.signInWithEmailAndPassword(
        email: emailLogInController.text,
        password: passwordLogInController.text,
      );

      final user = data.user;

      if (user == null) {
        emit(LogInFailure('errAuthGeneric'.tr()));
        return;
      }

      await user.reload();

      final updatedUser = fireAuth.currentUser;

      if (updatedUser != null && updatedUser.emailVerified) {
        emit(LogInSuccess());
      } else {
        emit(EmailNotVerified());
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        emit(LogInFailure('errUserNotFound'.tr()));
      } else if (e.code == 'wrong-password') {
        emit(LogInFailure('errWrongPassword'.tr()));
      } else if (e.code == 'invalid-email') {
        emit(LogInFailure('errInvalidCredentials'.tr()));
      } else {
        emit(LogInFailure('errAuthGeneric'.tr()));
      }
    } catch (E) {
      emit(LogInFailure(E.toString()));
    }
  }

  //////////////google////////////////////////

  /// GoogleSignIn.initialize() must run exactly once per app launch.
  static Future<void>? _googleInit;

  /// Same button on Sign up and Login: Firebase creates the account the
  /// first time and signs in to the same account afterwards.
  Future<void> signInWithGoogle() async {
    emit(GoogleSignInLoading());
    try {
      final google = GoogleSignIn.instance;
      // On Android the client id comes from google-services.json.
      await (_googleInit ??= google.initialize());

      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        emit(GoogleSignInFailure('errGoogleSignIn'.tr()));
        return;
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await fireAuth.signInWithCredential(credential);
      if (result.user == null) {
        emit(GoogleSignInFailure('errGoogleSignIn'.tr()));
        return;
      }
      emit(GoogleSignInSuccess());
    } on GoogleSignInException catch (e) {
      // The user closed the Google account picker: not an error.
      if (e.code == GoogleSignInExceptionCode.canceled) {
        emit(AuthInitial());
        return;
      }
      debugPrint('Google sign-in error: ${e.code} ${e.description}');
      emit(GoogleSignInFailure('errGoogleSignIn'.tr()));
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Google sign-in error: ${e.code} ${e.message}');
      if (e.code == 'account-exists-with-different-credential') {
        emit(GoogleSignInFailure('errAccountExistsDifferentCredential'.tr()));
      } else {
        emit(GoogleSignInFailure('errGoogleSignIn'.tr()));
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      emit(GoogleSignInFailure('errGoogleSignIn'.tr()));
    }
  }

  //////////////logout////////////////////////

  /// Signs out of Firebase and, if used, of Google too; otherwise the next
  /// "Continue with Google" would reuse the same account without asking.
  Future<void> logOut() async {
    await fireAuth.signOut();
    try {
      await (_googleInit ??= GoogleSignIn.instance.initialize());
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      // Not signed in with Google (or Google not set up): nothing to do.
      debugPrint('Google sign-out skipped: $e');
    }
  }

  //////////////mail////////////////////////

  TextEditingController emailController = TextEditingController();

  /// "I've verified, continue": reloads the user from Firebase and checks
  /// whether they clicked the link in the email. Does NOT resend the email.
  Future<void> checkEmailVerified() async {
    emit(EmailLoadingVerification());

    try {
      final user = fireAuth.currentUser;
      if (user == null) {
        emit(EmailFailureVerification('errSignInRequired'.tr()));
        return;
      }

      await user.reload();
      final updatedUser = fireAuth.currentUser;

      if (updatedUser == null) {
        emit(EmailFailureVerification('errNoUserFound'.tr()));
      } else if (updatedUser.emailVerified) {
        emit(EmailSuccessVerification());
      } else {
        emit(EmailFailureVerification('authEmailNotVerified'.tr()));
      }
    } on FirebaseAuthException catch (e) {
      emit(EmailFailureVerification(e.message ?? e.code));
    } catch (e) {
      emit(EmailFailureVerification(e.toString()));
    }
  }

  /// "Resend verification email".
  Future<void> resendVerificationEmail() async {
    emit(EmailLoadingVerification());

    try {
      final user = fireAuth.currentUser;
      if (user == null) {
        emit(EmailFailureVerification('errSignInRequired'.tr()));
        return;
      }

      await user.reload();
      final updatedUser = fireAuth.currentUser;

      // Already verified (e.g. clicked the link meanwhile): just continue.
      if (updatedUser != null && updatedUser.emailVerified) {
        emit(EmailSuccessVerification());
        return;
      }

      await updatedUser?.sendEmailVerification();
      emit(ResendEmailSuccessVerification());
    } on FirebaseAuthException catch (e) {
      // Firebase limits how often the email can be sent.
      emit(EmailFailureVerification(e.message ?? e.code));
    } catch (e) {
      emit(EmailFailureVerification(e.toString()));
    }
  }

  //////////////forget pass////////////////////

  TextEditingController emailForgetController = TextEditingController();

  Future<void> forgetPassword() async {
    emit(ForgetPasswordLoading());
    try {
      await fireAuth.sendPasswordResetEmail(
        email: emailForgetController.text.trim(),
      );
      emit(ForgetPasswordSuccess());
    } on FirebaseAuthException catch (e) {
      emit(ForgetPasswordFailure(e.code));
    } catch (e) {
      emit(ForgetPasswordFailure(e.toString()));
    }
  }

 //////////////update profile////////////////////

  Future<void> updateName(String newName) async {
    emit(UpdateProfileLoading());
    try {
      final user = fireAuth.currentUser;
      if (user == null) {
        emit(UpdateProfileFailure('errNoUserFound'.tr()));
        return;
      }

      await user.updateDisplayName(newName.trim());
      await user.reload();
      emit(UpdateNameSuccess());
    } on FirebaseAuthException catch (e) {
      emit(UpdateProfileFailure(e.message ?? 'errUpdateNameFailed'.tr()));
    } catch (e) {
      emit(UpdateProfileFailure(e.toString()));
    }
  }

  Future<void> updateEmail(String newEmail) async {
    emit(UpdateProfileLoading());
    try {
      final user = fireAuth.currentUser;
      if (user == null) {
        emit(UpdateProfileFailure('errNoUserFound'.tr()));
        return;
      }

      await user.verifyBeforeUpdateEmail(newEmail.trim());
      emit(UpdateEmailVerificationSent());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        emit(
          UpdateProfileFailure('errRecentLoginEmail'.tr()),
        );
      } else {
        emit(UpdateProfileFailure(e.message ?? 'errUpdateEmailFailed'.tr()));
      }
    } catch (e) {
      emit(UpdateProfileFailure(e.toString()));
    }
  }

  //////////////delete account////////////////////

  Future<void> deleteAccount({required String password}) async {
    emit(DeleteAccountLoading());
    try {
      final user = fireAuth.currentUser;
      if (user == null || user.email == null) {
        emit(DeleteAccountFailure('errNoUserFound'.tr()));
        return;
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password.trim(),
      );

      await user.reauthenticateWithCredential(credential);
      await user.delete();

      emit(DeleteAccountSuccess());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        emit(DeleteAccountFailure('errIncorrectPassword'.tr()));
      } else if (e.code == 'requires-recent-login') {
        emit(
          DeleteAccountFailure('errRecentLoginDelete'.tr()),
        );
      } else {
        emit(DeleteAccountFailure(e.message ?? 'errDeleteAccountFailed'.tr()));
      }
    } catch (e) {
      emit(DeleteAccountFailure(e.toString()));
    }

  }

}
