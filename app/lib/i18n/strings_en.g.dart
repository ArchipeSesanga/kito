///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$common$en common = Translations$common$en._(_root);
	late final Translations$nav$en nav = Translations$nav$en._(_root);
	late final Translations$auth$en auth = Translations$auth$en._(_root);
	late final Translations$home$en home = Translations$home$en._(_root);
	late final Translations$collectors$en collectors = Translations$collectors$en._(_root);
	late final Translations$add$en add = Translations$add$en._(_root);
	late final Translations$pickupCode$en pickupCode = Translations$pickupCode$en._(_root);
	late final Translations$account$en account = Translations$account$en._(_root);
}

// Path: common
class Translations$common$en {
	Translations$common$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Remove'
	String get remove => 'Remove';

	/// en: 'Try again'
	String get tryAgain => 'Try again';

	/// en: '{label} in progress'
	String inProgress({required Object label}) => '${label} in progress';

	/// en: 'This needs signal'
	String get needsSignal => 'This needs signal';

	/// en: 'Can't connect to the server'
	String get cantConnect => 'Can\'t connect to the server';

	/// en: 'No connection to Kito. Check your internet.'
	String get noConnection => 'No connection to Kito. Check your internet.';

	/// en: 'Too many tries. Wait a minute and try again.'
	String get tooManyTries => 'Too many tries. Wait a minute and try again.';

	/// en: 'Please log in again.'
	String get logInAgain => 'Please log in again.';

	/// en: 'Something went wrong. Try again.'
	String get somethingWrong => 'Something went wrong. Try again.';

	List<String> get weekdays => [
		'Mon',
		'Tue',
		'Wed',
		'Thu',
		'Fri',
		'Sat',
		'Sun',
	];
	List<String> get months => [
		'Jan',
		'Feb',
		'Mar',
		'Apr',
		'May',
		'Jun',
		'Jul',
		'Aug',
		'Sep',
		'Oct',
		'Nov',
		'Dec',
	];
}

// Path: nav
class Translations$nav$en {
	Translations$nav$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Home'
	String get home => 'Home';

	/// en: 'Add delegate'
	String get addDelegate => 'Add delegate';

	/// en: 'Messages'
	String get messages => 'Messages';

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Register'
	String get register => 'Register';

	/// en: 'Scan'
	String get scan => 'Scan';

	/// en: 'Manage'
	String get manage => 'Manage';
}

// Path: auth
class Translations$auth$en {
	Translations$auth$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Email'
	String get email => 'Email';

	/// en: 'Password'
	String get password => 'Password';

	/// en: 'Confirm password'
	String get confirmPassword => 'Confirm password';

	/// en: 'Show password'
	String get showPassword => 'Show password';

	/// en: 'Hide password'
	String get hidePassword => 'Hide password';

	/// en: 'Full name'
	String get fullName => 'Full name';

	/// en: 'App ID (e.g. thandi1)'
	String get appIdHint => 'App ID (e.g. thandi1)';

	/// en: 'Login'
	String get login => 'Login';

	/// en: 'Sign up'
	String get signUp => 'Sign up';

	/// en: 'Don't have an account? Sign up'
	String get goToSignUp => 'Don\'t have an account? Sign up';

	/// en: 'Already have an account? Log in'
	String get goToLogin => 'Already have an account? Log in';

	/// en: 'or'
	String get or => 'or';

	/// en: 'Continue with Google'
	String get continueWithGoogle => 'Continue with Google';

	/// en: 'Continue with Apple'
	String get continueWithApple => 'Continue with Apple';

	/// en: 'Please enter your name and an App ID.'
	String get enterNameAndAppId => 'Please enter your name and an App ID.';

	/// en: 'Please enter your email and password.'
	String get enterEmailAndPassword => 'Please enter your email and password.';

	/// en: 'The passwords do not match.'
	String get passwordsDontMatch => 'The passwords do not match.';

	/// en: 'Could not save your profile.'
	String get profileNotSaved => 'Could not save your profile.';

	/// en: 'Your login was created, but your profile was not saved.'
	String get loginWithoutProfile => 'Your login was created, but your profile was not saved.';

	/// en: 'Check your name and App ID. The App ID must be 3 to 30 letters or numbers.'
	String get profileInvalid => 'Check your name and App ID. The App ID must be 3 to 30 letters or numbers.';

	/// en: 'This App ID or email is already used. Try a different one.'
	String get profileTaken => 'This App ID or email is already used. Try a different one.';

	late final Translations$auth$errors$en errors = Translations$auth$errors$en._(_root);
}

// Path: home
class Translations$home$en {
	Translations$home$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'To fetch'
	String get toFetch => 'To fetch';

	/// en: 'My children'
	String get myChildren => 'My children';

	/// en: 'Requests'
	String get requests => 'Requests';

	/// en: 'No one to fetch'
	String get noOneToFetch => 'No one to fetch';

	/// en: 'Until {time}'
	String until({required Object time}) => 'Until ${time}';

	/// en: 'No children yet'
	String get noChildren => 'No children yet';

	/// en: 'Could not load this list'
	String get couldNotLoad => 'Could not load this list';

	/// en: 'Checked in'
	String get checkedIn => 'Checked in';

	/// en: 'Checked out'
	String get checkedOut => 'Checked out';

	/// en: 'You're not linked to a crèche yet'
	String get notLinkedTitle => 'You\'re not linked to a crèche yet';

	/// en: 'Do you have a child at a crèche? Give them your App ID so they can add you.'
	String get notLinkedExplain => 'Do you have a child at a crèche? Give them your App ID so they can add you.';

	/// en: 'Your App ID'
	String get yourAppId => 'Your App ID';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'App ID copied'
	String get appIdCopied => 'App ID copied';

	/// en: 'Check again'
	String get checkAgain => 'Check again';

	/// en: 'Not linked yet. Try again later.'
	String get stillNotLinked => 'Not linked yet. Try again later.';

	/// en: 'Could not check. Are you online?'
	String get couldNotCheck => 'Could not check. Are you online?';
}

// Path: collectors
class Translations$collectors$en {
	Translations$collectors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'wants to add you as a trusted collector'
	String get wantsToAddYou => 'wants to add you as a trusted collector';

	/// en: 'asks you to collect {child}'
	String asksToCollect({required Object child}) => 'asks you to collect ${child}';

	/// en: 'Request from {name} to be a trusted collector'
	String trustedRequestLabel({required Object name}) => 'Request from ${name} to be a trusted collector';

	/// en: 'Request from {name} to collect {child}'
	String collectRequestLabel({required Object name, required Object child}) => 'Request from ${name} to collect ${child}';

	/// en: 'Approve'
	String get approve => 'Approve';

	/// en: 'Decline'
	String get decline => 'Decline';

	/// en: 'No requests right now'
	String get none => 'No requests right now';

	/// en: 'You have already answered this request.'
	String get alreadyAnswered => 'You have already answered this request.';

	/// en: 'This request is no longer there.'
	String get requestGone => 'This request is no longer there.';

	/// en: 'Sent just now'
	String get sentJustNow => 'Sent just now';

	/// en: 'Sent {minutes} min ago'
	String sentMinutesAgo({required Object minutes}) => 'Sent ${minutes} min ago';

	/// en: 'Sent today at {time}'
	String sentToday({required Object time}) => 'Sent today at ${time}';

	/// en: 'Sent yesterday at {time}'
	String sentYesterday({required Object time}) => 'Sent yesterday at ${time}';

	/// en: 'Sent {date} at {time}'
	String sentOn({required Object date, required Object time}) => 'Sent ${date} at ${time}';
}

// Path: add
class Translations$add$en {
	Translations$add$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add a delegate'
	String get title => 'Add a delegate';

	/// en: 'Someone with a Kito account that you trust to collect your children.'
	String get explain => 'Someone with a Kito account that you trust to collect your children.';

	/// en: 'My delegates'
	String get myDelegates => 'My delegates';

	/// en: 'No delegates yet'
	String get noDelegates => 'No delegates yet';

	/// en: 'Could not load your delegates'
	String get couldNotLoad => 'Could not load your delegates';

	/// en: 'App ID or email'
	String get appIdOrEmail => 'App ID or email';

	/// en: 'Enter their App ID or email.'
	String get enterAppIdOrEmail => 'Enter their App ID or email.';

	/// en: 'No Kito user found with that App ID or email.'
	String get noMatch => 'No Kito user found with that App ID or email.';

	/// en: 'Find'
	String get find => 'Find';

	/// en: 'Send invite'
	String get sendInvite => 'Send invite';

	/// en: 'Not them'
	String get notThem => 'Not them';

	/// en: 'Only parents can add delegates.'
	String get onlyParents => 'Only parents can add delegates.';

	/// en: 'Could not search right now'
	String get searchFailed => 'Could not search right now';

	/// en: 'Could not send the invite'
	String get inviteFailed => 'Could not send the invite';

	/// en: 'Accepted'
	String get accepted => 'Accepted';

	/// en: 'Waiting for their answer'
	String get pending => 'Waiting for their answer';

	/// en: 'Gets codes by email'
	String get emailOnly => 'Gets codes by email';

	/// en: 'Declined'
	String get declined => 'Declined';
}

// Path: pickupCode
class Translations$pickupCode$en {
	Translations$pickupCode$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pickup code'
	String get title => 'Pickup code';

	/// en: 'New pickup code'
	String get newCode => 'New pickup code';

	/// en: 'Who is collecting?'
	String get whoCollects => 'Who is collecting?';

	/// en: 'Me'
	String get me => 'Me';

	/// en: 'Day'
	String get day => 'Day';

	/// en: 'From'
	String get from => 'From';

	/// en: 'Until'
	String get until => 'Until';

	/// en: 'Create code'
	String get create => 'Create code';

	/// en: 'The window must end after it starts.'
	String get endAfterStart => 'The window must end after it starts.';

	/// en: 'That time has already passed today. Choose a later end time.'
	String get timePassed => 'That time has already passed today. Choose a later end time.';

	/// en: 'Check the day and the times, then try again.'
	String get checkTimes => 'Check the day and the times, then try again.';

	/// en: 'This person must accept the request before you can send them a code.'
	String get notAccepted => 'This person must accept the request before you can send them a code.';

	/// en: 'This child or person was not found. Go back and try again.'
	String get notFound => 'This child or person was not found. Go back and try again.';

	/// en: 'Could not create the code'
	String get createFailed => 'Could not create the code';

	/// en: 'Could not load this code'
	String get couldNotLoad => 'Could not load this code';

	/// en: 'This code can no longer be used'
	String get noLongerUsable => 'This code can no longer be used';

	/// en: 'Backup code'
	String get backupCode => 'Backup code';

	/// en: 'Pickup QR code for {name}'
	String qrLabel({required Object name}) => 'Pickup QR code for ${name}';

	/// en: 'Valid until {time}'
	String validUntil({required Object time}) => 'Valid until ${time}';
}

// Path: account
class Translations$account$en {
	Translations$account$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Language'
	String get language => 'Language';
}

// Path: auth.errors
class Translations$auth$errors$en {
	Translations$auth$errors$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The email address is not valid.'
	String get invalidEmail => 'The email address is not valid.';

	/// en: 'This account has been disabled.'
	String get userDisabled => 'This account has been disabled.';

	/// en: 'No user found with this email.'
	String get userNotFound => 'No user found with this email.';

	/// en: 'Incorrect password or email. Please try again.'
	String get wrongPassword => 'Incorrect password or email. Please try again.';

	/// en: 'Too many requests. Please try again later.'
	String get tooManyRequests => 'Too many requests. Please try again later.';

	/// en: 'Session expired. Please log in again.'
	String get sessionExpired => 'Session expired. Please log in again.';

	/// en: 'No internet connection. Please check your network.'
	String get noInternet => 'No internet connection. Please check your network.';

	/// en: 'This email is already registered. Try Logging In.'
	String get emailInUse => 'This email is already registered. Try Logging In.';

	/// en: 'Password should be at least 6 characters.'
	String get weakPassword => 'Password should be at least 6 characters.';

	/// en: 'This way of signing in is not enabled.'
	String get notAllowed => 'This way of signing in is not enabled.';

	/// en: 'Could not sign in with Google. Please try again.'
	String get googleFailed => 'Could not sign in with Google. Please try again.';

	/// en: 'Something went wrong. Please try again.'
	String get unknown => 'Something went wrong. Please try again.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'common.add' => 'Add',
			'common.cancel' => 'Cancel',
			'common.save' => 'Save',
			'common.remove' => 'Remove',
			'common.tryAgain' => 'Try again',
			'common.inProgress' => ({required Object label}) => '${label} in progress',
			'common.needsSignal' => 'This needs signal',
			'common.cantConnect' => 'Can\'t connect to the server',
			'common.noConnection' => 'No connection to Kito. Check your internet.',
			'common.tooManyTries' => 'Too many tries. Wait a minute and try again.',
			'common.logInAgain' => 'Please log in again.',
			'common.somethingWrong' => 'Something went wrong. Try again.',
			'common.weekdays.0' => 'Mon',
			'common.weekdays.1' => 'Tue',
			'common.weekdays.2' => 'Wed',
			'common.weekdays.3' => 'Thu',
			'common.weekdays.4' => 'Fri',
			'common.weekdays.5' => 'Sat',
			'common.weekdays.6' => 'Sun',
			'common.months.0' => 'Jan',
			'common.months.1' => 'Feb',
			'common.months.2' => 'Mar',
			'common.months.3' => 'Apr',
			'common.months.4' => 'May',
			'common.months.5' => 'Jun',
			'common.months.6' => 'Jul',
			'common.months.7' => 'Aug',
			'common.months.8' => 'Sep',
			'common.months.9' => 'Oct',
			'common.months.10' => 'Nov',
			'common.months.11' => 'Dec',
			'nav.home' => 'Home',
			'nav.addDelegate' => 'Add delegate',
			'nav.messages' => 'Messages',
			'nav.account' => 'Account',
			'nav.register' => 'Register',
			'nav.scan' => 'Scan',
			'nav.manage' => 'Manage',
			'auth.email' => 'Email',
			'auth.password' => 'Password',
			'auth.confirmPassword' => 'Confirm password',
			'auth.showPassword' => 'Show password',
			'auth.hidePassword' => 'Hide password',
			'auth.fullName' => 'Full name',
			'auth.appIdHint' => 'App ID (e.g. thandi1)',
			'auth.login' => 'Login',
			'auth.signUp' => 'Sign up',
			'auth.goToSignUp' => 'Don\'t have an account? Sign up',
			'auth.goToLogin' => 'Already have an account? Log in',
			'auth.or' => 'or',
			'auth.continueWithGoogle' => 'Continue with Google',
			'auth.continueWithApple' => 'Continue with Apple',
			'auth.enterNameAndAppId' => 'Please enter your name and an App ID.',
			'auth.enterEmailAndPassword' => 'Please enter your email and password.',
			'auth.passwordsDontMatch' => 'The passwords do not match.',
			'auth.profileNotSaved' => 'Could not save your profile.',
			'auth.loginWithoutProfile' => 'Your login was created, but your profile was not saved.',
			'auth.profileInvalid' => 'Check your name and App ID. The App ID must be 3 to 30 letters or numbers.',
			'auth.profileTaken' => 'This App ID or email is already used. Try a different one.',
			'auth.errors.invalidEmail' => 'The email address is not valid.',
			'auth.errors.userDisabled' => 'This account has been disabled.',
			'auth.errors.userNotFound' => 'No user found with this email.',
			'auth.errors.wrongPassword' => 'Incorrect password or email. Please try again.',
			'auth.errors.tooManyRequests' => 'Too many requests. Please try again later.',
			'auth.errors.sessionExpired' => 'Session expired. Please log in again.',
			'auth.errors.noInternet' => 'No internet connection. Please check your network.',
			'auth.errors.emailInUse' => 'This email is already registered. Try Logging In.',
			'auth.errors.weakPassword' => 'Password should be at least 6 characters.',
			'auth.errors.notAllowed' => 'This way of signing in is not enabled.',
			'auth.errors.googleFailed' => 'Could not sign in with Google. Please try again.',
			'auth.errors.unknown' => 'Something went wrong. Please try again.',
			'home.toFetch' => 'To fetch',
			'home.myChildren' => 'My children',
			'home.requests' => 'Requests',
			'home.noOneToFetch' => 'No one to fetch',
			'home.until' => ({required Object time}) => 'Until ${time}',
			'home.noChildren' => 'No children yet',
			'home.couldNotLoad' => 'Could not load this list',
			'home.checkedIn' => 'Checked in',
			'home.checkedOut' => 'Checked out',
			'home.notLinkedTitle' => 'You\'re not linked to a crèche yet',
			'home.notLinkedExplain' => 'Do you have a child at a crèche? Give them your App ID so they can add you.',
			'home.yourAppId' => 'Your App ID',
			'home.copy' => 'Copy',
			'home.appIdCopied' => 'App ID copied',
			'home.checkAgain' => 'Check again',
			'home.stillNotLinked' => 'Not linked yet. Try again later.',
			'home.couldNotCheck' => 'Could not check. Are you online?',
			'collectors.wantsToAddYou' => 'wants to add you as a trusted collector',
			'collectors.asksToCollect' => ({required Object child}) => 'asks you to collect ${child}',
			'collectors.trustedRequestLabel' => ({required Object name}) => 'Request from ${name} to be a trusted collector',
			'collectors.collectRequestLabel' => ({required Object name, required Object child}) => 'Request from ${name} to collect ${child}',
			'collectors.approve' => 'Approve',
			'collectors.decline' => 'Decline',
			'collectors.none' => 'No requests right now',
			'collectors.alreadyAnswered' => 'You have already answered this request.',
			'collectors.requestGone' => 'This request is no longer there.',
			'collectors.sentJustNow' => 'Sent just now',
			'collectors.sentMinutesAgo' => ({required Object minutes}) => 'Sent ${minutes} min ago',
			'collectors.sentToday' => ({required Object time}) => 'Sent today at ${time}',
			'collectors.sentYesterday' => ({required Object time}) => 'Sent yesterday at ${time}',
			'collectors.sentOn' => ({required Object date, required Object time}) => 'Sent ${date} at ${time}',
			'add.title' => 'Add a delegate',
			'add.explain' => 'Someone with a Kito account that you trust to collect your children.',
			'add.myDelegates' => 'My delegates',
			'add.noDelegates' => 'No delegates yet',
			'add.couldNotLoad' => 'Could not load your delegates',
			'add.appIdOrEmail' => 'App ID or email',
			'add.enterAppIdOrEmail' => 'Enter their App ID or email.',
			'add.noMatch' => 'No Kito user found with that App ID or email.',
			'add.find' => 'Find',
			'add.sendInvite' => 'Send invite',
			'add.notThem' => 'Not them',
			'add.onlyParents' => 'Only parents can add delegates.',
			'add.searchFailed' => 'Could not search right now',
			'add.inviteFailed' => 'Could not send the invite',
			'add.accepted' => 'Accepted',
			'add.pending' => 'Waiting for their answer',
			'add.emailOnly' => 'Gets codes by email',
			'add.declined' => 'Declined',
			'pickupCode.title' => 'Pickup code',
			'pickupCode.newCode' => 'New pickup code',
			'pickupCode.whoCollects' => 'Who is collecting?',
			'pickupCode.me' => 'Me',
			'pickupCode.day' => 'Day',
			'pickupCode.from' => 'From',
			'pickupCode.until' => 'Until',
			'pickupCode.create' => 'Create code',
			'pickupCode.endAfterStart' => 'The window must end after it starts.',
			'pickupCode.timePassed' => 'That time has already passed today. Choose a later end time.',
			'pickupCode.checkTimes' => 'Check the day and the times, then try again.',
			'pickupCode.notAccepted' => 'This person must accept the request before you can send them a code.',
			'pickupCode.notFound' => 'This child or person was not found. Go back and try again.',
			'pickupCode.createFailed' => 'Could not create the code',
			'pickupCode.couldNotLoad' => 'Could not load this code',
			'pickupCode.noLongerUsable' => 'This code can no longer be used',
			'pickupCode.backupCode' => 'Backup code',
			'pickupCode.qrLabel' => ({required Object name}) => 'Pickup QR code for ${name}',
			'pickupCode.validUntil' => ({required Object time}) => 'Valid until ${time}',
			'account.language' => 'Language',
			_ => null,
		};
	}
}
