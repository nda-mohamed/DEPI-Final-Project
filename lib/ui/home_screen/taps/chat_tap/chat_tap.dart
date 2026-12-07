import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/app_color/app_color.dart';
import '../../../../data/learning/learning_language.dart';
import '../../../../data/models/scenario.dart';
import '../learn_tap/chat/chat_screen.dart';
import 'widgets/chat_card.dart';
import 'widgets/chat_card_model.dart';
import 'widgets/free_conversation_card.dart';

class ChatTap extends StatefulWidget {
  final String languageCode;
  final Scenario scenario;

  const ChatTap({
    super.key,
    required this.languageCode,
    required this.scenario,
  });

  @override
  State<ChatTap> createState() => _ChatTapState();
}

class _ChatTapState extends State<ChatTap> {
  late Future<List<ChatItem>> _chatsFuture;

  @override
  void initState() {
    super.initState();
    _chatsFuture = _loadChats();
  }

  Future<List<ChatItem>> _loadChats() async {
    final response = await rootBundle.loadString(
      'assets/data/${widget.languageCode}/conversations.json',
    );

    final List<dynamic> data = jsonDecode(response);

    return data.map((item) => ChatItem.fromJson(item)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'chatsTitle'.tr(),
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primarytext,
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColor.secondary2),
                      ),
                      child: const Icon(
                        Icons.search,
                        size: 22,
                        color: AppColor.primarytext,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FreeConversationCard(
                tutorName: tutorNameFor(widget.languageCode),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(scenario: widget.scenario),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'chatsRecent'.tr(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: AppColor.gray1,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder<List<ChatItem>>(
                  future: _chatsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.hasError) {
                      debugPrint('Chats error: ${snapshot.error}');
                      return Center(
                        child: Text('chatsCouldNotLoad'.tr()),
                      );
                    }

                    final chats = snapshot.data ?? [];

                    return ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: chats.length,
                      separatorBuilder: (_, __) => const Padding(
                        padding: EdgeInsets.only(left: 68),
                        child: Divider(
                          height: 1,
                          color: AppColor.secondary2,
                        ),
                      ),
                      itemBuilder: (context, i) => ChatTile(
                        chat: chats[i],
                        onTap: () {},
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}