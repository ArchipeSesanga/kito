import 'package:kito/Features/account/providers/active_view_controller.dart';

/// Stands in for the phone's secure storage.
class FakeViewStore implements ActiveViewStore {
  FakeViewStore([this.value]);
  String? value;

  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async => this.value = value;
  @override
  Future<void> clear() async => value = null;
}

/// An active view fixed for screen tests.
class FixedView extends ActiveViewController {
  FixedView(this.view);
  final ActiveView? view;

  @override
  Future<ActiveView?> build() async => view;
}
