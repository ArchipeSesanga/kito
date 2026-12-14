import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

/// Asks the person to verify their email. Until they do, other parents can't
/// find them to add as a delegate. Shows nothing once they have.
class VerifyEmailCard extends ConsumerStatefulWidget {
  const new({super.key, required this.displayName, required this.appId});

  final String displayName;
  final String appId;

  @override
  ConsumerState<VerifyEmailCard> createState() => _VerifyEmailCardState();
}

class _VerifyEmailCardState extends ConsumerState<VerifyEmailCard> {
  late final AppLifecycleListener _lifecycle;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    // Coming back from the email app: check without being asked
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!ref.read(authServiceProvider).isEmailVerified) _check(quiet: true);
      },
    );
    // Verified before, but Kito may not have heard yet
    if (ref.read(authServiceProvider).isEmailVerified) _tellKito();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _send() async {
    setState(() => _isSending = true);
    try {
      await ref.read(authServiceProvider).sendEmailVerification();
      if (mounted) _show('Email sent. Tap the link in it, then come back.');
    } catch (e) {
      if (mounted) _show('$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  /// Asks Firebase whether the link has been tapped. [quiet] shows no message
  /// when it hasn't.
  Future<void> _check({bool quiet = false}) async {
    try {
      final verified = await ref
          .read(authServiceProvider)
          .refreshEmailVerification();
      if (!mounted) return;
      if (!verified) {
        if (!quiet) _show('Not verified yet. Tap the link in the email first.');
        return;
      }
      await _tellKito();
      if (mounted) setState(() {}); // hides the card
    } catch (e) {
      if (mounted && !quiet) _show('$e'.replaceFirst('Exception: ', ''));
    }
  }

  /// The API reads "verified" from the login token when the profile is sent.
  /// For an account that exists, nothing else changes.
  Future<void> _tellKito() async {
    try {
      await ApiClient(ref.read(dioProvider)).me.postApiV1Me(
        body: CreateMeRequest(
          displayName: widget.displayName,
          appId: widget.appId,
        ),
      );
    } catch (_) {
      // No signal: it is sent again the next time this screen is opened
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(authServiceProvider).isEmailVerified) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Verify your email',
            style: TextStyle(
              color: AppColors.night,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Other parents can only add you as a delegate once your email is '
            'verified.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          KitoButton(
            label: 'Send verification email',
            isLoading: _isSending,
            onPressed: _send,
          ),
          TextButton(
            onPressed: _check,
            style: TextButton.styleFrom(foregroundColor: AppColors.gatePurple),
            child: const Text("I've verified my email"),
          ),
        ],
      ),
    );
  }
}
