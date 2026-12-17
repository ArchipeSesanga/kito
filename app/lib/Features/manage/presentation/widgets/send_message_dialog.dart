import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/i18n/strings.g.dart';

/// Writes a message to one user. Closes with true once it has been sent. If
/// sending fails it stays open, so the text is not lost.
class SendMessageDialog extends ConsumerStatefulWidget {
  const new({super.key, required this.centreId, required this.user});

  final String centreId;
  final CentreUser user;

  @override
  ConsumerState<SendMessageDialog> createState() => _SendMessageDialogState();
}

class _SendMessageDialogState extends ConsumerState<SendMessageDialog> {
  final _controller = TextEditingController();
  bool _isSending = false;
  String? _error;

  /// The last try. The same text keeps its id, so a retry can't send it twice.
  SendMessageRequest? _lastTry;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = t.manage.writeFirst);
      return;
    }
    final last = _lastTry;
    final request = last != null && last.text == text
        ? last
        : SendMessageRequest(id: newId(), toUserId: widget.user.id, text: text);
    _lastTry = request;

    final navigator = Navigator.of(context);
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await ref.manage((api) => api.sendMessage(widget.centreId, request));
      if (mounted) navigator.pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = manageErrorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AlertDialog(
      scrollable: true, // room for the keyboard and large text
      title: Text(t.manage.messageTo(name: widget.user.displayName)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        enabled: !_isSending,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000, // the API's limit
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: t.manage.messageHint,
          hintMaxLines: 3,
          errorText: _error,
          errorMaxLines: 3,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        TextButton(
          onPressed: _isSending ? null : _send,
          style: TextButton.styleFrom(foregroundColor: gatePurple),
          child: Text(_isSending ? t.manage.sending : t.manage.send),
        ),
      ],
    );
  }
}
