import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/core/language/language_settings.dart';
import 'package:kito/firebase_options.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:kito/core/monitoring/sentry_scrubber.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:kito/core/monitoring/sensitive_names.dart';

/// Where crash reports are sent. Not a password: it can only SEND reports.
const _sentryDsn =
    'https://1194e49695715d2676b7c44cda53c232@o4512486933397504.ingest.de.sentry.io/4512611476963408';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // English or French, before the first screen is drawn
  await loadSavedLanguage();

  // 'dev' or 'prod', from the --flavor flag
  const currentFlavor = appFlavor;

  final baseUrl = currentFlavor == 'dev'
      ? 'http://localhost:5017'
      : 'https://kito-api-archipe-a7htbyajcpgpb9db.southafricanorth-01.azurewebsites.net'; // the API on Azure

  await SentryFlutter.init(
    (options) {
      options.dsn = _sentryDsn;
      options.environment = currentFlavor ?? 'unknown'; // so dev errors don't mix with real ones

      // POPIA: never add personal data automatically
      options.sendDefaultPii = false;   // no IP address, no request headers
      options.attachScreenshot = false; // a screenshot could show children's names
      options.attachViewHierarchy = false; // it lists the text on screen
      options.tracesSampleRate = 0;     // errors only, no performance tracking

      // Every report goes through our scrubber BEFORE it leaves the phone
      options.beforeSend = (event, hint) =>
          scrubSentryEvent(event, SensitiveNames.current);
    },
    appRunner: () => runApp(
      SentryWidget(
        // Riverpod needs this around the whole app.
        child: ProviderScope(
          overrides: [apiBaseUrlProvider.overrideWithValue(baseUrl)],
          // Rebuilds the screens when the language changes
          child: TranslationProvider(child: KitoApp(baseUrl: baseUrl)),
        ),
      ),
    ),
  );
}