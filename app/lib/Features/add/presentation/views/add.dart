import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/add/presentation/widgets/delegate_tile.dart';
import 'package:kito/Features/add/presentation/widgets/invite_form.dart';
import 'package:kito/Features/add/providers/my_delegates_provider.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';


/// While an invite is waiting for an answer, check this often.
const delegatesRefreshWhileWaiting = Duration(seconds: 5);

/// The "Add delegate" tab: invite people to collect my children, and see who
/// is already on my list. A delegate is called a "collector" in the API.
class Add extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Add> createState() => _AddState();
}

class _AddState extends ConsumerState<Add> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(delegatesRefreshWhileWaiting, (_) {
      _ticks++;
      final waiting =
          ref
              .read(myDelegatesProvider)
              .value
              ?.any((d) => d.status == 'Pending') ??
          false;
      // Every 5 s while someone hasn't answered, otherwise every 30 s
      if (waiting || _ticks % 6 == 0) _refresh();
    });
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(myDelegatesProvider);

  /// Null if the search failed (a message is already shown).
  Future<CollectorLookupResponse?> _lookup(String query) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      return await ApiClient(ref.read(dioProvider)).collectors
          .postApiV1CollectorsLookup(
            body: CollectorLookupRequest(query: query),
          );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      debugPrint(
        'Lookup failed: $status ${e.type} $data',
      ); // ids only, no names
      final message = switch (status) {
        429 => 'Too many searches. Wait a minute and try again.',
        404 => 'Only parents can add delegates.',
        401 => 'Please log in again.',
        _ when data is Map && data['detail'] != null => '${data['detail']}',
        null => 'No connection to Kito. Check your internet.',
        _ => 'Could not search right now',
      };
      messenger.showSnackBar(SnackBar(content: Text(message)));
      return null;
    }
  }

  /// True if the API accepted the invite.
  Future<bool> _invite(CreateCollectorRequest body) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiClient(ref.read(dioProvider)).collectors
          .postApiV1Collectors(body: body);
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = e.response?.statusCode == 404
          ? 'No Kito user found with that App ID or email.'
          : data is Map && data['detail'] != null
          ? '${data['detail']}'
          : 'Could not send the invite';
      messenger.showSnackBar(SnackBar(content: Text(message)));
      return false;
    }
    if (mounted) {
      _refresh();
      ref.invalidate(meProvider); // "Who is collecting?" reads this
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    const headingStyle = TextStyle(
      color: AppColors.white,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );
    const mutedStyle = TextStyle(color: AppColors.line);

    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myDelegatesProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Add a delegate', style: headingStyle),
            const SizedBox(height: 4),
            const Text(
              'Someone with a Kito account that you trust to collect your children.',
              style: mutedStyle,
            ),
            const SizedBox(height: 16),
            InviteForm(onLookup: _lookup, onInvite: _invite),
            const SizedBox(height: 24),
            const Text('My delegates', style: headingStyle),
            const SizedBox(height: 8),
            // The old list stays on screen while it reloads
            ...switch (ref.watch(myDelegatesProvider)) {
              AsyncValue(:final value?) when value.isEmpty => [
                const Text('No delegates yet', style: mutedStyle),
              ],
              AsyncValue(:final value?) => [
                // The key keeps each row with its own person when one is added
                for (final delegate in value)
                  DelegateTile(key: ValueKey(delegate.id), delegate: delegate),
              ],
              AsyncValue(hasError: true) => [
                const Text('Could not load your delegates', style: mutedStyle),
              ],
              _ => [const Center(child: CircularProgressIndicator())],
            },
          ],
        ),
      ),
    );
  }
}
