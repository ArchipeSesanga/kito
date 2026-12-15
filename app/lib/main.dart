import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);


  // Returns 'dev', 'prod', etc. based on the --flavor flag
  const currentFlavor = appFlavor;

  final baseUrl = currentFlavor == 'dev'
      ? 'http://localhost:5017'
      : 'https://kito-api-archipe-a7htbyajcpgpb9db.southafricanorth-01.azurewebsites.net'; // the API on Azure

  runApp(
    // Riverpod needs this around the whole app.
    ProviderScope(
      overrides: [apiBaseUrlProvider.overrideWithValue(baseUrl)],
      child: KitoApp(baseUrl: baseUrl),
    ),
  );
}
