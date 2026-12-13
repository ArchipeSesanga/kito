import 'package:flutter/material.dart';
import 'package:kito/Presentation/auth/views/login.dart';
import 'package:kito/Presentation/auth/views/signup.dart';
import 'package:kito/Presentation/home/views/home.dart';

class KitoApp extends StatelessWidget {
  const new({super.key, required this.baseUrl});

  final String baseUrl;

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Kito',
      home: Home(),
    );
  }
}