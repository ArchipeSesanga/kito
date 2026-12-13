import 'package:flutter/material.dart';
import 'package:kito/core/router/app_router.dart';

class KitoApp extends StatelessWidget {
  const new({super.key, required this.baseUrl});

  final String baseUrl;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(title: 'Kito', routerConfig: appRouter);
  }
}
