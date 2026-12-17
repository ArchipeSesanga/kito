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
	late final Translations$pickup$en pickup = Translations$pickup$en._(_root);
	late final Translations$qr$en qr = Translations$qr$en._(_root);
	late final Translations$register$en register = Translations$register$en._(_root);
	late final Translations$manage$en manage = Translations$manage$en._(_root);
	late final Translations$messages$en messages = Translations$messages$en._(_root);
	late final Translations$account$en account = Translations$account$en._(_root);
	late final Translations$profilePicture$en profilePicture = Translations$profilePicture$en._(_root);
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

// Path: pickup
class Translations$pickup$en {
	Translations$pickup$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Code is valid'
	String get validTitle => 'Code is valid';

	/// en: 'Check their ID matches this name before releasing'
	String get checkId => 'Check their ID matches this name before releasing';

	/// en: 'Valid'
	String get valid => 'Valid';

	/// en: 'Named on the pickup code'
	String get namedOnCode => 'Named on the pickup code';

	/// en: 'Photo'
	String get photo => 'Photo';

	/// en: 'Collector'
	String get collector => 'Collector';

	/// en: 'Child'
	String get child => 'Child';

	/// en: 'Not on this phone yet'
	String get childNotOnPhone => 'Not on this phone yet';

	/// en: 'Today until {time}'
	String todayUntil({required Object time}) => 'Today until ${time}';

	/// en: 'Checked'
	String get checked => 'Checked';

	/// en: 'On this phone, offline'
	String get onThisPhone => 'On this phone, offline';

	/// en: 'Synced children list is out of date: please sync'
	String get outOfDate => 'Synced children list is out of date: please sync';

	/// en: 'I have checked their ID'
	String get idChecked => 'I have checked their ID';

	/// en: 'Confirm release'
	String get confirmRelease => 'Confirm release';

	/// en: 'Released to {name}'
	String released({required Object name}) => 'Released to ${name}';

	/// en: 'The release was not saved. Try again.'
	String get notSaved => 'The release was not saved. Try again.';

	/// en: 'Scan again'
	String get scanAgain => 'Scan again';

	/// en: 'Refused'
	String get refused => 'Refused';

	/// en: 'Do not release'
	String get doNotRelease => 'Do not release';

	/// en: '{date} at {time}'
	String dateAtTime({required Object date, required Object time}) => '${date} at ${time}';

	late final Translations$pickup$reasons$en reasons = Translations$pickup$reasons$en._(_root);
}

// Path: qr
class Translations$qr$en {
	Translations$qr$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Scan pickup code'
	String get title => 'Scan pickup code';

	/// en: 'Point the camera at the QR code the collector shows you.'
	String get explain => 'Point the camera at the QR code the collector shows you.';

	/// en: 'Kito is not allowed to use the camera. Allow it in your phone's settings, or phone the parent.'
	String get cameraDenied => 'Kito is not allowed to use the camera. Allow it in your phone\'s settings, or phone the parent.';

	/// en: 'The camera could not start. Phone the parent.'
	String get cameraFailed => 'The camera could not start. Phone the parent.';

	/// en: 'Enter code manually'
	String get enterManually => 'Enter code manually';

	/// en: 'Check code'
	String get checkCode => 'Check code';
}

// Path: register
class Translations$register$en {
	Translations$register$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Register'
	String get title => 'Register';

	/// en: 'All classes'
	String get allClasses => 'All classes';

	/// en: 'No children synced yet. Pull down to sync.'
	String get noneSynced => 'No children synced yet. Pull down to sync.';

	/// en: 'No children match these filters.'
	String get noMatch => 'No children match these filters.';

	/// en: 'In'
	String get here => 'In';

	/// en: 'In since {time}'
	String hereSince({required Object time}) => 'In since ${time}';

	/// en: 'Left today'
	String get leftToday => 'Left today';

	/// en: 'Left at {time}'
	String leftAt({required Object time}) => 'Left at ${time}';

	/// en: 'Not here yet'
	String get notHere => 'Not here yet';

	/// en: 'Gone home'
	String get goneHome => 'Gone home';

	/// en: 'Check in'
	String get checkIn => 'Check in';

	/// en: 'Check out'
	String get checkOut => 'Check out';

	/// en: 'Not synced yet'
	String get notSynced => 'Not synced yet';

	/// en: 'Offline · not synced yet'
	String get offlineNotSynced => 'Offline · not synced yet';

	/// en: 'Synced {time}'
	String syncedAt({required Object time}) => 'Synced ${time}';

	/// en: 'Offline · last synced {time}'
	String offlineSyncedAt({required Object time}) => 'Offline · last synced ${time}';

	/// en: 'A pickup needs attention'
	String get alertTitle => 'A pickup needs attention';

	/// en: 'A child not on this phone'
	String get alertUnknownChild => 'A child not on this phone';

	/// en: 'Another phone had already used this code.'
	String get alertAlreadyUsed => 'Another phone had already used this code.';

	/// en: 'The parent had cancelled this code.'
	String get alertCancelled => 'The parent had cancelled this code.';

	/// en: 'The crèche should check this pickup.'
	String get alertOther => 'The crèche should check this pickup.';

	/// en: 'Dismiss'
	String get dismiss => 'Dismiss';
}

// Path: manage
class Translations$manage$en {
	Translations$manage$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Users'
	String get users => 'Users';

	/// en: 'Families'
	String get families => 'Families';

	/// en: 'Add parent & child'
	String get addParentAndChild => 'Add parent & child';

	/// en: '1. Parent'
	String get stepParent => '1. Parent';

	/// en: '2. Child'
	String get stepChild => '2. Child';

	/// en: 'Change'
	String get change => 'Change';

	/// en: 'First name'
	String get firstName => 'First name';

	/// en: 'Last name'
	String get lastName => 'Last name';

	/// en: 'Class'
	String get className => 'Class';

	/// en: 'Child added'
	String get childAdded => 'Child added';

	/// en: 'Link another parent to {name}'
	String linkParentTo({required Object name}) => 'Link another parent to ${name}';

	/// en: 'Parent linked'
	String get parentLinked => 'Parent linked';

	/// en: 'Link another parent'
	String get linkAnotherParent => 'Link another parent';

	/// en: 'Add another child'
	String get addAnotherChild => 'Add another child';

	/// en: 'No families yet.'
	String get noFamilies => 'No families yet.';

	/// en: 'Find the parent'
	String get findParent => 'Find the parent';

	/// en: 'Name or App ID'
	String get nameOrAppId => 'Name or App ID';

	/// en: 'Nobody found. They need a Kito account first.'
	String get nobodyFound => 'Nobody found. They need a Kito account first.';

	/// en: 'Type more of the name to see others.'
	String get typeMore => 'Type more of the name to see others.';

	/// en: 'Search by name or App ID'
	String get search => 'Search by name or App ID';

	/// en: 'All'
	String get filterAll => 'All';

	/// en: 'Parents'
	String get filterParents => 'Parents';

	/// en: 'Staff'
	String get staff => 'Staff';

	/// en: 'Not linked'
	String get notLinked => 'Not linked';

	/// en: 'Parent'
	String get parent => 'Parent';

	/// en: 'Nobody here yet.'
	String get nobodyHere => 'Nobody here yet.';

	/// en: '(one) {1 child} (other) {{n} children}'
	String childCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 child',
		other: '${n} children',
	);

	/// en: 'Add child for this user'
	String get addChildForUser => 'Add child for this user';

	/// en: 'Send a message'
	String get sendMessage => 'Send a message';

	/// en: 'Message to {name}'
	String messageTo({required Object name}) => 'Message to ${name}';

	/// en: 'They will see this as a message from Kito'
	String get messageHint => 'They will see this as a message from Kito';

	/// en: 'Write a message first.'
	String get writeFirst => 'Write a message first.';

	/// en: 'Send'
	String get send => 'Send';

	/// en: 'Sending…'
	String get sending => 'Sending…';

	/// en: 'Message sent to {name}'
	String messageSent({required Object name}) => 'Message sent to ${name}';

	/// en: 'Remove from Kito'
	String get removeFromKito => 'Remove from Kito';

	/// en: 'Remove {name} from Kito?'
	String removeQuestion({required Object name}) => 'Remove ${name} from Kito?';

	/// en: 'Their children stay at the crèche. This parent will no longer see them, and their pickup codes that are still valid are cancelled.'
	String get removeExplain => 'Their children stay at the crèche. This parent will no longer see them, and their pickup codes that are still valid are cancelled.';

	/// en: 'Removed from Kito'
	String get removed => 'Removed from Kito';

	/// en: 'Make staff'
	String get makeStaff => 'Make staff';

	/// en: '{name} is now staff'
	String nowStaff({required Object name}) => '${name} is now staff';

	/// en: 'Remove staff'
	String get removeStaff => 'Remove staff';

	/// en: '{name} is no longer staff'
	String noLongerStaff({required Object name}) => '${name} is no longer staff';

	/// en: 'Not found. Pull down to refresh.'
	String get notFound => 'Not found. Pull down to refresh.';

	/// en: 'Check what you typed, then try again.'
	String get checkInput => 'Check what you typed, then try again.';

	/// en: 'You can't remove your own roles'
	String get ownRoles => 'You can\'t remove your own roles';
}

// Path: messages
class Translations$messages$en {
	Translations$messages$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No messages yet'
	String get none => 'No messages yet';

	/// en: 'Could not load your messages'
	String get couldNotLoad => 'Could not load your messages';
}

// Path: account
class Translations$account$en {
	Translations$account$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Could not load your profile'
	String get couldNotLoad => 'Could not load your profile';

	/// en: 'Teacher view'
	String get teacherView => 'Teacher view';

	/// en: 'Register and scan instead of the parent screens'
	String get teacherViewExplain => 'Register and scan instead of the parent screens';

	/// en: 'Your centres'
	String get yourCentres => 'Your centres';

	/// en: 'You are: {role}'
	String youAre({required Object role}) => 'You are: ${role}';

	/// en: 'Teacher'
	String get teacher => 'Teacher';

	/// en: 'Parent'
	String get parent => 'Parent';

	/// en: 'Current view'
	String get currentView => 'Current view';

	/// en: 'Log out'
	String get logOut => 'Log out';

	/// en: 'Logging out…'
	String get loggingOut => 'Logging out…';

	/// en: 'Not everything has been sent'
	String get unsentTitle => 'Not everything has been sent';

	/// en: '(one) {Check-ins, check-outs or pickups for 1 child are only on this phone. If you log out now, they will be lost. Connect to the internet and try again.} (other) {Check-ins, check-outs or pickups for {n} children are only on this phone. If you log out now, they will be lost. Connect to the internet and try again.}'
	String unsent({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Check-ins, check-outs or pickups for 1 child are only on this phone. If you log out now, they will be lost.\n\nConnect to the internet and try again.',
		other: 'Check-ins, check-outs or pickups for ${n} children are only on this phone. If you log out now, they will be lost.\n\nConnect to the internet and try again.',
	);

	/// en: 'Stay logged in'
	String get stayLoggedIn => 'Stay logged in';

	/// en: 'Log out anyway'
	String get logOutAnyway => 'Log out anyway';

	/// en: 'Verify your email'
	String get verifyTitle => 'Verify your email';

	/// en: 'Other parents can only add you as a delegate once your email is verified.'
	String get verifyExplain => 'Other parents can only add you as a delegate once your email is verified.';

	/// en: 'Send verification email'
	String get sendVerification => 'Send verification email';

	/// en: 'I've verified my email'
	String get haveVerified => 'I\'ve verified my email';

	/// en: 'Email sent. Tap the link in it, then come back.'
	String get verificationSent => 'Email sent. Tap the link in it, then come back.';

	/// en: 'Not verified yet. Tap the link in the email first.'
	String get notVerified => 'Not verified yet. Tap the link in the email first.';

	/// en: 'Finish your profile'
	String get finishTitle => 'Finish your profile';

	/// en: 'Choose an App ID. Your crèche uses it to find you.'
	String get finishExplain => 'Choose an App ID. Your crèche uses it to find you.';
}

// Path: profilePicture
class Translations$profilePicture$en {
	Translations$profilePicture$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Change your picture'
	String get change => 'Change your picture';

	/// en: 'Take a photo'
	String get takePhoto => 'Take a photo';

	/// en: 'Choose from gallery'
	String get fromGallery => 'Choose from gallery';

	/// en: 'Remove picture'
	String get remove => 'Remove picture';

	/// en: 'That picture could not be used.'
	String get notUsable => 'That picture could not be used.';

	/// en: 'Your picture was not changed. Check that Kito may use your camera and photos.'
	String get notChanged => 'Your picture was not changed. Check that Kito may use your camera and photos.';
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

// Path: pickup.reasons
class Translations$pickup$reasons$en {
	Translations$pickup$reasons$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This phone has not synced recently enough. Sync on the Register tab, or phone the parent.'
	String get notSynced => 'This phone has not synced recently enough. Sync on the Register tab, or phone the parent.';

	/// en: 'This is not a genuine Kito pickup code.'
	String get invalidCode => 'This is not a genuine Kito pickup code.';

	/// en: 'This code has expired.'
	String get expired => 'This code has expired.';

	/// en: 'This code is only valid from {start}.'
	String validFrom({required Object start}) => 'This code is only valid from ${start}.';

	/// en: 'This code is not valid yet.'
	String get notYetValid => 'This code is not valid yet.';

	/// en: 'This code is for a different centre.'
	String get wrongCentre => 'This code is for a different centre.';

	/// en: 'The parent cancelled this code.'
	String get cancelled => 'The parent cancelled this code.';

	/// en: 'This code has already been used on this phone.'
	String get alreadyUsed => 'This code has already been used on this phone.';

	/// en: 'Typed codes cannot be checked yet. Scan the QR code, or phone the parent.'
	String get typedCode => 'Typed codes cannot be checked yet. Scan the QR code, or phone the parent.';

	/// en: 'This phone cannot check codes. Phone the parent.'
	String get cannotCheck => 'This phone cannot check codes. Phone the parent.';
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
			'pickup.validTitle' => 'Code is valid',
			'pickup.checkId' => 'Check their ID matches this name before releasing',
			'pickup.valid' => 'Valid',
			'pickup.namedOnCode' => 'Named on the pickup code',
			'pickup.photo' => 'Photo',
			'pickup.collector' => 'Collector',
			'pickup.child' => 'Child',
			'pickup.childNotOnPhone' => 'Not on this phone yet',
			'pickup.todayUntil' => ({required Object time}) => 'Today until ${time}',
			'pickup.checked' => 'Checked',
			'pickup.onThisPhone' => 'On this phone, offline',
			'pickup.outOfDate' => 'Synced children list is out of date: please sync',
			'pickup.idChecked' => 'I have checked their ID',
			'pickup.confirmRelease' => 'Confirm release',
			'pickup.released' => ({required Object name}) => 'Released to ${name}',
			'pickup.notSaved' => 'The release was not saved. Try again.',
			'pickup.scanAgain' => 'Scan again',
			'pickup.refused' => 'Refused',
			'pickup.doNotRelease' => 'Do not release',
			'pickup.dateAtTime' => ({required Object date, required Object time}) => '${date} at ${time}',
			'pickup.reasons.notSynced' => 'This phone has not synced recently enough. Sync on the Register tab, or phone the parent.',
			'pickup.reasons.invalidCode' => 'This is not a genuine Kito pickup code.',
			'pickup.reasons.expired' => 'This code has expired.',
			'pickup.reasons.validFrom' => ({required Object start}) => 'This code is only valid from ${start}.',
			'pickup.reasons.notYetValid' => 'This code is not valid yet.',
			'pickup.reasons.wrongCentre' => 'This code is for a different centre.',
			'pickup.reasons.cancelled' => 'The parent cancelled this code.',
			'pickup.reasons.alreadyUsed' => 'This code has already been used on this phone.',
			'pickup.reasons.typedCode' => 'Typed codes cannot be checked yet. Scan the QR code, or phone the parent.',
			'pickup.reasons.cannotCheck' => 'This phone cannot check codes. Phone the parent.',
			'qr.title' => 'Scan pickup code',
			'qr.explain' => 'Point the camera at the QR code the collector shows you.',
			'qr.cameraDenied' => 'Kito is not allowed to use the camera. Allow it in your phone\'s settings, or phone the parent.',
			'qr.cameraFailed' => 'The camera could not start. Phone the parent.',
			'qr.enterManually' => 'Enter code manually',
			'qr.checkCode' => 'Check code',
			'register.title' => 'Register',
			'register.allClasses' => 'All classes',
			'register.noneSynced' => 'No children synced yet. Pull down to sync.',
			'register.noMatch' => 'No children match these filters.',
			'register.here' => 'In',
			'register.hereSince' => ({required Object time}) => 'In since ${time}',
			'register.leftToday' => 'Left today',
			'register.leftAt' => ({required Object time}) => 'Left at ${time}',
			'register.notHere' => 'Not here yet',
			'register.goneHome' => 'Gone home',
			'register.checkIn' => 'Check in',
			'register.checkOut' => 'Check out',
			'register.notSynced' => 'Not synced yet',
			'register.offlineNotSynced' => 'Offline · not synced yet',
			'register.syncedAt' => ({required Object time}) => 'Synced ${time}',
			'register.offlineSyncedAt' => ({required Object time}) => 'Offline · last synced ${time}',
			'register.alertTitle' => 'A pickup needs attention',
			'register.alertUnknownChild' => 'A child not on this phone',
			'register.alertAlreadyUsed' => 'Another phone had already used this code.',
			'register.alertCancelled' => 'The parent had cancelled this code.',
			'register.alertOther' => 'The crèche should check this pickup.',
			'register.dismiss' => 'Dismiss',
			'manage.users' => 'Users',
			'manage.families' => 'Families',
			'manage.addParentAndChild' => 'Add parent & child',
			'manage.stepParent' => '1. Parent',
			'manage.stepChild' => '2. Child',
			'manage.change' => 'Change',
			'manage.firstName' => 'First name',
			'manage.lastName' => 'Last name',
			'manage.className' => 'Class',
			'manage.childAdded' => 'Child added',
			'manage.linkParentTo' => ({required Object name}) => 'Link another parent to ${name}',
			'manage.parentLinked' => 'Parent linked',
			'manage.linkAnotherParent' => 'Link another parent',
			'manage.addAnotherChild' => 'Add another child',
			'manage.noFamilies' => 'No families yet.',
			'manage.findParent' => 'Find the parent',
			'manage.nameOrAppId' => 'Name or App ID',
			'manage.nobodyFound' => 'Nobody found. They need a Kito account first.',
			'manage.typeMore' => 'Type more of the name to see others.',
			'manage.search' => 'Search by name or App ID',
			'manage.filterAll' => 'All',
			'manage.filterParents' => 'Parents',
			'manage.staff' => 'Staff',
			'manage.notLinked' => 'Not linked',
			'manage.parent' => 'Parent',
			'manage.nobodyHere' => 'Nobody here yet.',
			'manage.childCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 child', other: '${n} children', ), 
			'manage.addChildForUser' => 'Add child for this user',
			'manage.sendMessage' => 'Send a message',
			'manage.messageTo' => ({required Object name}) => 'Message to ${name}',
			'manage.messageHint' => 'They will see this as a message from Kito',
			'manage.writeFirst' => 'Write a message first.',
			'manage.send' => 'Send',
			'manage.sending' => 'Sending…',
			'manage.messageSent' => ({required Object name}) => 'Message sent to ${name}',
			'manage.removeFromKito' => 'Remove from Kito',
			'manage.removeQuestion' => ({required Object name}) => 'Remove ${name} from Kito?',
			'manage.removeExplain' => 'Their children stay at the crèche. This parent will no longer see them, and their pickup codes that are still valid are cancelled.',
			'manage.removed' => 'Removed from Kito',
			'manage.makeStaff' => 'Make staff',
			'manage.nowStaff' => ({required Object name}) => '${name} is now staff',
			'manage.removeStaff' => 'Remove staff',
			'manage.noLongerStaff' => ({required Object name}) => '${name} is no longer staff',
			'manage.notFound' => 'Not found. Pull down to refresh.',
			'manage.checkInput' => 'Check what you typed, then try again.',
			'manage.ownRoles' => 'You can\'t remove your own roles',
			'messages.none' => 'No messages yet',
			'messages.couldNotLoad' => 'Could not load your messages',
			'account.language' => 'Language',
			'account.couldNotLoad' => 'Could not load your profile',
			'account.teacherView' => 'Teacher view',
			'account.teacherViewExplain' => 'Register and scan instead of the parent screens',
			'account.yourCentres' => 'Your centres',
			'account.youAre' => ({required Object role}) => 'You are: ${role}',
			'account.teacher' => 'Teacher',
			'account.parent' => 'Parent',
			'account.currentView' => 'Current view',
			'account.logOut' => 'Log out',
			'account.loggingOut' => 'Logging out…',
			'account.unsentTitle' => 'Not everything has been sent',
			'account.unsent' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Check-ins, check-outs or pickups for 1 child are only on this phone. If you log out now, they will be lost.\n\nConnect to the internet and try again.', other: 'Check-ins, check-outs or pickups for ${n} children are only on this phone. If you log out now, they will be lost.\n\nConnect to the internet and try again.', ), 
			'account.stayLoggedIn' => 'Stay logged in',
			'account.logOutAnyway' => 'Log out anyway',
			'account.verifyTitle' => 'Verify your email',
			'account.verifyExplain' => 'Other parents can only add you as a delegate once your email is verified.',
			'account.sendVerification' => 'Send verification email',
			'account.haveVerified' => 'I\'ve verified my email',
			'account.verificationSent' => 'Email sent. Tap the link in it, then come back.',
			'account.notVerified' => 'Not verified yet. Tap the link in the email first.',
			'account.finishTitle' => 'Finish your profile',
			'account.finishExplain' => 'Choose an App ID. Your crèche uses it to find you.',
			'profilePicture.change' => 'Change your picture',
			'profilePicture.takePhoto' => 'Take a photo',
			'profilePicture.fromGallery' => 'Choose from gallery',
			'profilePicture.remove' => 'Remove picture',
			'profilePicture.notUsable' => 'That picture could not be used.',
			'profilePicture.notChanged' => 'Your picture was not changed. Check that Kito may use your camera and photos.',
			_ => null,
		};
	}
}
