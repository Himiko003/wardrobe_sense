import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('ja'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'WARDROBE SENSE'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Know Your Wardrobe. Dress Smarter. Shop Better.'**
  String get appTagline;

  /// No description provided for @appTaglineBreak.
  ///
  /// In en, this message translates to:
  /// **'Know Your Wardrobe.\nDress Smarter. Shop Better.'**
  String get appTaglineBreak;

  /// No description provided for @atelierEdition.
  ///
  /// In en, this message translates to:
  /// **'WS // ATELIER'**
  String get atelierEdition;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for the Wardrobe Sense experience.'**
  String get languageSubtitle;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @languageActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get languageActive;

  /// No description provided for @languageSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Language / Bahasa'**
  String get languageSettingTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get navWardrobe;

  /// No description provided for @navStylist.
  ///
  /// In en, this message translates to:
  /// **'Stylist'**
  String get navStylist;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your curated digital wardrobe.'**
  String get signInSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'curator@wardrobesense.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start curating your digital wardrobe and unlock intelligent styling recommendations.'**
  String get registerSubtitle;

  /// No description provided for @createOne.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get createOne;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @validEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get validEmailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordLengthRequired.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordLengthRequired;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @previousStepTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous Step'**
  String get previousStepTooltip;

  /// No description provided for @phaseManifesto.
  ///
  /// In en, this message translates to:
  /// **'Manifesto'**
  String get phaseManifesto;

  /// No description provided for @phaseAesthetic.
  ///
  /// In en, this message translates to:
  /// **'Aesthetic'**
  String get phaseAesthetic;

  /// No description provided for @phasePalette.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get phasePalette;

  /// No description provided for @phaseContexts.
  ///
  /// In en, this message translates to:
  /// **'Contexts'**
  String get phaseContexts;

  /// No description provided for @phaseIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get phaseIdentity;

  /// No description provided for @manifestoTitle.
  ///
  /// In en, this message translates to:
  /// **'Understand what you own before you buy.'**
  String get manifestoTitle;

  /// No description provided for @manifestoDescription.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe Sense transforms your clothing collection into an intelligent neural graph. Before acquiring another piece, discover what harmonizes with your wardrobe and identify true gaps.'**
  String get manifestoDescription;

  /// No description provided for @pillarWardrobeTitle.
  ///
  /// In en, this message translates to:
  /// **'01. DIGITAL WARDROBE'**
  String get pillarWardrobeTitle;

  /// No description provided for @pillarWardrobeDesc.
  ///
  /// In en, this message translates to:
  /// **'Archive by fiber, drape, cut and climate suitability.'**
  String get pillarWardrobeDesc;

  /// No description provided for @pillarStylistTitle.
  ///
  /// In en, this message translates to:
  /// **'02. AI PERSONAL STYLIST'**
  String get pillarStylistTitle;

  /// No description provided for @pillarStylistDesc.
  ///
  /// In en, this message translates to:
  /// **'Context-aware outfit recommendations calibrated to your calendar & weather.'**
  String get pillarStylistDesc;

  /// No description provided for @pillarShoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'03. INTENTIONAL SHOPPING'**
  String get pillarShoppingTitle;

  /// No description provided for @pillarShoppingDesc.
  ///
  /// In en, this message translates to:
  /// **'Identify wardrobe gaps and acquire pieces that complete your existing rotation.'**
  String get pillarShoppingDesc;

  /// No description provided for @aestheticTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Aesthetic'**
  String get aestheticTitle;

  /// No description provided for @aestheticSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select 1 to 4 style archetypes that define your personal rotation. Your AI Stylist will anchor recommendations around these silhouettes.'**
  String get aestheticSubtitle;

  /// No description provided for @paletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Color Palette'**
  String get paletteTitle;

  /// No description provided for @paletteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the dominant tones that make up your wardrobe. We balance contrast and chromatic harmony in every daily outfit.'**
  String get paletteSubtitle;

  /// No description provided for @contextsTitle.
  ///
  /// In en, this message translates to:
  /// **'Everyday Contexts'**
  String get contextsTitle;

  /// No description provided for @contextsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What environments do you dress for most frequently? Wardrobe Sense adapts outfits to weather, formality, and mobility.'**
  String get contextsSubtitle;

  /// No description provided for @identityTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim Your Archive'**
  String get identityTitle;

  /// No description provided for @identitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal Wardrobe Sense Curator Pass is ready for initialization. Touch and drag the pass to inspect it in 3D.'**
  String get identitySubtitle;

  /// No description provided for @curatorPass.
  ///
  /// In en, this message translates to:
  /// **'CURATOR PASS'**
  String get curatorPass;

  /// No description provided for @curatorDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Curator Display Name'**
  String get curatorDisplayName;

  /// No description provided for @displayNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Andreas or Cristian'**
  String get displayNameHint;

  /// No description provided for @initializeWardrobe.
  ///
  /// In en, this message translates to:
  /// **'INITIALIZE WARDROBE'**
  String get initializeWardrobe;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get continueButton;

  /// No description provided for @skipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipButton;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @todaysLook.
  ///
  /// In en, this message translates to:
  /// **'Today\'\'s Look'**
  String get todaysLook;

  /// No description provided for @todaysSuggestion.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'\'S SUGGESTION'**
  String get todaysSuggestion;

  /// No description provided for @todaysLookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generated from your active rotation'**
  String get todaysLookSubtitle;

  /// No description provided for @smartStreetwearPalette.
  ///
  /// In en, this message translates to:
  /// **'Smart Streetwear Palette'**
  String get smartStreetwearPalette;

  /// No description provided for @streetwearDescription.
  ///
  /// In en, this message translates to:
  /// **'Balanced neutral layers engineered for warm campus days and transition into casual evenings.'**
  String get streetwearDescription;

  /// No description provided for @openStylistRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Open Stylist Recommendation'**
  String get openStylistRecommendation;

  /// No description provided for @getDressed.
  ///
  /// In en, this message translates to:
  /// **'GET DRESSED'**
  String get getDressed;

  /// No description provided for @wardrobeIntelligenceTitle.
  ///
  /// In en, this message translates to:
  /// **'WARDROBE INTELLIGENCE'**
  String get wardrobeIntelligenceTitle;

  /// No description provided for @wardrobeGap.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe Gap'**
  String get wardrobeGap;

  /// No description provided for @directAccess.
  ///
  /// In en, this message translates to:
  /// **'DIRECT ACCESS'**
  String get directAccess;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @askAiStylist.
  ///
  /// In en, this message translates to:
  /// **'AI Stylist'**
  String get askAiStylist;

  /// No description provided for @addGarment.
  ///
  /// In en, this message translates to:
  /// **'Add Garment'**
  String get addGarment;

  /// No description provided for @shopSense.
  ///
  /// In en, this message translates to:
  /// **'Shop Sense'**
  String get shopSense;

  /// No description provided for @exploreCatalog.
  ///
  /// In en, this message translates to:
  /// **'Explore Catalog'**
  String get exploreCatalog;

  /// No description provided for @digitizeItem.
  ///
  /// In en, this message translates to:
  /// **'Digitize item'**
  String get digitizeItem;

  /// No description provided for @generateLooks.
  ///
  /// In en, this message translates to:
  /// **'Generate looks'**
  String get generateLooks;

  /// No description provided for @complement.
  ///
  /// In en, this message translates to:
  /// **'Complement'**
  String get complement;

  /// No description provided for @noItemsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No items added yet'**
  String get noItemsAddedYet;

  /// No description provided for @startDigitizingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Start digitizing your wardrobe to receive smart styling ideas.'**
  String get startDigitizingPrompt;

  /// No description provided for @addFirstGarment.
  ///
  /// In en, this message translates to:
  /// **'Add First Garment'**
  String get addFirstGarment;

  /// No description provided for @accountAndIdentity.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT & IDENTITY'**
  String get accountAndIdentity;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your display name and personal details'**
  String get editProfileSubtitle;

  /// No description provided for @stylePreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Style Preferences'**
  String get stylePreferencesTitle;

  /// No description provided for @stylePreferencesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-tune your aesthetic, colors, and contexts'**
  String get stylePreferencesSubtitle;

  /// No description provided for @digitalWardrobeTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Wardrobe'**
  String get digitalWardrobeTitle;

  /// No description provided for @digitalWardrobeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View, filter, and manage your digitized pieces'**
  String get digitalWardrobeSubtitle;

  /// No description provided for @systemAndEnvironmentTitle.
  ///
  /// In en, this message translates to:
  /// **'SYSTEM & ENVIRONMENT'**
  String get systemAndEnvironmentTitle;

  /// No description provided for @environmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environmentLabel;

  /// No description provided for @apiBaseUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'API Base URL'**
  String get apiBaseUrlLabel;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of Wardrobe Sense?'**
  String get signOutConfirmMessage;

  /// No description provided for @myWardrobe.
  ///
  /// In en, this message translates to:
  /// **'My Wardrobe'**
  String get myWardrobe;

  /// No description provided for @itemsInWardrobe.
  ///
  /// In en, this message translates to:
  /// **'items in your wardrobe'**
  String get itemsInWardrobe;

  /// No description provided for @itemInWardrobe.
  ///
  /// In en, this message translates to:
  /// **'item in your wardrobe'**
  String get itemInWardrobe;

  /// No description provided for @searchWardrobeHint.
  ///
  /// In en, this message translates to:
  /// **'Search your wardrobe'**
  String get searchWardrobeHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @sortWardrobeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort wardrobe'**
  String get sortWardrobeTooltip;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get recentlyAdded;

  /// No description provided for @mostWorn.
  ///
  /// In en, this message translates to:
  /// **'Most Worn'**
  String get mostWorn;

  /// No description provided for @leastWorn.
  ///
  /// In en, this message translates to:
  /// **'Least Worn'**
  String get leastWorn;

  /// No description provided for @nameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get nameAsc;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryTops.
  ///
  /// In en, this message translates to:
  /// **'Tops'**
  String get categoryTops;

  /// No description provided for @categoryBottoms.
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get categoryBottoms;

  /// No description provided for @categoryOuterwear.
  ///
  /// In en, this message translates to:
  /// **'Outerwear'**
  String get categoryOuterwear;

  /// No description provided for @categoryFootwear.
  ///
  /// In en, this message translates to:
  /// **'Footwear'**
  String get categoryFootwear;

  /// No description provided for @categoryAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get categoryAccessories;

  /// No description provided for @wardrobeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe is empty'**
  String get wardrobeEmptyTitle;

  /// No description provided for @wardrobeEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Add your first clothing item to start building your digital wardrobe.'**
  String get wardrobeEmptyDesc;

  /// No description provided for @wardrobeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'\'t load your wardrobe'**
  String get wardrobeErrorTitle;

  /// No description provided for @wardrobeErrorDesc.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get wardrobeErrorDesc;

  /// No description provided for @signInToViewWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your wardrobe'**
  String get signInToViewWardrobe;

  /// No description provided for @signInToViewWardrobeDesc.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe is private and will be connected to your authenticated account.'**
  String get signInToViewWardrobeDesc;

  /// No description provided for @goToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to sign in'**
  String get goToSignIn;

  /// No description provided for @itemDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item Details'**
  String get itemDetailsTitle;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @editGarmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Garment'**
  String get editGarmentTitle;

  /// No description provided for @deleteGarmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Garment'**
  String get deleteGarmentTitle;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @markAsWorn.
  ///
  /// In en, this message translates to:
  /// **'Mark as worn'**
  String get markAsWorn;

  /// No description provided for @wornTimes.
  ///
  /// In en, this message translates to:
  /// **'Worn {count} times'**
  String wornTimes(int count);

  /// No description provided for @neverWorn.
  ///
  /// In en, this message translates to:
  /// **'Never worn'**
  String get neverWorn;

  /// No description provided for @addGarmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Garment'**
  String get addGarmentTitle;

  /// No description provided for @garmentNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Garment Name'**
  String get garmentNameLabel;

  /// No description provided for @garmentNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Oversized Heavyweight Tee'**
  String get garmentNameHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @subcategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get subcategoryLabel;

  /// No description provided for @primaryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Color'**
  String get primaryColorLabel;

  /// No description provided for @secondaryColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Color'**
  String get secondaryColorLabel;

  /// No description provided for @materialLabel.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialLabel;

  /// No description provided for @styleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get styleLabel;

  /// No description provided for @formalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Formality'**
  String get formalityLabel;

  /// No description provided for @seasonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Seasons'**
  String get seasonsLabel;

  /// No description provided for @occasionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Occasions'**
  String get occasionsLabel;

  /// No description provided for @brandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brandLabel;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @purchasePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price'**
  String get purchasePriceLabel;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @analyzeWithAi.
  ///
  /// In en, this message translates to:
  /// **'Analyze with AI'**
  String get analyzeWithAi;

  /// No description provided for @analyzingImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing garment with Gemini Vision...'**
  String get analyzingImage;

  /// No description provided for @itemAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Garment added to your wardrobe'**
  String get itemAddedSuccess;

  /// No description provided for @stylistTitle.
  ///
  /// In en, this message translates to:
  /// **'Stylist & Outfits'**
  String get stylistTitle;

  /// No description provided for @aiStylistConsultation.
  ///
  /// In en, this message translates to:
  /// **'Styling Consultation'**
  String get aiStylistConsultation;

  /// No description provided for @savedOutfitsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Saved Outfits'**
  String get savedOutfitsTooltip;

  /// No description provided for @stylistChatBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Your Personal Stylist'**
  String get stylistChatBannerTitle;

  /// No description provided for @stylistChatBannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Get instant answers on color theory, fit advice, and event styling based on what you own.'**
  String get stylistChatBannerDesc;

  /// No description provided for @startConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start Consultation'**
  String get startConsultation;

  /// No description provided for @generateOutfits.
  ///
  /// In en, this message translates to:
  /// **'Generate Outfits'**
  String get generateOutfits;

  /// No description provided for @regenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerate;

  /// No description provided for @assemblingLooks.
  ///
  /// In en, this message translates to:
  /// **'Assembling optimal looks...'**
  String get assemblingLooks;

  /// No description provided for @noOutfitsGenerated.
  ///
  /// In en, this message translates to:
  /// **'No outfits generated yet. Tap generate to create looks from your wardrobe.'**
  String get noOutfitsGenerated;

  /// No description provided for @chatWithStylistTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Stylist Chat'**
  String get chatWithStylistTitle;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask your stylist anything about your wardrobe...'**
  String get chatInputHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @consultingStylist.
  ///
  /// In en, this message translates to:
  /// **'Consulting Wardrobe Intelligence...'**
  String get consultingStylist;

  /// No description provided for @curatedCommerceTitle.
  ///
  /// In en, this message translates to:
  /// **'Curated Commerce'**
  String get curatedCommerceTitle;

  /// No description provided for @searchCatalogHint.
  ///
  /// In en, this message translates to:
  /// **'Search pieces, brands, styles...'**
  String get searchCatalogHint;

  /// No description provided for @filterAndSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter & Sort'**
  String get filterAndSortTooltip;

  /// No description provided for @wishlistTooltip.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlistTooltip;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for You'**
  String get recommendedForYou;

  /// No description provided for @curatedForYourWardrobe.
  ///
  /// In en, this message translates to:
  /// **'CURATED FOR YOUR WARDROBE'**
  String get curatedForYourWardrobe;

  /// No description provided for @collectionTitle.
  ///
  /// In en, this message translates to:
  /// **'COLLECTION'**
  String get collectionTitle;

  /// No description provided for @exploreCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Catalog'**
  String get exploreCatalogTitle;

  /// No description provided for @addToBag.
  ///
  /// In en, this message translates to:
  /// **'Add to Bag'**
  String get addToBag;

  /// No description provided for @addToWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Add to Wardrobe'**
  String get addToWardrobe;

  /// No description provided for @timesWorn.
  ///
  /// In en, this message translates to:
  /// **'Times worn'**
  String get timesWorn;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStock;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @shoppingBag.
  ///
  /// In en, this message translates to:
  /// **'Shopping Bag'**
  String get shoppingBag;

  /// No description provided for @bagEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Bag is Empty'**
  String get bagEmptyTitle;

  /// No description provided for @bagEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore curated pieces tailored to complete your existing wardrobe.'**
  String get bagEmptySubtitle;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @shippingFee.
  ///
  /// In en, this message translates to:
  /// **'Shipping Fee'**
  String get shippingFee;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated Total'**
  String get estimatedTotal;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Shipping Address'**
  String get shippingAddress;

  /// No description provided for @deliveryCourier.
  ///
  /// In en, this message translates to:
  /// **'Delivery Courier'**
  String get deliveryCourier;

  /// No description provided for @orderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get orderSummary;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order'**
  String get placeOrder;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add New Address'**
  String get addNewAddress;

  /// No description provided for @recipientName.
  ///
  /// In en, this message translates to:
  /// **'Recipient Name'**
  String get recipientName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @streetAddress.
  ///
  /// In en, this message translates to:
  /// **'Street Address'**
  String get streetAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @province.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get province;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @setAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as Default Address'**
  String get setAsDefault;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @orderConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Order Confirmed'**
  String get orderConfirmed;

  /// No description provided for @orderConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your order has been recorded. Review details below.'**
  String get orderConfirmedSubtitle;

  /// No description provided for @orderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order Number'**
  String get orderNumber;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @statusPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get statusPendingPayment;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @viewBag.
  ///
  /// In en, this message translates to:
  /// **'View Bag'**
  String get viewBag;

  /// No description provided for @addedToBag.
  ///
  /// In en, this message translates to:
  /// **'Added to Bag'**
  String get addedToBag;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'id', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
