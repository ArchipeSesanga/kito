import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kito/core/kito_app.dart';


void main() {
  // Returns 'dev', 'prod', etc. based on the --flavor flag
  const currentFlavor = appFlavor;

  final baseUrl = currentFlavor == 'dev'
      ? 'http://localhost:5017'
      : 'https://productionAPI.com'; // replace once the API is deployed

  runApp(KitoApp(baseUrl: baseUrl));
}
