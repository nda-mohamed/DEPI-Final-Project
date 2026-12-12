import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/app_color/app_color.dart';
import '../../../../../data/learning/learning_language.dart';
import '../../../../../data/learning/learning_language_cubit.dart';

/// The signed-in user's name, or the part of their email before "@".
String profileDisplayName(User? user) {
  final name = user?.displayName?.trim() ?? '';
  if (name.isNotEmpty) return name;
  return user?.email?.split('@').first ?? '';
}

/// Profile picture: the Google account photo when the user signed in with
/// Google, otherwise the first letter of their name.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 120, this.showCamera = false});

  final double size;
  final bool showCamera;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final photoUrl = user?.photoURL;
        final name = profileDisplayName(user);
        final initial = name.isEmpty ? '' : name.characters.first.toUpperCase();

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColor.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x1A161A26), blurRadius: 10)],
              ),
              child: CircleAvatar(
                backgroundColor: AppColor.secondary1,
                foregroundImage:
                    photoUrl == null ? null : NetworkImage(photoUrl),
                // Shown when there is no photo (or while it loads / fails).
                child: initial.isEmpty
                    ? Icon(
                        Icons.person_rounded,
                        size: size * .53,
                        color: AppColor.gray1,
                      )
                    : Text(
                        initial,
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: size * .42,
                          fontWeight: FontWeight.w800,
                          color: AppColor.primary,
                        ),
                      ),
              ),
            ),
            if (showCamera)
              Positioned(
                bottom: -2,
                right: -3,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColor.white,
                    size: 15,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const ProfileAvatar(),
          const SizedBox(height: 10),
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.userChanges(),
            initialData: FirebaseAuth.instance.currentUser,
            builder: (context, snapshot) => Text(
              profileDisplayName(snapshot.data),
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColor.primarytext,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const _LanguagePill(),
        ],
      ),
    );
  }
}

/// The language being learned, from LearningLanguageCubit.
class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    final code = context.watch<LearningLanguageCubit>().state;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColor.green1,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language, size: 14, color: AppColor.green3),
          const SizedBox(width: 4),
          Text(
            languageNameKey(code).tr(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColor.green3,
            ),
          ),
        ],
      ),
    );
  }
}
