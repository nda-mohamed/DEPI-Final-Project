import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/app_color/app_color.dart';
import '../../../data/learning/learning_language_cubit.dart';
import '../../../data/models/scenario.dart';
import '../../home_screen/home_navigator.dart';
import 'language_model.dart';
import 'language_options.dart';

class LanguageScreen extends StatefulWidget {
  final Language? initialSelected;
  const LanguageScreen({super.key, this.initialSelected});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late final Scenario scenario;
  Language? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // No back button right after login / sign-up (nothing to go back to).
              if (Navigator.of(context).canPop())
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColor.secondary2),
                  ),
                  child: const Icon(Icons.chevron_left,
                      size: 26, color: AppColor.primarytext),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'languageScreenTitle'.tr(),
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColor.primarytext,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'languageScreenSubtitle'.tr(),
                style: TextStyle(fontSize: 15, height: 1.4, color: AppColor.gray1),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 12),
                  itemCount: allLanguages.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, i) {
                    final lang = allLanguages[i];
                    return LanguageOption(
                      language: lang,
                      selected: _selected?.code == lang.code,
                      onTap: () {
                        if (!lang.isAvailable) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text('languageComingSoonMessage'.tr()),
                            ));
                          return;
                        }
                        setState(() => _selected = lang);
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16, top: 8),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _selected == null
                        ? null
                        : () {
                      context.read<LearningLanguageCubit>().select(_selected!.code.toLowerCase());
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          // Home reads the language from LearningLanguageCubit.
                          builder: (_) => const HomeNavigator(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: AppColor.white,
                      disabledBackgroundColor: AppColor.secondary2,
                      disabledForegroundColor: AppColor.gray1,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: Text('commonContinue'.tr()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
