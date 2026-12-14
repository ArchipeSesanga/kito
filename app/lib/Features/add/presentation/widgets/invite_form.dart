import 'package:flutter/material.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

/// Invites one Kito user by their App ID or email.
class InviteForm extends StatefulWidget {
  const new({super.key, required this.onInvite});

  /// Sends the invite. True if it worked.
  final Future<bool> Function(CreateCollectorRequest body) onInvite;

  @override
  State<InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<InviteForm> {
  bool _isSending = false;

  // The controller lets us read what was typed
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final query = _query.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter their App ID or email.')),
      );
      return;
    }

    setState(() => _isSending = true);
    // The other three fields are for people without an account
    final sent = await widget.onInvite(
      CreateCollectorRequest(
        appIdOrEmail: query,
        firstName: null,
        lastName: null,
        email: null,
      ),
    );
    if (!mounted) return;
    setState(() => _isSending = false);
    // After a failure the text stays, so it can be fixed
    if (sent) _query.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(controller: _query, hintText: 'App ID or email'),
        const SizedBox(height: 16),
        KitoButton(
          label: 'Send invite',
          isLoading: _isSending,
          onPressed: _submit,
          backgroundColor: AppColors.sparkOrange,
          foregroundColor: AppColors.night,
        ),
      ],
    );
  }
}
