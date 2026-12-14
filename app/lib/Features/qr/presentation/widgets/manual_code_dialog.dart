import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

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
    final buttons = TextButton.styleFrom(foregroundColor: AppColors.gatePurple);

    return AlertDialog(
      backgroundColor: AppColors.white,
      scrollable: true,
      title: const Text(
        'Enter code manually',
        style: TextStyle(color: AppColors.night),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        autocorrect: false,
        textCapitalization: TextCapitalization.characters,
        cursorColor: AppColors.gatePurple,
        style: const TextStyle(color: AppColors.night),
        decoration: const InputDecoration(
          labelText: 'Backup code',
          labelStyle: TextStyle(color: AppColors.muted),
          hintText: 'KT-4F7Q9X',
          hintStyle: TextStyle(color: AppColors.muted),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.gatePurple, width: 2),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: buttons,
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          style: buttons,
          child: const Text('Check code'),
        ),
      ],
    );
  }
}
