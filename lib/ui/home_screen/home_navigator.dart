import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:depi_final_project/ui/home_screen/taps/chat_tap/chat_tap.dart';
import 'package:depi_final_project/ui/home_screen/taps/learn_tap/learn_screen.dart';
import 'package:depi_final_project/ui/home_screen/taps/profile_tap/profile_tap.dart';
import 'package:depi_final_project/ui/home_screen/taps/vault_tap/screens/vocablary_vault.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_color/app_color.dart';
import '../../data/learning/learning_language_cubit.dart';
import '../../data/models/scenario.dart';

/// The language being learned comes from LearningLanguageCubit (not a
/// parameter), so every tab follows it when it changes in Edit Profile.
class HomeNavigator extends StatefulWidget {
  const HomeNavigator({super.key});

  /// The selected tab. Any screen can switch tabs with
  /// `HomeNavigator.tabIndex.value = 0` (0 Learn, 1 Chats, 2 Vault, 3 Profile).
  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);

  @override
  State<HomeNavigator> createState() => _HomeNavigatorState();
}

class _HomeNavigatorState extends State<HomeNavigator> {
  int currentIndex = 0;
  late final Scenario scenario;
  final PageController _pageController = PageController(initialPage: 0);
  final NotchBottomBarController _controller = NotchBottomBarController(index: 0);

  @override
  void initState() {
    super.initState();
    scenario = Scenario(
      title: 'chatsFreeConversation'.tr(),
      city: 'learnAnyTopic'.tr(),
      minutes: 10,
      level: CefrLevel.b1,
      icon: Icons.chat_bubble_outline_rounded,
      iconBg: Scenario.defaultBg,
      iconColor: AppColor.primary,
    );
    HomeNavigator.tabIndex.value = 0; // a new Home always opens on Learn
    HomeNavigator.tabIndex.addListener(_onTabChanged);
  }

  /// Another screen asked for a tab (e.g. the Vault's "start a conversation").
  void _onTabChanged() {
    final index = HomeNavigator.tabIndex.value;
    if (index == currentIndex) return;
    setState(() => currentIndex = index);
    _controller.jumpTo(index);
    _pageController.jumpToPage(index);
  }

  @override
  void dispose() {
    HomeNavigator.tabIndex.removeListener(_onTabChanged);
    _pageController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LearningLanguageCubit>().state;
    // A new key per language rebuilds Learn and Chats from scratch, so they
    // load the scenarios / conversations of the new language.
    final screens = [
      LearnScreen(key: ValueKey('learn-$lang')),
      ChatTap(key: ValueKey('chats-$lang'), scenario: scenario, languageCode: lang),
      const VocablaryVault(),
      const ProfileTap(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: screens,
      ),
      extendBody: true,
      bottomNavigationBar: AnimatedNotchBottomBar(
        notchBottomBarController: _controller,
        color: AppColor.white,
        notchColor: AppColor.primary,
        showLabel: true,
        itemLabelStyle: const TextStyle(
          color: AppColor.primary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        elevation: 2.0,
        durationInMilliSeconds: 300,
        bottomBarItems: const [
          BottomBarItem(
            inActiveItem: Icon(
              Icons.explore_outlined,
              color: AppColor.gray1,
            ),
            activeItem: Icon(
              Icons.explore_outlined,
              color: AppColor.white,
            ),
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColor.gray1,
            ),
            activeItem: Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColor.white,
            ),
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.menu_book_outlined,
              color: AppColor.gray1,
            ),
            activeItem: Icon(
              Icons.menu_book_outlined,
              color: AppColor.white,
            ),
          ),
          BottomBarItem(
            inActiveItem: Icon(
              Icons.person_outline_rounded,
              color: AppColor.gray1,
            ),
            activeItem: Icon(
              Icons.person_outline_rounded,
              color: AppColor.white,
            ),
          ),
        ],
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
          HomeNavigator.tabIndex.value = index;
          _pageController.jumpToPage(index);
        },
        kIconSize: 24.0,
        kBottomRadius: 28.0,
      ),
    );
  }
}