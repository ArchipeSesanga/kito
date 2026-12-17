import 'package:flutter/material.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// Find a Kito user by App ID or email, show who it is, then invite them.
class InviteForm extends StatefulWidget {
  const new({super.key, required this.onLookup, required this.onInvite});

  /// Searches for the person. Null if the search failed.
  final Future<CollectorLookupResponse?> Function(String query) onLookup;

  /// Sends the invite. True if it worked.
  final Future<bool> Function(CreateCollectorRequest body) onInvite;

  @override
  State<InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<InviteForm> {
  final _query = TextEditingController();
  bool _isBusy = false;

  /// The person we found. Null until a search finds someone.
  CollectorLookupResponse? _found;

  /// True after a search that found nobody.
  bool _noMatch = false;

  @override
  void initState() {
    super.initState();
    // If they change the text, the old result no longer matches it
    _query.addListener(() {
      if (_found != null || _noMatch) {
        setState(() {
          _found = null;
          _noMatch = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final query = _query.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.add.enterAppIdOrEmail)),
      );
      return;
    }
    FocusScope.of(context).unfocus(); // hide the keyboard so the card shows
    setState(() => _isBusy = true);
    final result = await widget.onLookup(query);
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _found = (result?.found ?? false) ? result : null;
      _noMatch = result != null && !result.found;
    });
  }

  Future<void> _invite() async {
    final person = _found!;
    setState(() => _isBusy = true);
    // Invite by the App ID we showed, so it's exactly the person on the card
    final sent = await widget.onInvite(
      CreateCollectorRequest(
        appIdOrEmail: person.appId,
        firstName: null,
        lastName: null,
        email: null,
      ),
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (sent) _query.clear(); // the listener also clears the card
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final found = _found;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(controller: _query, hintText: t.add.appIdOrEmail),
        const SizedBox(height: 12),
        if (_noMatch)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              t.add.noMatch,
              style: const TextStyle(color: lineColor),
            ),
          ),
        // A soft fade when the card appears or goes away
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: found == null
              ? const SizedBox(width: double.infinity)
              : _PersonCard(
                  name: found.displayName ?? '',
                  appId: found.appId ?? '',
                ),
        ),
        const SizedBox(height: 12),
        if (found == null)
          KitoButton(
            label: t.add.find,
            isLoading: _isBusy,
            onPressed: _find,
            backgroundColor: gatePurple,
            foregroundColor: white,
          )
        else ...[
          KitoButton(
            label: t.add.sendInvite,
            isLoading: _isBusy,
            onPressed: _invite,
            backgroundColor: sparkOrange,
            foregroundColor: night,
          ),
          TextButton(
            onPressed: _isBusy ? null : _query.clear,
            child: Text(t.add.notThem),
          ),
        ],
      ],
    );
  }
}

/// Who we found: avatar, name and App ID.
class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.name, required this.appId});

  final String name;
  final String appId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: deepPurple,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          InitialsAvatar(name: name, radius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text('@$appId', style: const TextStyle(color: lineColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}