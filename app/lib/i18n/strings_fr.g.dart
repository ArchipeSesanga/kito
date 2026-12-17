///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsFr with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key);

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$common$fr common = _Translations$common$fr._(_root);
	@override late final _Translations$nav$fr nav = _Translations$nav$fr._(_root);
	@override late final _Translations$auth$fr auth = _Translations$auth$fr._(_root);
	@override late final _Translations$account$fr account = _Translations$account$fr._(_root);
}

// Path: common
class _Translations$common$fr implements Translations$common$en {
	_Translations$common$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get add => 'Ajouter';
	@override String get cancel => 'Annuler';
	@override String get save => 'Enregistrer';
	@override String get remove => 'Retirer';
	@override String get tryAgain => 'Réessayer';
	@override String inProgress({required Object label}) => '${label} : en cours';
	@override String get needsSignal => 'Connexion nécessaire';
	@override String get cantConnect => 'Connexion au serveur impossible';
	@override String get noConnection => 'Pas de connexion à Kito. Vérifiez votre accès à Internet.';
	@override String get tooManyTries => 'Trop de tentatives. Patientez une minute, puis réessayez.';
	@override String get logInAgain => 'Veuillez vous reconnecter.';
	@override String get somethingWrong => 'Une erreur s\'est produite. Réessayez.';
	@override List<String> get weekdays => [
		'lun.',
		'mar.',
		'mer.',
		'jeu.',
		'ven.',
		'sam.',
		'dim.',
	];
	@override List<String> get months => [
		'janv.',
		'févr.',
		'mars',
		'avr.',
		'mai',
		'juin',
		'juil.',
		'août',
		'sept.',
		'oct.',
		'nov.',
		'déc.',
	];
}

// Path: nav
class _Translations$nav$fr implements Translations$nav$en {
	_Translations$nav$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get home => 'Accueil';
	@override String get addDelegate => 'Délégués';
	@override String get messages => 'Messages';
	@override String get account => 'Compte';
	@override String get register => 'Présences';
	@override String get scan => 'Scanner';
	@override String get manage => 'Gestion';
}

// Path: auth
class _Translations$auth$fr implements Translations$auth$en {
	_Translations$auth$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get email => 'E-mail';
	@override String get password => 'Mot de passe';
	@override String get confirmPassword => 'Confirmer le mot de passe';
	@override String get showPassword => 'Afficher le mot de passe';
	@override String get hidePassword => 'Masquer le mot de passe';
	@override String get fullName => 'Nom complet';
	@override String get appIdHint => 'Identifiant Kito (ex. thandi1)';
	@override String get login => 'Se connecter';
	@override String get signUp => 'S\'inscrire';
	@override String get goToSignUp => 'Pas encore de compte ? S\'inscrire';
	@override String get goToLogin => 'Déjà un compte ? Se connecter';
	@override String get or => 'ou';
	@override String get continueWithGoogle => 'Continuer avec Google';
	@override String get continueWithApple => 'Continuer avec Apple';
	@override String get enterNameAndAppId => 'Veuillez saisir votre nom et un identifiant Kito.';
	@override String get enterEmailAndPassword => 'Veuillez saisir votre e-mail et votre mot de passe.';
	@override String get passwordsDontMatch => 'Les mots de passe ne correspondent pas.';
	@override String get profileNotSaved => 'Impossible d\'enregistrer votre profil.';
	@override String get loginWithoutProfile => 'Votre compte a été créé, mais votre profil n\'a pas été enregistré.';
	@override String get profileInvalid => 'Vérifiez votre nom et votre identifiant Kito. L\'identifiant doit contenir de 3 à 30 lettres ou chiffres.';
	@override String get profileTaken => 'Cet identifiant Kito ou cet e-mail est déjà utilisé. Essayez-en un autre.';
	@override late final _Translations$auth$errors$fr errors = _Translations$auth$errors$fr._(_root);
}

// Path: account
class _Translations$account$fr implements Translations$account$en {
	_Translations$account$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get language => 'Langue';
}

// Path: auth.errors
class _Translations$auth$errors$fr implements Translations$auth$errors$en {
	_Translations$auth$errors$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get invalidEmail => 'L\'adresse e-mail n\'est pas valable.';
	@override String get userDisabled => 'Ce compte a été désactivé.';
	@override String get userNotFound => 'Aucun compte trouvé avec cet e-mail.';
	@override String get wrongPassword => 'E-mail ou mot de passe incorrect. Veuillez réessayer.';
	@override String get tooManyRequests => 'Trop de tentatives. Veuillez réessayer plus tard.';
	@override String get sessionExpired => 'Votre session a expiré. Veuillez vous reconnecter.';
	@override String get noInternet => 'Pas de connexion Internet. Vérifiez votre réseau.';
	@override String get emailInUse => 'Cet e-mail est déjà utilisé. Essayez de vous connecter.';
	@override String get weakPassword => 'Le mot de passe doit contenir au moins 6 caractères.';
	@override String get notAllowed => 'Ce mode de connexion n\'est pas activé.';
	@override String get googleFailed => 'Impossible de se connecter avec Google. Veuillez réessayer.';
	@override String get unknown => 'Une erreur s\'est produite. Veuillez réessayer.';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.add' => 'Ajouter',
			'common.cancel' => 'Annuler',
			'common.save' => 'Enregistrer',
			'common.remove' => 'Retirer',
			'common.tryAgain' => 'Réessayer',
			'common.inProgress' => ({required Object label}) => '${label} : en cours',
			'common.needsSignal' => 'Connexion nécessaire',
			'common.cantConnect' => 'Connexion au serveur impossible',
			'common.noConnection' => 'Pas de connexion à Kito. Vérifiez votre accès à Internet.',
			'common.tooManyTries' => 'Trop de tentatives. Patientez une minute, puis réessayez.',
			'common.logInAgain' => 'Veuillez vous reconnecter.',
			'common.somethingWrong' => 'Une erreur s\'est produite. Réessayez.',
			'common.weekdays.0' => 'lun.',
			'common.weekdays.1' => 'mar.',
			'common.weekdays.2' => 'mer.',
			'common.weekdays.3' => 'jeu.',
			'common.weekdays.4' => 'ven.',
			'common.weekdays.5' => 'sam.',
			'common.weekdays.6' => 'dim.',
			'common.months.0' => 'janv.',
			'common.months.1' => 'févr.',
			'common.months.2' => 'mars',
			'common.months.3' => 'avr.',
			'common.months.4' => 'mai',
			'common.months.5' => 'juin',
			'common.months.6' => 'juil.',
			'common.months.7' => 'août',
			'common.months.8' => 'sept.',
			'common.months.9' => 'oct.',
			'common.months.10' => 'nov.',
			'common.months.11' => 'déc.',
			'nav.home' => 'Accueil',
			'nav.addDelegate' => 'Délégués',
			'nav.messages' => 'Messages',
			'nav.account' => 'Compte',
			'nav.register' => 'Présences',
			'nav.scan' => 'Scanner',
			'nav.manage' => 'Gestion',
			'auth.email' => 'E-mail',
			'auth.password' => 'Mot de passe',
			'auth.confirmPassword' => 'Confirmer le mot de passe',
			'auth.showPassword' => 'Afficher le mot de passe',
			'auth.hidePassword' => 'Masquer le mot de passe',
			'auth.fullName' => 'Nom complet',
			'auth.appIdHint' => 'Identifiant Kito (ex. thandi1)',
			'auth.login' => 'Se connecter',
			'auth.signUp' => 'S\'inscrire',
			'auth.goToSignUp' => 'Pas encore de compte ? S\'inscrire',
			'auth.goToLogin' => 'Déjà un compte ? Se connecter',
			'auth.or' => 'ou',
			'auth.continueWithGoogle' => 'Continuer avec Google',
			'auth.continueWithApple' => 'Continuer avec Apple',
			'auth.enterNameAndAppId' => 'Veuillez saisir votre nom et un identifiant Kito.',
			'auth.enterEmailAndPassword' => 'Veuillez saisir votre e-mail et votre mot de passe.',
			'auth.passwordsDontMatch' => 'Les mots de passe ne correspondent pas.',
			'auth.profileNotSaved' => 'Impossible d\'enregistrer votre profil.',
			'auth.loginWithoutProfile' => 'Votre compte a été créé, mais votre profil n\'a pas été enregistré.',
			'auth.profileInvalid' => 'Vérifiez votre nom et votre identifiant Kito. L\'identifiant doit contenir de 3 à 30 lettres ou chiffres.',
			'auth.profileTaken' => 'Cet identifiant Kito ou cet e-mail est déjà utilisé. Essayez-en un autre.',
			'auth.errors.invalidEmail' => 'L\'adresse e-mail n\'est pas valable.',
			'auth.errors.userDisabled' => 'Ce compte a été désactivé.',
			'auth.errors.userNotFound' => 'Aucun compte trouvé avec cet e-mail.',
			'auth.errors.wrongPassword' => 'E-mail ou mot de passe incorrect. Veuillez réessayer.',
			'auth.errors.tooManyRequests' => 'Trop de tentatives. Veuillez réessayer plus tard.',
			'auth.errors.sessionExpired' => 'Votre session a expiré. Veuillez vous reconnecter.',
			'auth.errors.noInternet' => 'Pas de connexion Internet. Vérifiez votre réseau.',
			'auth.errors.emailInUse' => 'Cet e-mail est déjà utilisé. Essayez de vous connecter.',
			'auth.errors.weakPassword' => 'Le mot de passe doit contenir au moins 6 caractères.',
			'auth.errors.notAllowed' => 'Ce mode de connexion n\'est pas activé.',
			'auth.errors.googleFailed' => 'Impossible de se connecter avec Google. Veuillez réessayer.',
			'auth.errors.unknown' => 'Une erreur s\'est produite. Veuillez réessayer.',
			'account.language' => 'Langue',
			_ => null,
		};
	}
}
