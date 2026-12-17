import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/router/app_router.dart';
import 'package:kito/i18n/strings.g.dart';

/// Switches off Android's back button and back gesture.
class _IgnoreAndroidBack extends RootBackButtonDispatcher {
  // "true" says the press has been dealt with, so nothing happens
  @override
  Future<bool> didPopRoute() async => true;
}

final _ignoreAndroidBack = _IgnoreAndroidBack();

class KitoApp extends ConsumerWidget {
  const new({super.key, required this.baseUrl});

  final String baseUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Kito',
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      // Flutter's own texts too, like the date picker
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // The router's parts are passed one by one, instead of as routerConfig,
      // so that our own back button handling can be used
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      backButtonDispatcher: _ignoreAndroidBack,
      // Newer Android only sends "back" to the app if the app asks for it
      onNavigationNotification: (_) {
        SystemNavigator.setFrameworkHandlesBack(true);
        return true;
      },
    );
  }
}
