import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/app_color/app_color.dart';
import '../../../../data/models/chat_history.dart';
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
  late Future<List<ChatRecord>> _chatsFuture;

  @override
  void initState() {
    super.initState();
    _chatsFuture = ChatHistory.load(widget.languageCode);
    ChatHistory.changes.addListener(_reload);
  }

  @override
  void didUpdateWidget(ChatTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.languageCode != widget.languageCode) _reload();
  }

  @override
  void dispose() {
    ChatHistory.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _chatsFuture = ChatHistory.load(widget.languageCode);
    });
  }

  void _openChat(Scenario scenario, [ChatRecord? record]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(scenario: scenario, record: record),
      ),
    );
  }

  /// Long-press menu: pin or unpin the chat, or delete it.
  Future<void> _showChatMenu(ChatRecord record) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColor.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColor.secondary2,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(
                  record.pinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  color: AppColor.primary,
                ),
                title: Text(
                  (record.pinned ? 'chatsUnpin' : 'chatsPin').tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColor.primarytext,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onTap: () => Navigator.pop(sheetContext, 'pin'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColor.red),
                title: Text(
                  'chatsDelete'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColor.red,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onTap: () => Navigator.pop(sheetContext, 'delete'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'pin') {
      await ChatHistory.togglePin(record.id);
    } else if (action == 'delete' && await _confirmDelete()) {
      await ChatHistory.delete(record.id);
    }
  }

  Future<bool> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        title: Text(
          'chatsDelete'.tr(),
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'chatsDeleteConfirm'.tr(),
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
            child: Text('commonDelete'.tr()),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  ChatItem _toItem(ChatRecord record) {
    final date = record.updatedAt;
    final today = DateUtils.isSameDay(date, DateTime.now());
    return ChatItem(
      name: '${tutorNameFor(record.languageCode)} · ${record.scenario.title}',
      lastMessage: record.lastMessage,
      time: today ? DateFormat.Hm().format(date) : DateFormat.MMMd().format(date),
      icon: record.scenario.icon,
      bgColor: record.scenario.iconBg,
      iconColor: record.scenario.iconColor,
      pinned: record.pinned,
    );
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
                ],
              ),
              const SizedBox(height: 20),
              FreeConversationCard(
                tutorName: tutorNameFor(widget.languageCode),
                onTap: () => _openChat(widget.scenario),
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
                child: FutureBuilder<List<ChatRecord>>(
                  future: _chatsFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData && !snapshot.hasError) {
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

                    if (chats.isEmpty) {
                      return Center(
                        child: Text(
                          context.locale.languageCode == 'ar'
                              ? 'لا توجد محادثات بعد'
                              : 'No chats yet',
                          style: const TextStyle(color: AppColor.gray1),
                        ),
                      );
                    }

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
                        chat: _toItem(chats[i]),
                        onTap: () => _openChat(chats[i].scenario, chats[i]),
                        onLongPress: () => _showChatMenu(chats[i]),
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