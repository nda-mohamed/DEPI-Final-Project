import 'package:depi_final_project/auth/screens/login_screen/login_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/widgets/language_toggle_card.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/widgets/profile_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../auth/auth_cubit/auth_cubit.dart';
import '../../../../../auth/auth_cubit/auth_state.dart';
import '../../../../../auth/screens/change_password_screen/change_password_screen.dart';
import '../../../../../core/app_color/app_color.dart';
import 'dialog/delete_account_dialog.dart';
import 'dialog/edit_profile_dialog.dart';
import 'dialog/language_picker_dialog.dart';

class EditProfileForm extends StatefulWidget {
  const EditProfileForm({super.key});

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  /////////////////////////////////////////////////////////////////
  String _nativeLanguage = 'English';
  String _learningLanguage = 'Spanish · B1';

  static const List<String> _nativeLanguages = [
    'Arabic',
    'English',
    'Spanish',
    'French',
    'German',
    'Italian',
  ];

  static const List<String> _learningLanguages = [
    'Spanish · A1',
    'Spanish · B1',
    'English · B1',
    'English · B2',
    'French · A2',
    'German · A1',
  ];

  Future<void> _pickLanguage({
    required String title,
    required String currentValue,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) async {
    final selected = await showLanguagePickerDialog(
      context: context,
      title: title,
      currentValue: currentValue,
      languages: options,
    );

    if (!mounted || selected == null || selected == currentValue) return;
    setState(() => onSelected(selected));
  }
  ///////////////////////////////////////////////////////////////////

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

              final displayName =
                  (user?.displayName != null &&
                      user!.displayName!.trim().isNotEmpty)
                  ? user.displayName!.trim()
                  : 'Lucía Romero';

              final displayEmail =
                  (user?.email != null && user!.email!.trim().isNotEmpty)
                  ? user.email!.trim()
                  : 'lucia@mail.com';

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
                  ////////////////////////////////////////////////
                  ProfileField(
                    icon: Icons.language,
                    label: 'profileNativeLanguage'.tr(),
                    value: _nativeLanguage,
                    hasArrow: true,
                    onTap: () => _pickLanguage(
                      title: 'profileNativeLanguage'.tr(),
                      currentValue: _nativeLanguage,
                      options: _nativeLanguages,
                      onSelected: (val) => _nativeLanguage = val,
                    ),
                  ),
                  ////////////////////////////////////////////////
                  const SizedBox(height: 10),
                  ////////////////////////////////////////////////
                  ProfileField(
                    icon: Icons.translate,
                    label: 'profileLearning'.tr(),
                    value: _learningLanguage,
                    hasArrow: true,
                    onTap: () => _pickLanguage(
                      title: 'profileLearning'.tr(),
                      currentValue: _learningLanguage,
                      options: _learningLanguages,
                      onSelected: (val) => _learningLanguage = val,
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
