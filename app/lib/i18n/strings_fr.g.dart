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
	@override late final _Translations$home$fr home = _Translations$home$fr._(_root);
	@override late final _Translations$collectors$fr collectors = _Translations$collectors$fr._(_root);
	@override late final _Translations$add$fr add = _Translations$add$fr._(_root);
	@override late final _Translations$pickupCode$fr pickupCode = _Translations$pickupCode$fr._(_root);
	@override late final _Translations$pickup$fr pickup = _Translations$pickup$fr._(_root);
	@override late final _Translations$qr$fr qr = _Translations$qr$fr._(_root);
	@override late final _Translations$register$fr register = _Translations$register$fr._(_root);
	@override late final _Translations$manage$fr manage = _Translations$manage$fr._(_root);
	@override late final _Translations$messages$fr messages = _Translations$messages$fr._(_root);
	@override late final _Translations$account$fr account = _Translations$account$fr._(_root);
	@override late final _Translations$profilePicture$fr profilePicture = _Translations$profilePicture$fr._(_root);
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

// Path: home
class _Translations$home$fr implements Translations$home$en {
	_Translations$home$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get toFetch => 'À récupérer';
	@override String get myChildren => 'Mes enfants';
	@override String get requests => 'Demandes';
	@override String get noOneToFetch => 'Aucun enfant à récupérer';
	@override String until({required Object time}) => 'Jusqu\'à ${time}';
	@override String get noChildren => 'Aucun enfant pour l\'instant';
	@override String get couldNotLoad => 'Impossible de charger cette liste';
	@override String get checkedIn => 'Arrivée';
	@override String get checkedOut => 'Départ';
	@override String get notLinkedTitle => 'Aucune crèche n\'est encore liée à votre compte';
	@override String get notLinkedExplain => 'Vous avez un enfant à la crèche ? Donnez votre identifiant Kito à la crèche pour qu\'elle puisse vous ajouter.';
	@override String get yourAppId => 'Votre identifiant Kito';
	@override String get copy => 'Copier';
	@override String get appIdCopied => 'Identifiant copié';
	@override String get checkAgain => 'Vérifier à nouveau';
	@override String get stillNotLinked => 'Aucune crèche liée pour l\'instant. Réessayez plus tard.';
	@override String get couldNotCheck => 'Vérification impossible. Vérifiez votre connexion Internet.';
}

// Path: collectors
class _Translations$collectors$fr implements Translations$collectors$en {
	_Translations$collectors$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get wantsToAddYou => 'souhaite vous ajouter comme délégué';
	@override String asksToCollect({required Object child}) => 'vous demande de récupérer ${child}';
	@override String trustedRequestLabel({required Object name}) => 'Demande de ${name} pour que vous soyez son délégué';
	@override String collectRequestLabel({required Object name, required Object child}) => 'Demande de ${name} pour récupérer ${child}';
	@override String get approve => 'Accepter';
	@override String get decline => 'Refuser';
	@override String get none => 'Aucune demande pour l\'instant';
	@override String get alreadyAnswered => 'Vous avez déjà répondu à cette demande.';
	@override String get requestGone => 'Cette demande n\'existe plus.';
	@override String get sentJustNow => 'Envoyée à l\'instant';
	@override String sentMinutesAgo({required Object minutes}) => 'Envoyée il y a ${minutes} min';
	@override String sentToday({required Object time}) => 'Envoyée aujourd\'hui à ${time}';
	@override String sentYesterday({required Object time}) => 'Envoyée hier à ${time}';
	@override String sentOn({required Object date, required Object time}) => 'Envoyée le ${date} à ${time}';
}

// Path: add
class _Translations$add$fr implements Translations$add$en {
	_Translations$add$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajouter un délégué';
	@override String get explain => 'Une personne de confiance, avec un compte Kito, qui peut récupérer vos enfants.';
	@override String get myDelegates => 'Mes délégués';
	@override String get noDelegates => 'Aucun délégué pour l\'instant';
	@override String get couldNotLoad => 'Impossible de charger vos délégués';
	@override String get appIdOrEmail => 'Identifiant Kito ou e-mail';
	@override String get enterAppIdOrEmail => 'Saisissez son identifiant Kito ou son e-mail.';
	@override String get noMatch => 'Aucun utilisateur Kito trouvé avec cet identifiant ou cet e-mail.';
	@override String get find => 'Rechercher';
	@override String get sendInvite => 'Envoyer l\'invitation';
	@override String get notThem => 'Ce n\'est pas cette personne';
	@override String get onlyParents => 'Seuls les parents peuvent ajouter des délégués.';
	@override String get searchFailed => 'Recherche impossible pour le moment';
	@override String get inviteFailed => 'Impossible d\'envoyer l\'invitation';
	@override String get accepted => 'Accepté';
	@override String get pending => 'En attente de sa réponse';
	@override String get emailOnly => 'Reçoit les codes par e-mail';
	@override String get declined => 'Refusé';
}

// Path: pickupCode
class _Translations$pickupCode$fr implements Translations$pickupCode$en {
	_Translations$pickupCode$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Code de récupération';
	@override String get newCode => 'Nouveau code de récupération';
	@override String get whoCollects => 'Qui vient chercher l\'enfant ?';
	@override String get me => 'Moi';
	@override String get day => 'Jour';
	@override String get from => 'À partir de';
	@override String get until => 'Jusqu\'à';
	@override String get create => 'Créer le code';
	@override String get endAfterStart => 'L\'heure de fin doit être après l\'heure de début.';
	@override String get timePassed => 'Cette heure est déjà passée aujourd\'hui. Choisissez une heure de fin plus tardive.';
	@override String get checkTimes => 'Vérifiez le jour et les heures, puis réessayez.';
	@override String get notAccepted => 'Cette personne doit accepter votre demande avant de pouvoir recevoir un code.';
	@override String get notFound => 'Cet enfant ou cette personne est introuvable. Revenez en arrière et réessayez.';
	@override String get createFailed => 'Impossible de créer le code';
	@override String get couldNotLoad => 'Impossible de charger ce code';
	@override String get noLongerUsable => 'Ce code ne peut plus être utilisé';
	@override String get backupCode => 'Code de secours';
	@override String qrLabel({required Object name}) => 'QR code de récupération pour ${name}';
	@override String validUntil({required Object time}) => 'Valable jusqu\'à ${time}';
}

// Path: pickup
class _Translations$pickup$fr implements Translations$pickup$en {
	_Translations$pickup$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get validTitle => 'Code valable';
	@override String get checkId => 'Vérifiez que sa pièce d\'identité correspond à ce nom avant de remettre l\'enfant';
	@override String get valid => 'Valable';
	@override String get namedOnCode => 'Nom indiqué sur le code de récupération';
	@override String get photo => 'Photo';
	@override String get collector => 'Délégué';
	@override String get child => 'Enfant';
	@override String get childNotOnPhone => 'Pas encore sur ce téléphone';
	@override String todayUntil({required Object time}) => 'Aujourd\'hui jusqu\'à ${time}';
	@override String get checked => 'Vérifié';
	@override String get onThisPhone => 'Sur ce téléphone, hors ligne';
	@override String get outOfDate => 'La liste des enfants n\'est plus à jour : veuillez synchroniser';
	@override String get idChecked => 'J\'ai vérifié sa pièce d\'identité';
	@override String get confirmRelease => 'Confirmer la remise';
	@override String released({required Object name}) => 'Enfant remis à ${name}';
	@override String get notSaved => 'La remise n\'a pas été enregistrée. Réessayez.';
	@override String get scanAgain => 'Scanner à nouveau';
	@override String get refused => 'Refusé';
	@override String get doNotRelease => 'Ne remettez pas l\'enfant';
	@override String dateAtTime({required Object date, required Object time}) => '${date} à ${time}';
	@override late final _Translations$pickup$reasons$fr reasons = _Translations$pickup$reasons$fr._(_root);
}

// Path: qr
class _Translations$qr$fr implements Translations$qr$en {
	_Translations$qr$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Scanner un code de récupération';
	@override String get explain => 'Dirigez l\'appareil photo vers le QR code que le délégué vous montre.';
	@override String get cameraDenied => 'Kito n\'est pas autorisé à utiliser l\'appareil photo. Autorisez-le dans les réglages du téléphone ou appelez le parent.';
	@override String get cameraFailed => 'L\'appareil photo n\'a pas pu démarrer. Appelez le parent.';
	@override String get enterManually => 'Saisir le code à la main';
	@override String get checkCode => 'Vérifier le code';
}

// Path: register
class _Translations$register$fr implements Translations$register$en {
	_Translations$register$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Présences';
	@override String get allClasses => 'Toutes les classes';
	@override String get noneSynced => 'Aucun enfant synchronisé. Tirez vers le bas pour synchroniser.';
	@override String get noMatch => 'Aucun enfant ne correspond à ces filtres.';
	@override String get here => 'À la crèche';
	@override String hereSince({required Object time}) => 'À la crèche depuis ${time}';
	@override String get leftToday => 'Départ aujourd\'hui';
	@override String leftAt({required Object time}) => 'Départ à ${time}';
	@override String get notHere => 'Pas encore là';
	@override String get goneHome => 'Départ fait';
	@override String get checkIn => 'Arrivée';
	@override String get checkOut => 'Départ';
	@override String get notSynced => 'Pas encore synchronisé';
	@override String get offlineNotSynced => 'Hors ligne · pas encore synchronisé';
	@override String syncedAt({required Object time}) => 'Synchronisé à ${time}';
	@override String offlineSyncedAt({required Object time}) => 'Hors ligne · synchronisé à ${time}';
	@override String get alertTitle => 'Une récupération est à vérifier';
	@override String get alertUnknownChild => 'Un enfant qui n\'est pas sur ce téléphone';
	@override String get alertAlreadyUsed => 'Un autre téléphone avait déjà utilisé ce code.';
	@override String get alertCancelled => 'Le parent avait annulé ce code.';
	@override String get alertOther => 'La crèche doit vérifier cette récupération.';
	@override String get dismiss => 'Fermer';
}

// Path: manage
class _Translations$manage$fr implements Translations$manage$en {
	_Translations$manage$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get users => 'Utilisateurs';
	@override String get families => 'Familles';
	@override String get addParentAndChild => 'Ajouter un parent et un enfant';
	@override String get stepParent => '1. Parent';
	@override String get stepChild => '2. Enfant';
	@override String get change => 'Changer';
	@override String get firstName => 'Prénom';
	@override String get lastName => 'Nom de famille';
	@override String get className => 'Classe';
	@override String get childAdded => 'Enfant ajouté';
	@override String linkParentTo({required Object name}) => 'Associer un autre parent à ${name}';
	@override String get parentLinked => 'Parent associé';
	@override String get linkAnotherParent => 'Associer un parent';
	@override String get addAnotherChild => 'Ajouter un autre enfant';
	@override String get noFamilies => 'Aucune famille pour l\'instant.';
	@override String get findParent => 'Rechercher le parent';
	@override String get nameOrAppId => 'Nom ou identifiant Kito';
	@override String get nobodyFound => 'Personne n\'a été trouvé. Il faut d\'abord un compte Kito.';
	@override String get typeMore => 'Précisez le nom pour voir d\'autres personnes.';
	@override String get search => 'Rechercher par nom ou identifiant';
	@override String get filterAll => 'Tous';
	@override String get filterParents => 'Parents';
	@override String get staff => 'Personnel';
	@override String get notLinked => 'Non liés';
	@override String get parent => 'Parent';
	@override String get nobodyHere => 'Personne pour l\'instant.';
	@override String childCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} enfant',
		other: '${n} enfants',
	);
	@override String get addChildForUser => 'Ajouter un enfant pour cette personne';
	@override String get sendMessage => 'Envoyer un message';
	@override String messageTo({required Object name}) => 'Message à ${name}';
	@override String get messageHint => 'Cette personne verra un message de Kito';
	@override String get writeFirst => 'Écrivez d\'abord un message.';
	@override String get send => 'Envoyer';
	@override String get sending => 'Envoi…';
	@override String messageSent({required Object name}) => 'Message envoyé à ${name}';
	@override String get removeFromKito => 'Retirer de Kito';
	@override String removeQuestion({required Object name}) => 'Retirer ${name} de Kito ?';
	@override String get removeExplain => 'Ses enfants restent à la crèche. Ce parent ne les verra plus, et ses codes de récupération encore valables seront annulés.';
	@override String get removed => 'Parent retiré de Kito';
	@override String get makeStaff => 'Ajouter au personnel';
	@override String nowStaff({required Object name}) => '${name} fait maintenant partie du personnel';
	@override String get removeStaff => 'Retirer du personnel';
	@override String noLongerStaff({required Object name}) => '${name} ne fait plus partie du personnel';
	@override String get notFound => 'Introuvable. Tirez vers le bas pour actualiser.';
	@override String get checkInput => 'Vérifiez votre saisie, puis réessayez.';
	@override String get ownRoles => 'Vous ne pouvez pas retirer vos propres rôles';
}

// Path: messages
class _Translations$messages$fr implements Translations$messages$en {
	_Translations$messages$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get none => 'Aucun message pour l\'instant';
	@override String get couldNotLoad => 'Impossible de charger vos messages';
}

// Path: account
class _Translations$account$fr implements Translations$account$en {
	_Translations$account$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get language => 'Langue';
	@override String get couldNotLoad => 'Impossible de charger votre profil';
	@override String get teacherView => 'Vue éducateur';
	@override String get teacherViewExplain => 'Présences et scanner à la place des écrans pour les parents';
	@override String get yourCentres => 'Vos crèches';
	@override String youAre({required Object role}) => 'Votre rôle : ${role}';
	@override String get teacher => 'Éducateur';
	@override String get parent => 'Parent';
	@override String get currentView => 'Vue actuelle';
	@override String get logOut => 'Se déconnecter';
	@override String get loggingOut => 'Déconnexion…';
	@override String get unsentTitle => 'Tout n\'a pas encore été envoyé';
	@override String unsent({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Des arrivées, départs ou récupérations pour ${n} enfant sont uniquement sur ce téléphone. Si vous vous déconnectez maintenant, ils seront perdus.\n\nConnectez-vous à Internet et réessayez.',
		other: 'Des arrivées, départs ou récupérations pour ${n} enfants sont uniquement sur ce téléphone. Si vous vous déconnectez maintenant, ils seront perdus.\n\nConnectez-vous à Internet et réessayez.',
	);
	@override String get stayLoggedIn => 'Rester connecté';
	@override String get logOutAnyway => 'Se déconnecter quand même';
	@override String get verifyTitle => 'Vérifiez votre e-mail';
	@override String get verifyExplain => 'Les autres parents ne peuvent vous ajouter comme délégué qu\'une fois votre e-mail vérifié.';
	@override String get sendVerification => 'Envoyer l\'e-mail de vérification';
	@override String get haveVerified => 'J\'ai vérifié mon e-mail';
	@override String get verificationSent => 'E-mail envoyé. Touchez le lien qu\'il contient, puis revenez ici.';
	@override String get notVerified => 'Pas encore vérifié. Touchez d\'abord le lien dans l\'e-mail.';
	@override String get finishTitle => 'Complétez votre profil';
	@override String get finishExplain => 'Choisissez un identifiant Kito. Votre crèche l\'utilise pour vous trouver.';
}

// Path: profilePicture
class _Translations$profilePicture$fr implements Translations$profilePicture$en {
	_Translations$profilePicture$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get change => 'Changer votre photo';
	@override String get takePhoto => 'Prendre une photo';
	@override String get fromGallery => 'Choisir dans la galerie';
	@override String get remove => 'Supprimer la photo';
	@override String get notUsable => 'Cette photo n\'a pas pu être utilisée.';
	@override String get notChanged => 'Votre photo n\'a pas été changée. Vérifiez que Kito peut utiliser votre appareil photo et vos photos.';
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

// Path: pickup.reasons
class _Translations$pickup$reasons$fr implements Translations$pickup$reasons$en {
	_Translations$pickup$reasons$fr._(this._root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get notSynced => 'Ce téléphone n\'a pas été synchronisé récemment. Synchronisez dans l\'onglet Présences ou appelez le parent.';
	@override String get invalidCode => 'Ce n\'est pas un vrai code de récupération Kito.';
	@override String get expired => 'Ce code a expiré.';
	@override String validFrom({required Object start}) => 'Ce code n\'est valable qu\'à partir de : ${start}.';
	@override String get notYetValid => 'Ce code n\'est pas encore valable.';
	@override String get wrongCentre => 'Ce code est destiné à une autre crèche.';
	@override String get cancelled => 'Le parent a annulé ce code.';
	@override String get alreadyUsed => 'Ce code a déjà été utilisé sur ce téléphone.';
	@override String get typedCode => 'Les codes saisis à la main ne peuvent pas encore être vérifiés. Scannez le QR code ou appelez le parent.';
	@override String get cannotCheck => 'Ce téléphone ne peut pas vérifier les codes. Appelez le parent.';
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
			'home.toFetch' => 'À récupérer',
			'home.myChildren' => 'Mes enfants',
			'home.requests' => 'Demandes',
			'home.noOneToFetch' => 'Aucun enfant à récupérer',
			'home.until' => ({required Object time}) => 'Jusqu\'à ${time}',
			'home.noChildren' => 'Aucun enfant pour l\'instant',
			'home.couldNotLoad' => 'Impossible de charger cette liste',
			'home.checkedIn' => 'Arrivée',
			'home.checkedOut' => 'Départ',
			'home.notLinkedTitle' => 'Aucune crèche n\'est encore liée à votre compte',
			'home.notLinkedExplain' => 'Vous avez un enfant à la crèche ? Donnez votre identifiant Kito à la crèche pour qu\'elle puisse vous ajouter.',
			'home.yourAppId' => 'Votre identifiant Kito',
			'home.copy' => 'Copier',
			'home.appIdCopied' => 'Identifiant copié',
			'home.checkAgain' => 'Vérifier à nouveau',
			'home.stillNotLinked' => 'Aucune crèche liée pour l\'instant. Réessayez plus tard.',
			'home.couldNotCheck' => 'Vérification impossible. Vérifiez votre connexion Internet.',
			'collectors.wantsToAddYou' => 'souhaite vous ajouter comme délégué',
			'collectors.asksToCollect' => ({required Object child}) => 'vous demande de récupérer ${child}',
			'collectors.trustedRequestLabel' => ({required Object name}) => 'Demande de ${name} pour que vous soyez son délégué',
			'collectors.collectRequestLabel' => ({required Object name, required Object child}) => 'Demande de ${name} pour récupérer ${child}',
			'collectors.approve' => 'Accepter',
			'collectors.decline' => 'Refuser',
			'collectors.none' => 'Aucune demande pour l\'instant',
			'collectors.alreadyAnswered' => 'Vous avez déjà répondu à cette demande.',
			'collectors.requestGone' => 'Cette demande n\'existe plus.',
			'collectors.sentJustNow' => 'Envoyée à l\'instant',
			'collectors.sentMinutesAgo' => ({required Object minutes}) => 'Envoyée il y a ${minutes} min',
			'collectors.sentToday' => ({required Object time}) => 'Envoyée aujourd\'hui à ${time}',
			'collectors.sentYesterday' => ({required Object time}) => 'Envoyée hier à ${time}',
			'collectors.sentOn' => ({required Object date, required Object time}) => 'Envoyée le ${date} à ${time}',
			'add.title' => 'Ajouter un délégué',
			'add.explain' => 'Une personne de confiance, avec un compte Kito, qui peut récupérer vos enfants.',
			'add.myDelegates' => 'Mes délégués',
			'add.noDelegates' => 'Aucun délégué pour l\'instant',
			'add.couldNotLoad' => 'Impossible de charger vos délégués',
			'add.appIdOrEmail' => 'Identifiant Kito ou e-mail',
			'add.enterAppIdOrEmail' => 'Saisissez son identifiant Kito ou son e-mail.',
			'add.noMatch' => 'Aucun utilisateur Kito trouvé avec cet identifiant ou cet e-mail.',
			'add.find' => 'Rechercher',
			'add.sendInvite' => 'Envoyer l\'invitation',
			'add.notThem' => 'Ce n\'est pas cette personne',
			'add.onlyParents' => 'Seuls les parents peuvent ajouter des délégués.',
			'add.searchFailed' => 'Recherche impossible pour le moment',
			'add.inviteFailed' => 'Impossible d\'envoyer l\'invitation',
			'add.accepted' => 'Accepté',
			'add.pending' => 'En attente de sa réponse',
			'add.emailOnly' => 'Reçoit les codes par e-mail',
			'add.declined' => 'Refusé',
			'pickupCode.title' => 'Code de récupération',
			'pickupCode.newCode' => 'Nouveau code de récupération',
			'pickupCode.whoCollects' => 'Qui vient chercher l\'enfant ?',
			'pickupCode.me' => 'Moi',
			'pickupCode.day' => 'Jour',
			'pickupCode.from' => 'À partir de',
			'pickupCode.until' => 'Jusqu\'à',
			'pickupCode.create' => 'Créer le code',
			'pickupCode.endAfterStart' => 'L\'heure de fin doit être après l\'heure de début.',
			'pickupCode.timePassed' => 'Cette heure est déjà passée aujourd\'hui. Choisissez une heure de fin plus tardive.',
			'pickupCode.checkTimes' => 'Vérifiez le jour et les heures, puis réessayez.',
			'pickupCode.notAccepted' => 'Cette personne doit accepter votre demande avant de pouvoir recevoir un code.',
			'pickupCode.notFound' => 'Cet enfant ou cette personne est introuvable. Revenez en arrière et réessayez.',
			'pickupCode.createFailed' => 'Impossible de créer le code',
			'pickupCode.couldNotLoad' => 'Impossible de charger ce code',
			'pickupCode.noLongerUsable' => 'Ce code ne peut plus être utilisé',
			'pickupCode.backupCode' => 'Code de secours',
			'pickupCode.qrLabel' => ({required Object name}) => 'QR code de récupération pour ${name}',
			'pickupCode.validUntil' => ({required Object time}) => 'Valable jusqu\'à ${time}',
			'pickup.validTitle' => 'Code valable',
			'pickup.checkId' => 'Vérifiez que sa pièce d\'identité correspond à ce nom avant de remettre l\'enfant',
			'pickup.valid' => 'Valable',
			'pickup.namedOnCode' => 'Nom indiqué sur le code de récupération',
			'pickup.photo' => 'Photo',
			'pickup.collector' => 'Délégué',
			'pickup.child' => 'Enfant',
			'pickup.childNotOnPhone' => 'Pas encore sur ce téléphone',
			'pickup.todayUntil' => ({required Object time}) => 'Aujourd\'hui jusqu\'à ${time}',
			'pickup.checked' => 'Vérifié',
			'pickup.onThisPhone' => 'Sur ce téléphone, hors ligne',
			'pickup.outOfDate' => 'La liste des enfants n\'est plus à jour : veuillez synchroniser',
			'pickup.idChecked' => 'J\'ai vérifié sa pièce d\'identité',
			'pickup.confirmRelease' => 'Confirmer la remise',
			'pickup.released' => ({required Object name}) => 'Enfant remis à ${name}',
			'pickup.notSaved' => 'La remise n\'a pas été enregistrée. Réessayez.',
			'pickup.scanAgain' => 'Scanner à nouveau',
			'pickup.refused' => 'Refusé',
			'pickup.doNotRelease' => 'Ne remettez pas l\'enfant',
			'pickup.dateAtTime' => ({required Object date, required Object time}) => '${date} à ${time}',
			'pickup.reasons.notSynced' => 'Ce téléphone n\'a pas été synchronisé récemment. Synchronisez dans l\'onglet Présences ou appelez le parent.',
			'pickup.reasons.invalidCode' => 'Ce n\'est pas un vrai code de récupération Kito.',
			'pickup.reasons.expired' => 'Ce code a expiré.',
			'pickup.reasons.validFrom' => ({required Object start}) => 'Ce code n\'est valable qu\'à partir de : ${start}.',
			'pickup.reasons.notYetValid' => 'Ce code n\'est pas encore valable.',
			'pickup.reasons.wrongCentre' => 'Ce code est destiné à une autre crèche.',
			'pickup.reasons.cancelled' => 'Le parent a annulé ce code.',
			'pickup.reasons.alreadyUsed' => 'Ce code a déjà été utilisé sur ce téléphone.',
			'pickup.reasons.typedCode' => 'Les codes saisis à la main ne peuvent pas encore être vérifiés. Scannez le QR code ou appelez le parent.',
			'pickup.reasons.cannotCheck' => 'Ce téléphone ne peut pas vérifier les codes. Appelez le parent.',
			'qr.title' => 'Scanner un code de récupération',
			'qr.explain' => 'Dirigez l\'appareil photo vers le QR code que le délégué vous montre.',
			'qr.cameraDenied' => 'Kito n\'est pas autorisé à utiliser l\'appareil photo. Autorisez-le dans les réglages du téléphone ou appelez le parent.',
			'qr.cameraFailed' => 'L\'appareil photo n\'a pas pu démarrer. Appelez le parent.',
			'qr.enterManually' => 'Saisir le code à la main',
			'qr.checkCode' => 'Vérifier le code',
			'register.title' => 'Présences',
			'register.allClasses' => 'Toutes les classes',
			'register.noneSynced' => 'Aucun enfant synchronisé. Tirez vers le bas pour synchroniser.',
			'register.noMatch' => 'Aucun enfant ne correspond à ces filtres.',
			'register.here' => 'À la crèche',
			'register.hereSince' => ({required Object time}) => 'À la crèche depuis ${time}',
			'register.leftToday' => 'Départ aujourd\'hui',
			'register.leftAt' => ({required Object time}) => 'Départ à ${time}',
			'register.notHere' => 'Pas encore là',
			'register.goneHome' => 'Départ fait',
			'register.checkIn' => 'Arrivée',
			'register.checkOut' => 'Départ',
			'register.notSynced' => 'Pas encore synchronisé',
			'register.offlineNotSynced' => 'Hors ligne · pas encore synchronisé',
			'register.syncedAt' => ({required Object time}) => 'Synchronisé à ${time}',
			'register.offlineSyncedAt' => ({required Object time}) => 'Hors ligne · synchronisé à ${time}',
			'register.alertTitle' => 'Une récupération est à vérifier',
			'register.alertUnknownChild' => 'Un enfant qui n\'est pas sur ce téléphone',
			'register.alertAlreadyUsed' => 'Un autre téléphone avait déjà utilisé ce code.',
			'register.alertCancelled' => 'Le parent avait annulé ce code.',
			'register.alertOther' => 'La crèche doit vérifier cette récupération.',
			'register.dismiss' => 'Fermer',
			'manage.users' => 'Utilisateurs',
			'manage.families' => 'Familles',
			'manage.addParentAndChild' => 'Ajouter un parent et un enfant',
			'manage.stepParent' => '1. Parent',
			'manage.stepChild' => '2. Enfant',
			'manage.change' => 'Changer',
			'manage.firstName' => 'Prénom',
			'manage.lastName' => 'Nom de famille',
			'manage.className' => 'Classe',
			'manage.childAdded' => 'Enfant ajouté',
			'manage.linkParentTo' => ({required Object name}) => 'Associer un autre parent à ${name}',
			'manage.parentLinked' => 'Parent associé',
			'manage.linkAnotherParent' => 'Associer un parent',
			'manage.addAnotherChild' => 'Ajouter un autre enfant',
			'manage.noFamilies' => 'Aucune famille pour l\'instant.',
			'manage.findParent' => 'Rechercher le parent',
			'manage.nameOrAppId' => 'Nom ou identifiant Kito',
			'manage.nobodyFound' => 'Personne n\'a été trouvé. Il faut d\'abord un compte Kito.',
			'manage.typeMore' => 'Précisez le nom pour voir d\'autres personnes.',
			'manage.search' => 'Rechercher par nom ou identifiant',
			'manage.filterAll' => 'Tous',
			'manage.filterParents' => 'Parents',
			'manage.staff' => 'Personnel',
			'manage.notLinked' => 'Non liés',
			'manage.parent' => 'Parent',
			'manage.nobodyHere' => 'Personne pour l\'instant.',
			'manage.childCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} enfant', other: '${n} enfants', ), 
			'manage.addChildForUser' => 'Ajouter un enfant pour cette personne',
			'manage.sendMessage' => 'Envoyer un message',
			'manage.messageTo' => ({required Object name}) => 'Message à ${name}',
			'manage.messageHint' => 'Cette personne verra un message de Kito',
			'manage.writeFirst' => 'Écrivez d\'abord un message.',
			'manage.send' => 'Envoyer',
			'manage.sending' => 'Envoi…',
			'manage.messageSent' => ({required Object name}) => 'Message envoyé à ${name}',
			'manage.removeFromKito' => 'Retirer de Kito',
			'manage.removeQuestion' => ({required Object name}) => 'Retirer ${name} de Kito ?',
			'manage.removeExplain' => 'Ses enfants restent à la crèche. Ce parent ne les verra plus, et ses codes de récupération encore valables seront annulés.',
			'manage.removed' => 'Parent retiré de Kito',
			'manage.makeStaff' => 'Ajouter au personnel',
			'manage.nowStaff' => ({required Object name}) => '${name} fait maintenant partie du personnel',
			'manage.removeStaff' => 'Retirer du personnel',
			'manage.noLongerStaff' => ({required Object name}) => '${name} ne fait plus partie du personnel',
			'manage.notFound' => 'Introuvable. Tirez vers le bas pour actualiser.',
			'manage.checkInput' => 'Vérifiez votre saisie, puis réessayez.',
			'manage.ownRoles' => 'Vous ne pouvez pas retirer vos propres rôles',
			'messages.none' => 'Aucun message pour l\'instant',
			'messages.couldNotLoad' => 'Impossible de charger vos messages',
			'account.language' => 'Langue',
			'account.couldNotLoad' => 'Impossible de charger votre profil',
			'account.teacherView' => 'Vue éducateur',
			'account.teacherViewExplain' => 'Présences et scanner à la place des écrans pour les parents',
			'account.yourCentres' => 'Vos crèches',
			'account.youAre' => ({required Object role}) => 'Votre rôle : ${role}',
			'account.teacher' => 'Éducateur',
			'account.parent' => 'Parent',
			'account.currentView' => 'Vue actuelle',
			'account.logOut' => 'Se déconnecter',
			'account.loggingOut' => 'Déconnexion…',
			'account.unsentTitle' => 'Tout n\'a pas encore été envoyé',
			'account.unsent' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Des arrivées, départs ou récupérations pour ${n} enfant sont uniquement sur ce téléphone. Si vous vous déconnectez maintenant, ils seront perdus.\n\nConnectez-vous à Internet et réessayez.', other: 'Des arrivées, départs ou récupérations pour ${n} enfants sont uniquement sur ce téléphone. Si vous vous déconnectez maintenant, ils seront perdus.\n\nConnectez-vous à Internet et réessayez.', ), 
			'account.stayLoggedIn' => 'Rester connecté',
			'account.logOutAnyway' => 'Se déconnecter quand même',
			'account.verifyTitle' => 'Vérifiez votre e-mail',
			'account.verifyExplain' => 'Les autres parents ne peuvent vous ajouter comme délégué qu\'une fois votre e-mail vérifié.',
			'account.sendVerification' => 'Envoyer l\'e-mail de vérification',
			'account.haveVerified' => 'J\'ai vérifié mon e-mail',
			'account.verificationSent' => 'E-mail envoyé. Touchez le lien qu\'il contient, puis revenez ici.',
			'account.notVerified' => 'Pas encore vérifié. Touchez d\'abord le lien dans l\'e-mail.',
			'account.finishTitle' => 'Complétez votre profil',
			'account.finishExplain' => 'Choisissez un identifiant Kito. Votre crèche l\'utilise pour vous trouver.',
			'profilePicture.change' => 'Changer votre photo',
			'profilePicture.takePhoto' => 'Prendre une photo',
			'profilePicture.fromGallery' => 'Choisir dans la galerie',
			'profilePicture.remove' => 'Supprimer la photo',
			'profilePicture.notUsable' => 'Cette photo n\'a pas pu être utilisée.',
			'profilePicture.notChanged' => 'Votre photo n\'a pas été changée. Vérifiez que Kito peut utiliser votre appareil photo et vos photos.',
			_ => null,
		};
	}
}
