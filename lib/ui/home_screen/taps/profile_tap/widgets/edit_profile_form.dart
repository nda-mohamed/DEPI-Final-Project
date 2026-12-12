import 'package:depi_final_project/auth/screens/login_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/widgets/language_toggle_card.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/widgets/profile_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../auth/auth_cubit/auth_cubit.dart';
import '../../../../../auth/auth_cubit/auth_state.dart';
import '../../../../../auth/screens/change_password_screen.dart';
import '../../../../../core/app_color/app_color.dart';
import '../../../../../data/learning/learning_language.dart';
import '../../../../../data/learning/learning_language_cubit.dart';
import 'profile_header.dart';
import 'dialog/delete_account_dialog.dart';
import 'dialog/edit_profile_dialog.dart';
import 'dialog/language_picker_dialog.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  /// Languages that have lessons in assets/data (es / en / fr).
  static const List<String> _learningCodes = ['es', 'en', 'fr'];

  /// Saves the new learning language. Learn, Chats and the Vault reload
  /// with it (HomeNavigator listens to LearningLanguageCubit).
  Future<void> _pickLearningLanguage(String currentCode) async {
    // The dialog works with names, so map each name back to its code.
    final byName = {
      for (final code in _learningCodes) languageNameKey(code).tr(): code,
    };
    final currentName = languageNameKey(currentCode).tr();

    final selected = await showLanguagePickerDialog(
      context: context,
      title: 'profileLearning'.tr(),
      currentValue: currentName,
      languages: byName.keys.toList(),
    );

    if (!mounted || selected == null || selected == currentName) return;
    final code = byName[selected];
    if (code != null) await context.read<LearningLanguageCubit>().select(code);
  }

  /// Asks first, then signs out and opens Login with nothing behind it.
  Future<void> _confirmLogout(BuildContext context, AuthCubit cubit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      // Same look as the app's other dialogs.
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        title: Text(
          'commonLogout'.tr(),
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'profileLogoutConfirm'.tr(),
          style: const TextStyle(color: AppColor.gray1, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'commonCancel'.tr(),
              style: const TextStyle(
                color: AppColor.gray1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: AppColor.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('commonLogout'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await cubit.logOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showSnack(
    BuildContext context,
    String message, {
    required Color color,
  }) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(backgroundColor: color, content: Text(message)),
    );
  }

  Future<void> _handleEdit({
    required BuildContext context,
    required String title,
    required String currentValue,
    required TextInputType keyboardType,
    required Future<void> Function(String newValue) onSave,
  }) async {
    final newValue = await showEditProfileDialog(
      context: context,
      title: title,
      initialValue: currentValue,
      keyboardType: keyboardType,
    );

    if (!context.mounted ||
        newValue == null ||
        newValue.isEmpty ||
        newValue == currentValue) {
      return;
    }

    await onSave(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is UpdateNameSuccess) {
            _showSnack(
              context,
              'profileNameUpdated'.tr(),
              color: Colors.green,
            );
          } else if (state is UpdateEmailVerificationSent) {
            _showSnack(
              context,
              'profileEmailVerificationSent'.tr(),
              color: Colors.blue,
            );
          } else if (state is UpdateProfileFailure) {
            _showSnack(context, state.msg, color: Colors.red);
          } else if (state is DeleteAccountSuccess) {
            _showSnack(
              context,
              'profileAccountDeleted'.tr(),
              color: Colors.green,
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
            );
          } else if (state is DeleteAccountFailure) {
            _showSnack(
              context,
              state.msg,
              color: Colors.red,
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AuthCubit>();
          final isUpdating = state is UpdateProfileLoading || state is DeleteAccountLoading;

          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.userChanges(),
            builder: (context, snapshot) {
              final user = snapshot.data ?? FirebaseAuth.instance.currentUser;

              final displayName = profileDisplayName(user);
              final displayEmail = user?.email?.trim() ?? '';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isUpdating) ...[
                    const LinearProgressIndicator(color: AppColor.primary),
                    const SizedBox(height: 10),
                  ],
                  ProfileField(
                    icon: Icons.person_outline,
                    label: 'profileFullName'.tr(),
                    value: displayName,
                    selected: true,
                    onTap: () => _handleEdit(
                      context: context,
                      title: 'profileFullName'.tr(),
                      currentValue: displayName,
                      keyboardType: TextInputType.name,
                      onSave: cubit.updateName,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ProfileField(
                    icon: Icons.mail_outline,
                    label: 'profileEmail'.tr(),
                    value: displayEmail,
                    onTap: () => _handleEdit(
                      context: context,
                      title: 'profileEmail'.tr(),
                      currentValue: displayEmail,
                      keyboardType: TextInputType.emailAddress,
                      onSave: cubit.updateEmail,
                    ),
                  ),
                  const SizedBox(height: 10),
                  BlocBuilder<LearningLanguageCubit, String>(
                    builder: (context, learningCode) => ProfileField(
                      icon: Icons.translate,
                      label: 'profileLearning'.tr(),
                      value: languageNameKey(learningCode).tr(),
                      hasArrow: true,
                      onTap: () => _pickLearningLanguage(learningCode),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LanguageToggleCard(),
                  ////////////////////////////////////////////////
                  const SizedBox(height: 24),
                  Text(
                    'profileSecurity'.tr(),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5,
                      color: AppColor.gray1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  //////////////////////////////////////////////////////////////
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordScreen(),
                        ),
                      );
                    },
                    ///////////////////////////////////////////////////////////
                    child: ProfileField(
                      icon: Icons.lock_outline,
                      label: '',
                      value: 'profileChangePassword'.tr(),
                      hasArrow: true,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Log out: signs out of Firebase and Google, back to Login.
                  GestureDetector(
                    onTap: isUpdating ? null : () => _confirmLogout(context, cubit),
                    child: ProfileField(
                      icon: Icons.logout_rounded,
                      label: '',
                      value: 'commonLogout'.tr(),
                      hasArrow: true,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ///////////////////////////////////////////////////////////////////////////
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        final password = await showDeleteAccountDialog(context);
                        if (!context.mounted || password == null || password.isEmpty) return;
                        await cubit.deleteAccount(password: password);
                      },
                      child: Text(
                        'profileDeleteAccount'.tr(),
                        style: TextStyle(
                          color: AppColor.red,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  //////////////////////////////////////////////////////////////////////////
                ],
              );
            },
          );
        },
      ),
    );
  }
}
