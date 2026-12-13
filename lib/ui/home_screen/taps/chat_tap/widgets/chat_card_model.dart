
import 'package:flutter/material.dart';
import 'package:depi_final_project/core/app_color/app_color.dart';

class ChatItem {
  final String name;
  final String lastMessage;
  final String time;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final int unread;
  final bool pinned;

  const ChatItem({
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    this.unread = 0,
    this.pinned = false,
  });


  factory ChatItem.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    final role = json['role'] as String? ?? '';

    return ChatItem(
      name: role.isEmpty ? name : '$name · $role',
      lastMessage: json['lastMessage'] as String,
      time: json['time'] as String,
      icon: _icons[json['icon']] ?? Icons.chat_outlined,
      bgColor: _colors[json['iconBg']] ?? AppColor.background,
      iconColor: _colors[json['iconColor']] ?? AppColor.primary,
      unread: json['unread'] as int? ?? 0,
    );
  }


  static const Map<String, IconData> _icons = {
    'local_cafe': Icons.coffee_outlined,
    'bed': Icons.bed_outlined,
    'star': Icons.star_border_rounded,
    'work': Icons.work_outline_rounded,
    'medication': Icons.medication_outlined,
  };


  static const Map<String, Color> _colors = {
    'primarySoft': Color(0xFFFBE4DC),
    'primary': AppColor.primary,
    'mint': AppColor.green1,
    'mintDark': AppColor.green3,
    'yellow': Color(0xFFFBEAC4),
    'yellowDark': AppColor.primarytext,
    'slate': Color(0xFFE2E2E4),
    'slateDark': AppColor.gray2,
    'rose': Color(0xFFFBDDDD),
    'roseDark': AppColor.red,
  };
}
