import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Asks for the backup code. Returns it, or null when cancelled.
class ManualCodeDialog extends StatefulWidget {
  const new({super.key});

  @override
  State<ManualCodeDialog> createState() => _ManualCodeDialogState();
}

class _ManualCodeDialogState extends State<ManualCodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim().toUpperCase();
    if (code.isNotEmpty) Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final buttons = TextButton.styleFrom(foregroundColor: gatePurple);

    return AlertDialog(
      backgroundColor: white,
      scrollable: true,
      title: Text(t.qr.enterManually, style: const TextStyle(color: night)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        autocorrect: false,
        textCapitalization: TextCapitalization.characters,
        cursorColor: gatePurple,
        style: const TextStyle(color: night),
        decoration: InputDecoration(
          labelText: t.pickupCode.backupCode,
          labelStyle: const TextStyle(color: mutedColor),
          hintText: 'KT-4F7Q9X',
          hintStyle: const TextStyle(color: mutedColor),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: gatePurple, width: 2),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: buttons,
          child: Text(t.common.cancel),
        ),
        TextButton(
          onPressed: _submit,
          style: buttons,
          child: Text(t.qr.checkCode),
        ),
      ],
    );
  }
}
