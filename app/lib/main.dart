import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/kito_app.dart';

void main() {
  // Returns 'dev', 'prod', etc. based on the --flavor flag
  const currentFlavor = appFlavor;

  final baseUrl = currentFlavor == 'dev'
      ? 'http://localhost:5017'
      : 'https://productionAPI.com'; // replace once the API is deployed

  runApp(
    // Riverpod needs this around the whole app.
    ProviderScope(
      overrides: [apiBaseUrlProvider.overrideWithValue(baseUrl)],
      child: KitoApp(baseUrl: baseUrl),
    ),
  );
}
