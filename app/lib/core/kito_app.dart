import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/router/app_router.dart';

class KitoApp extends ConsumerWidget {
  const new({super.key, required this.baseUrl});

  final String baseUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Kito',
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
