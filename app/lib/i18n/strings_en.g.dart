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

// Path: account
class Translations$account$en {
	Translations$account$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Language'
	String get language => 'Language';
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
			'account.language' => 'Language',
			_ => null,
		};
	}
}
