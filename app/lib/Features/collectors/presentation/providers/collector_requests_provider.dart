import 'package:kito/Features/collectors/data/collector_repository.dart';
import 'package:kito/Features/collectors/data/collector_request.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'collector_requests_provider.g.dart';

/// What to tell the user when loading or answering failed.
String errorMessage(Object error) => apiErrorText(
  error,
  messages: {404: t.collectors.requestGone, 409: t.collectors.alreadyAnswered},
  fallback: t.common.somethingWrong,
);

/// Don't retry by itself: the screen has a "Try again" button.
Duration? _noRetry(int retryCount, Object error) => null;

/// The requests waiting for my answer.
@Riverpod(retry: _noRetry)
class CollectorRequests extends _$CollectorRequests {
  @override
  Future<List<CollectorRequest>> build() =>
      ref.watch(collectorRepositoryProvider).pending();

  /// Returns null if it worked, otherwise the message to show.
  Future<String?> accept(String id) =>
      _answer(id, ref.read(collectorRepositoryProvider).accept);

  /// Returns null if it worked, otherwise the message to show.
  Future<String?> decline(String id) =>
      _answer(id, ref.read(collectorRepositoryProvider).decline);

  Future<String?> _answer(String id, Future<void> Function(String) send) async {
    _setBusy(id, true);
    try {
      await send(id);
    } catch (error) {
      // The request stays in the list so the user can try again.
      if (ref.mounted) _setBusy(id, false);
      return errorMessage(error);
    }
    // The screen may have closed while we were waiting.
    if (ref.mounted) {
      state = AsyncData([
        for (final request in state.value ?? <CollectorRequest>[])
          if (request.id != id) request,
      ]);
    }
    return null;
  }

  void _setBusy(String id, bool isBusy) {
    state = AsyncData([
      for (final request in state.value ?? <CollectorRequest>[])
        request.id == id ? request.copyWith(isBusy: isBusy) : request,
    ]);
  }
}
