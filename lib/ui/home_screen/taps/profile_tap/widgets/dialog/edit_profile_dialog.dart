import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../../core/app_color/app_color.dart';

Future<String?> showEditProfileDialog({
  required BuildContext context,
  required String title,
  required String initialValue,
  required TextInputType keyboardType,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => EditProfileDialog(
      title: title,
      initialValue: initialValue,
      keyboardType: keyboardType,
    ),
  );
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.title,
    required this.initialValue,
    required this.keyboardType,
  });

  final String title;
  final String initialValue;
  final TextInputType keyboardType;

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);

    return Theme(
      data: baseTheme.copyWith(
        colorScheme: baseTheme.colorScheme.copyWith(
          primary: AppColor.primary,
          onPrimary: AppColor.white,
          secondary: AppColor.primary,
          surface: AppColor.background,
          onSurface: AppColor.primarytext,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColor.primary,
          selectionColor: AppColor.primary.withValues(alpha: 0.25),
          selectionHandleColor: AppColor.primary,
        ),
      ),
      child: AlertDialog(
        backgroundColor: AppColor.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
          side: const BorderSide(color: AppColor.secondary2, width: 1),
        ),
        title: Text(
          widget.title,
          style: GoogleFonts.bricolageGrotesque(
            color: AppColor.primarytext,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: TextField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          autofocus: true,
          cursorColor: AppColor.primary,
          style: const TextStyle(color: AppColor.primarytext),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColor.white,
            hintText: 'profileEnterField'.tr(namedArgs: {'field': widget.title}),
            hintStyle: const TextStyle(color: AppColor.gray1),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.secondary2, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.primary, width: 1.5),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: AppColor.secondary2, width: 1),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'commonCancel'.tr(),
              style: TextStyle(
                color: AppColor.gray1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: AppColor.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
            child: Text('commonSave'.tr()),
          ),
        ],
      ),
    );
  }
}