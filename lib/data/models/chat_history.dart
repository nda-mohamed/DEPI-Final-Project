import 'dart:convert';

import 'package:depi_final_project/data/models/scenario.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_message.dart';


/// One saved conversation with the AI tutor.
class ChatRecord {
  ChatRecord({
    required this.id,
    required this.languageCode,
    required this.scenario,
    required this.messages,
    required this.updatedAt,
    this.pinned = false,
  });

  final String id;
  final String languageCode;
  final Scenario scenario;
  final List<ChatMessage> messages;
  final DateTime updatedAt;

  /// Shown at the top of the chat list. Stored apart from the chat itself,
  /// so saving the chat again keeps it pinned.
  final bool pinned;

  ChatRecord withPinned(bool value) => ChatRecord(
    id: id,
    languageCode: languageCode,
    scenario: scenario,
    messages: messages,
    updatedAt: updatedAt,
    pinned: value,
  );

  /// Last thing said in the chat (correction tips are skipped).
  String get lastMessage =>
      messages.lastWhere((m) => m.type != MessageType.correction).text;

  Map<String, dynamic> toJson() => {
    'id': id,
    'languageCode': languageCode,
    'updatedAt': updatedAt.toIso8601String(),
    'scenario': {
      'id': scenario.id,
      'title': scenario.title,
      'city': scenario.city,
      'minutes': scenario.minutes,
      'level': scenario.level.name,
      'icon': scenario.icon.codePoint,
      'iconBg': scenario.iconBg.toARGB32(),
      'iconColor': scenario.iconColor.toARGB32(),
      'progress': scenario.progress,
      'xp': scenario.xp,
      'category': scenario.category,
      'mission': scenario.mission,
      'keyPhrases': scenario.keyPhrases,
    },
    'messages': [
      for (final m in messages) {'type': m.type.name, 'text': m.text},
    ],
  };

  factory ChatRecord.fromJson(Map<String, dynamic> j) {
    final s = j['scenario'] as Map<String, dynamic>;
    return ChatRecord(
      id: j['id'] as String,
      languageCode: j['languageCode'] as String,
      updatedAt: DateTime.parse(j['updatedAt'] as String),
      scenario: Scenario(
        id: s['id'] as String?,
        title: s['title'] as String,
        city: s['city'] as String,
        minutes: s['minutes'] as int,
        level: CefrLevel.values.byName(s['level'] as String),
        icon: _icons.firstWhere(
              (i) => i.codePoint == s['icon'],
          orElse: () => Icons.chat_outlined,
        ),
        iconBg: Color(s['iconBg'] as int),
        iconColor: Color(s['iconColor'] as int),
        progress: (s['progress'] as num?)?.toDouble(),
        xp: s['xp'] as int,
        category: s['category'] as String,
        mission: List<String>.from(s['mission'] as List),
        keyPhrases: List<String>.from(s['keyPhrases'] as List),
      ),
      messages: [
        for (final m in j['messages'] as List)
          ChatMessage(
            type: MessageType.values.byName(m['type'] as String),
            text: m['text'] as String,
          ),
      ],
    );
  }

  /// Constant icons only, so release builds can still tree-shake the font.
  /// Add any other scenario icon you use here.
  static const List<IconData> _icons = [
    Icons.local_cafe_outlined,
    Icons.coffee_outlined,
    Icons.bed_outlined,
    Icons.person_pin_circle_outlined,
    Icons.work_outline_rounded,
    Icons.medication_outlined,
    Icons.shopping_bag_outlined,
    Icons.star_border_rounded,
  ];
}

/// Saves conversations on the device.
abstract final class ChatHistory {
  static const _key = 'chat_history';
  static const _pinKey = 'chat_pinned';

  /// Changes after every save, so open screens can refresh.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static Future<List<ChatRecord>> _all() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return [
      for (final item in raw)
        ChatRecord.fromJson(jsonDecode(item) as Map<String, dynamic>),
    ];
  }

  /// Pinned chats first, then newest first.
  static Future<List<ChatRecord>> load(String languageCode) async {
    final pins = await _pins();
    final list = [
      for (final c in await _all())
        if (c.languageCode == languageCode) c.withPinned(pins.contains(c.id)),
    ];
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  static Future<void> save(ChatRecord record) async {
    final list = await _all();
    list.removeWhere((c) => c.id == record.id);
    list.add(record);
    await _write(list);
    changes.value++;
  }

  static Future<void> _write(List<ChatRecord> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      [for (final c in list) jsonEncode(c.toJson())],
    );
  }

  static Future<Set<String>> _pins() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_pinKey) ?? []).toSet();
  }

  static Future<void> _writePins(Set<String> pins) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_pinKey, pins.toList());
  }

  /// Pins the chat, or unpins it if it is already pinned.
  static Future<void> togglePin(String id) async {
    final pins = await _pins();
    if (!pins.remove(id)) pins.add(id);
    await _writePins(pins);
    changes.value++;
  }

  /// Removes the chat and its pin.
  static Future<void> delete(String id) async {
    final list = await _all();
    list.removeWhere((c) => c.id == id);
    await _write(list);
    final pins = await _pins();
    if (pins.remove(id)) await _writePins(pins);
    changes.value++;
  }
}
