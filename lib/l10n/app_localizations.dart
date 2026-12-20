import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @guestFavoritesNote.
  ///
  /// In en, this message translates to:
  /// **'You’ll keep the favorites you saved as a guest.'**
  String get guestFavoritesNote;

  /// No description provided for @gateProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your favorite places, trips and friends. All in one place.'**
  String get gateProfileSubtitle;

  /// No description provided for @dayPlanMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get dayPlanMoveTo;

  /// No description provided for @dayPlanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from plan'**
  String get dayPlanRemove;

  /// No description provided for @dayPlanAddStop.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get dayPlanAddStop;

  /// No description provided for @dayPlanAddNone.
  ///
  /// In en, this message translates to:
  /// **'Every wishlist place is already planned.'**
  String get dayPlanAddNone;

  /// No description provided for @dayPlanSwapDay.
  ///
  /// In en, this message translates to:
  /// **'Swap with another day'**
  String get dayPlanSwapDay;

  /// No description provided for @dayPlanPickDay.
  ///
  /// In en, this message translates to:
  /// **'Which day?'**
  String get dayPlanPickDay;

  /// No description provided for @dayPlanMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {day}.'**
  String dayPlanMoved(String day);

  /// No description provided for @dayPlanSwapped.
  ///
  /// In en, this message translates to:
  /// **'Swapped with {day}.'**
  String dayPlanSwapped(String day);

  /// No description provided for @dayPlanDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get dayPlanDrag;

  /// No description provided for @dayPlanReplan.
  ///
  /// In en, this message translates to:
  /// **'Plan again'**
  String get dayPlanReplan;

  /// No description provided for @dayPlanReplanTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan again?'**
  String get dayPlanReplanTitle;

  /// No description provided for @dayPlanReplanBody.
  ///
  /// In en, this message translates to:
  /// **'The plan is made again from the wishlist. Your changes to the days are replaced.'**
  String get dayPlanReplanBody;

  /// No description provided for @pushSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get pushSettingTitle;

  /// No description provided for @pushSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Matches, members, costs, album'**
  String get pushSettingSubtitle;

  /// No description provided for @checkInReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Arrived in {city}?'**
  String checkInReminderTitle(String city);

  /// No description provided for @checkInReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Open Out We Go and get your stamp.'**
  String get checkInReminderBody;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Get your stamp'**
  String get checkInTitle;

  /// No description provided for @checkInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In {city}? Check in on site'**
  String checkInSubtitle(String city);

  /// No description provided for @checkInStamped.
  ///
  /// In en, this message translates to:
  /// **'Stamped'**
  String get checkInStamped;

  /// No description provided for @checkInOpenPass.
  ///
  /// In en, this message translates to:
  /// **'See it in your Stamps'**
  String get checkInOpenPass;

  /// No description provided for @checkInDone.
  ///
  /// In en, this message translates to:
  /// **'Stamped! {city} is now in your Stamps.'**
  String checkInDone(String city);

  /// No description provided for @checkInTooFar.
  ///
  /// In en, this message translates to:
  /// **'You are still {km} km from {city}. Check in once you are there.'**
  String checkInTooFar(int km, String city);

  /// No description provided for @checkInNoLocation.
  ///
  /// In en, this message translates to:
  /// **'We need your location for the stamp. Allow it in the settings.'**
  String get checkInNoLocation;

  /// No description provided for @passportStampPending.
  ///
  /// In en, this message translates to:
  /// **'Check in on site'**
  String get passportStampPending;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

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

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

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

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @navDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get navDiscover;

  /// No description provided for @navGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get navGroups;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @gateGroupSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to swipe together with a group'**
  String get gateGroupSwipeTitle;

  /// No description provided for @gateGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to create or join a group'**
  String get gateGroupsTitle;

  /// No description provided for @gateJoinGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to join this group'**
  String get gateJoinGroupTitle;

  /// No description provided for @gateGroupMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to see your group matches'**
  String get gateGroupMatchesTitle;

  /// No description provided for @gateProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Make Out We Go yours.'**
  String get gateProfileTitle;

  /// No description provided for @gateFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to keep your favorites'**
  String get gateFavoritesTitle;

  /// No description provided for @gateBody.
  ///
  /// In en, this message translates to:
  /// **'It only takes a minute, and the places you liked as a guest come with you.'**
  String get gateBody;

  /// No description provided for @gateCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get gateCreateAccount;

  /// No description provided for @gatePerkFavorites.
  ///
  /// In en, this message translates to:
  /// **'Your favorites'**
  String get gatePerkFavorites;

  /// No description provided for @gatePerkFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'With you on every device'**
  String get gatePerkFavoritesBody;

  /// No description provided for @gatePerkGroups.
  ///
  /// In en, this message translates to:
  /// **'Plan together'**
  String get gatePerkGroups;

  /// No description provided for @gatePerkGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Organize trips with friends'**
  String get gatePerkGroupsBody;

  /// No description provided for @gatePerkStamps.
  ///
  /// In en, this message translates to:
  /// **'Collect memories'**
  String get gatePerkStamps;

  /// No description provided for @gatePerkStampsBody.
  ///
  /// In en, this message translates to:
  /// **'Explore cities and collect stamps'**
  String get gatePerkStampsBody;

  /// No description provided for @gateHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get gateHaveAccount;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name / username'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'What should others call you?'**
  String get nameHint;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get nameRequired;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountRegister;

  /// No description provided for @haveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already a member? Sign in'**
  String get haveAccountLogin;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue without an account'**
  String get continueAsGuest;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email'**
  String get authUserNotFound;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get authWrongPassword;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authInvalidEmail;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get authUserDisabled;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authTooManyRequests;

  /// No description provided for @authNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection.'**
  String get authNetwork;

  /// No description provided for @authInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get authInvalidCredential;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailed;

  /// No description provided for @continueWithProvider.
  ///
  /// In en, this message translates to:
  /// **'Continue with {provider}'**
  String continueWithProvider(String provider);

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or use email'**
  String get orDivider;

  /// No description provided for @authAccountExistsOtherMethod.
  ///
  /// In en, this message translates to:
  /// **'This email already has an Out We Go account. Log in with your email and password.'**
  String get authAccountExistsOtherMethod;

  /// No description provided for @linkAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'You already have an account'**
  String get linkAccountTitle;

  /// No description provided for @linkAccountBody.
  ///
  /// In en, this message translates to:
  /// **'{email} already has an Out We Go account with a password. Enter it once to connect {provider}. After that you can sign in either way.'**
  String linkAccountBody(String email, String provider);

  /// No description provided for @linkAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Connect {provider}'**
  String linkAccountButton(String provider);

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed. Please try again.'**
  String get signupFailed;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorPermissionDenied;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Please check your internet and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errorNotFound;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Please log in instead.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password.'**
  String get errorWeakPassword;

  /// No description provided for @errorGroupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found.'**
  String get errorGroupNotFound;

  /// No description provided for @errorInvalidInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid invite code.'**
  String get errorInvalidInviteCode;

  /// No description provided for @errorJoiningDisabled.
  ///
  /// In en, this message translates to:
  /// **'Joining is currently disabled for this group.'**
  String get errorJoiningDisabled;

  /// No description provided for @errorAdminOnlyStart.
  ///
  /// In en, this message translates to:
  /// **'Only the admin can start the session.'**
  String get errorAdminOnlyStart;

  /// No description provided for @errorAdminOnlyEnd.
  ///
  /// In en, this message translates to:
  /// **'Only the admin can end the session.'**
  String get errorAdminOnlyEnd;

  /// No description provided for @errorAdminOnlyReorder.
  ///
  /// In en, this message translates to:
  /// **'Only the admin can reorder the list.'**
  String get errorAdminOnlyReorder;

  /// No description provided for @errorNoPlacesForDestination.
  ///
  /// In en, this message translates to:
  /// **'No places found for this destination.'**
  String get errorNoPlacesForDestination;

  /// No description provided for @errorGroupLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Set a group location before starting a session.'**
  String get errorGroupLocationRequired;

  /// No description provided for @errorSessionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This session no longer exists.'**
  String get errorSessionNotFound;

  /// No description provided for @errorNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Please log in and try again.'**
  String get errorNotLoggedIn;

  /// No description provided for @errorLoadPlaces.
  ///
  /// In en, this message translates to:
  /// **'Could not load places.'**
  String get errorLoadPlaces;

  /// No description provided for @errorLoadFavorites.
  ///
  /// In en, this message translates to:
  /// **'Could not load your favorites.'**
  String get errorLoadFavorites;

  /// No description provided for @errorLoadPlace.
  ///
  /// In en, this message translates to:
  /// **'Could not load this place.'**
  String get errorLoadPlace;

  /// No description provided for @errorOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not open the Maps app.'**
  String get errorOpenMaps;

  /// No description provided for @errorLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get errorLoadProfile;

  /// No description provided for @errorUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile.'**
  String get errorUpdateProfile;

  /// No description provided for @errorLoadAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not load your account.'**
  String get errorLoadAccount;

  /// No description provided for @errorLoadGroups.
  ///
  /// In en, this message translates to:
  /// **'Could not load your groups.'**
  String get errorLoadGroups;

  /// No description provided for @errorCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not create the group.'**
  String get errorCreateGroup;

  /// No description provided for @errorStartSession.
  ///
  /// In en, this message translates to:
  /// **'Could not start the session.'**
  String get errorStartSession;

  /// No description provided for @errorJoinGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not join the group.'**
  String get errorJoinGroup;

  /// No description provided for @errorDeleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the group.'**
  String get errorDeleteGroup;

  /// No description provided for @errorLoadSessions.
  ///
  /// In en, this message translates to:
  /// **'Could not load past sessions.'**
  String get errorLoadSessions;

  /// No description provided for @errorLoadResults.
  ///
  /// In en, this message translates to:
  /// **'Could not load results.'**
  String get errorLoadResults;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover Places'**
  String get discoverTitle;

  /// No description provided for @errorLoadingPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Error loading places'**
  String get errorLoadingPlacesTitle;

  /// No description provided for @noMorePlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No more places!'**
  String get noMorePlacesTitle;

  /// No description provided for @seenAllPlaces.
  ///
  /// In en, this message translates to:
  /// **'You have seen all places'**
  String get seenAllPlaces;

  /// No description provided for @guestLikeHint.
  ///
  /// In en, this message translates to:
  /// **'Saved! Create an account to keep your favorites for good.'**
  String get guestLikeHint;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites!'**
  String get addedToFavorites;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @likeStamp.
  ///
  /// In en, this message translates to:
  /// **'LIKE'**
  String get likeStamp;

  /// No description provided for @nopeStamp.
  ///
  /// In en, this message translates to:
  /// **'NOPE'**
  String get nopeStamp;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Favorites'**
  String get favoritesTitle;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @clearFavoritesMenu.
  ///
  /// In en, this message translates to:
  /// **'Clear favorites & swipe history'**
  String get clearFavoritesMenu;

  /// No description provided for @removeFromFavoritesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavoritesTooltip;

  /// No description provided for @placeRemovedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from favorites'**
  String placeRemovedFromFavorites(String name);

  /// No description provided for @placeAddedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'{name} added to favorites!'**
  String placeAddedToFavorites(String name);

  /// No description provided for @clearEverythingTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear everything?'**
  String get clearEverythingTitle;

  /// No description provided for @clearEverythingBody.
  ///
  /// In en, this message translates to:
  /// **'This removes all your favorites and your swipe history, so places you already swiped will show up again. This cannot be undone.'**
  String get clearEverythingBody;

  /// No description provided for @clearedSnack.
  ///
  /// In en, this message translates to:
  /// **'Favorites and swipe history cleared'**
  String get clearedSnack;

  /// No description provided for @noFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesTitle;

  /// No description provided for @noFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'Start swiping to add places to your favorites!'**
  String get noFavoritesBody;

  /// No description provided for @endSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'End session?'**
  String get endSessionTitle;

  /// No description provided for @endSessionBody.
  ///
  /// In en, this message translates to:
  /// **'This will end the session for all participants.'**
  String get endSessionBody;

  /// No description provided for @endSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSession;

  /// No description provided for @timeIsUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up!'**
  String get timeIsUp;

  /// No description provided for @waitingForSessionEnd.
  ///
  /// In en, this message translates to:
  /// **'Waiting for session to end...'**
  String get waitingForSessionEnd;

  /// No description provided for @viewedAllPlaces.
  ///
  /// In en, this message translates to:
  /// **'You have viewed all places'**
  String get viewedAllPlaces;

  /// No description provided for @liked.
  ///
  /// In en, this message translates to:
  /// **'Liked'**
  String get liked;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @placeFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeFallbackTitle;

  /// No description provided for @placeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Place not found'**
  String get placeNotFound;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from Favorites'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to Favorites'**
  String get addToFavorites;

  /// No description provided for @groupResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Results'**
  String get groupResultsTitle;

  /// No description provided for @failedToLoadGroup.
  ///
  /// In en, this message translates to:
  /// **'Failed to load group'**
  String get failedToLoadGroup;

  /// No description provided for @noGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'No Group'**
  String get noGroupTitle;

  /// No description provided for @noGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Create or join a group first'**
  String get noGroupMessage;

  /// No description provided for @noCompletedSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Completed Sessions'**
  String get noCompletedSessionsTitle;

  /// No description provided for @noCompletedSessionsBody.
  ///
  /// In en, this message translates to:
  /// **'Finish a session to see results here.'**
  String get noCompletedSessionsBody;

  /// No description provided for @noQualifiedPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No Qualified Places'**
  String get noQualifiedPlacesTitle;

  /// No description provided for @noQualifiedPlacesBody.
  ///
  /// In en, this message translates to:
  /// **'Places need enough likes to appear here.'**
  String get noQualifiedPlacesBody;

  /// No description provided for @sessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get sessionInProgress;

  /// No description provided for @groupDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Details'**
  String get groupDetailsTitle;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groupsTitle;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// No description provided for @loginToUseGroups.
  ///
  /// In en, this message translates to:
  /// **'Please login to use groups'**
  String get loginToUseGroups;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupNotFound;

  /// No description provided for @newGroupButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newGroupButton;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get statusStart;

  /// No description provided for @statusIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get statusIdle;

  /// No description provided for @unnamedGroup.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Group'**
  String get unnamedGroup;

  /// No description provided for @memberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String memberCount(int count);

  /// No description provided for @noGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Groups Yet'**
  String get noGroupsTitle;

  /// No description provided for @noGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a new group or join an existing one'**
  String get noGroupsBody;

  /// No description provided for @createNewGroup.
  ///
  /// In en, this message translates to:
  /// **'Create New Group'**
  String get createNewGroup;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupNameLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter group name'**
  String get groupNameHint;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @groupLocation.
  ///
  /// In en, this message translates to:
  /// **'Location: {city}, {country}'**
  String groupLocation(String city, String country);

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite Code: {code}'**
  String inviteCode(String code);

  /// No description provided for @inviteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied to clipboard'**
  String get inviteCodeCopied;

  /// No description provided for @joiningDisabled.
  ///
  /// In en, this message translates to:
  /// **'Joining is disabled (Session active)'**
  String get joiningDisabled;

  /// No description provided for @waitingForAdmin.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the admin to start a session.'**
  String get waitingForAdmin;

  /// No description provided for @adminControls.
  ///
  /// In en, this message translates to:
  /// **'Admin Controls'**
  String get adminControls;

  /// No description provided for @limitType.
  ///
  /// In en, this message translates to:
  /// **'Limit Type: '**
  String get limitType;

  /// No description provided for @limitSwipes.
  ///
  /// In en, this message translates to:
  /// **'Swipes'**
  String get limitSwipes;

  /// No description provided for @limitTime.
  ///
  /// In en, this message translates to:
  /// **'Time (mins)'**
  String get limitTime;

  /// No description provided for @timeLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Limit: '**
  String get timeLimitLabel;

  /// No description provided for @swipeLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Swipe Limit: '**
  String get swipeLimitLabel;

  /// No description provided for @minutesSuffix.
  ///
  /// In en, this message translates to:
  /// **'mins'**
  String get minutesSuffix;

  /// No description provided for @startSession.
  ///
  /// In en, this message translates to:
  /// **'Start Session'**
  String get startSession;

  /// No description provided for @endSessionEarly.
  ///
  /// In en, this message translates to:
  /// **'End Session Early'**
  String get endSessionEarly;

  /// No description provided for @membersHeader.
  ///
  /// In en, this message translates to:
  /// **'Members ({count})'**
  String membersHeader(int count);

  /// No description provided for @memberFallback.
  ///
  /// In en, this message translates to:
  /// **'Member {number}'**
  String memberFallback(int number);

  /// No description provided for @memberYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String memberYou(String name);

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @continueSwiping.
  ///
  /// In en, this message translates to:
  /// **'Continue Swiping'**
  String get continueSwiping;

  /// No description provided for @viewMatches.
  ///
  /// In en, this message translates to:
  /// **'View Matches'**
  String get viewMatches;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get leaveGroup;

  /// No description provided for @enterNameAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enter name and select location'**
  String get enterNameAndLocation;

  /// No description provided for @groupCreated.
  ///
  /// In en, this message translates to:
  /// **'Group created successfully!'**
  String get groupCreated;

  /// No description provided for @timeLimitRange.
  ///
  /// In en, this message translates to:
  /// **'Time limit must be between 1 and 120 mins'**
  String get timeLimitRange;

  /// No description provided for @swipeLimitRange.
  ///
  /// In en, this message translates to:
  /// **'Swipe limit must be between 1 and 100'**
  String get swipeLimitRange;

  /// No description provided for @sessionStarted.
  ///
  /// In en, this message translates to:
  /// **'Session started!'**
  String get sessionStarted;

  /// No description provided for @joinGroupViaInvite.
  ///
  /// In en, this message translates to:
  /// **'Join Group via Invite'**
  String get joinGroupViaInvite;

  /// No description provided for @inviteCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite Code (6 chars)'**
  String get inviteCodeFieldLabel;

  /// No description provided for @enterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter an Invite Code'**
  String get enterInviteCode;

  /// No description provided for @joinedGroup.
  ///
  /// In en, this message translates to:
  /// **'Successfully joined group!'**
  String get joinedGroup;

  /// No description provided for @leaveGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Group?'**
  String get leaveGroupTitle;

  /// No description provided for @leaveGroupBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this group?'**
  String get leaveGroupBody;

  /// No description provided for @leftGroup.
  ///
  /// In en, this message translates to:
  /// **'Left group'**
  String get leftGroup;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Group'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGroupBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \'{name}\'? This cannot be undone.'**
  String deleteGroupBody(String name);

  /// No description provided for @joinedViaLink.
  ///
  /// In en, this message translates to:
  /// **'Joined group via link!'**
  String get joinedViaLink;

  /// No description provided for @joiningGroup.
  ///
  /// In en, this message translates to:
  /// **'Joining Group...'**
  String get joiningGroup;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @loginToViewProfile.
  ///
  /// In en, this message translates to:
  /// **'Please login to view your profile'**
  String get loginToViewProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get accountInfo;

  /// No description provided for @noEmail.
  ///
  /// In en, this message translates to:
  /// **'No email provided'**
  String get noEmail;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayNameLabel;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated!'**
  String get profileUpdated;

  /// No description provided for @userFallbackName.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallbackName;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsAppSection;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegalSection;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How your data is used'**
  String get privacySubtitle;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @securitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How your account is protected'**
  String get securitySubtitle;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this device'**
  String get logoutSubtitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to log out?'**
  String get logoutConfirm;

  /// No description provided for @privacyWhatWeStore.
  ///
  /// In en, this message translates to:
  /// **'What we process'**
  String get privacyWhatWeStore;

  /// No description provided for @privacyItemLocation.
  ///
  /// In en, this message translates to:
  /// **'• Location only with your permission, for places nearby, the stamp book check-in and, if you turn it on, your trip group. Only your latest point is stored then, while the trip runs.'**
  String get privacyItemLocation;

  /// No description provided for @privacyWhereStored.
  ///
  /// In en, this message translates to:
  /// **'Where it is stored'**
  String get privacyWhereStored;

  /// No description provided for @privacyWhereStoredBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored with Google Firebase, the database in Frankfurt am Main. Maps come from Mapbox, place photos through Cloudflare. Place data comes from OpenStreetMap, Wikidata, Wikimedia Commons and Overture Maps. We don\'t sell data or use ad tracking.'**
  String get privacyWhereStoredBody;

  /// No description provided for @privacyRights.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get privacyRights;

  /// No description provided for @privacyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'You can request access, correction, deletion and restriction, and withdraw consent at any time. You can delete your account yourself under Settings → Delete account.'**
  String get privacyRightsBody;

  /// No description provided for @privacyItemAccount.
  ///
  /// In en, this message translates to:
  /// **'• Account: email address, display name, profile picture and, optionally, your PayPal.Me name. Trip members see your name, picture and PayPal.Me name, never your email.'**
  String get privacyItemAccount;

  /// No description provided for @privacyItemTrips.
  ///
  /// In en, this message translates to:
  /// **'• Trips: members, swipes, wishlist, day plans, costs, packing list and the photo album, visible to the trip\'s members.'**
  String get privacyItemTrips;

  /// No description provided for @privacyItemReceipts.
  ///
  /// In en, this message translates to:
  /// **'• Receipt photos are read on your device and never uploaded. We store only the recognised items.'**
  String get privacyItemReceipts;

  /// No description provided for @privacyItemDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'• Crash reports through Firebase Crashlytics (90 days) and a push token if you allow notifications.'**
  String get privacyItemDiagnostics;

  /// No description provided for @privacyFullPolicy.
  ///
  /// In en, this message translates to:
  /// **'Full privacy policy'**
  String get privacyFullPolicy;

  /// No description provided for @securityHeader.
  ///
  /// In en, this message translates to:
  /// **'How your account is protected'**
  String get securityHeader;

  /// No description provided for @securityItemAuth.
  ///
  /// In en, this message translates to:
  /// **'✓ Sign-in handled by Firebase Authentication'**
  String get securityItemAuth;

  /// No description provided for @securityItemHttps.
  ///
  /// In en, this message translates to:
  /// **'✓ All data is sent over encrypted connections (HTTPS)'**
  String get securityItemHttps;

  /// No description provided for @securityTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get securityTips;

  /// No description provided for @securityTipPassword.
  ///
  /// In en, this message translates to:
  /// **'• Use a strong, unique password'**
  String get securityTipPassword;

  /// No description provided for @securityTipLogout.
  ///
  /// In en, this message translates to:
  /// **'• Log out on shared devices'**
  String get securityTipLogout;

  /// No description provided for @securityTipUpdate.
  ///
  /// In en, this message translates to:
  /// **'• Keep the app up to date'**
  String get securityTipUpdate;

  /// No description provided for @securityComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Changing your password and two-factor authentication are coming in a future version.'**
  String get securityComingSoon;

  /// No description provided for @createAccountToManage.
  ///
  /// In en, this message translates to:
  /// **'Create an account to manage your profile and log in on other devices.'**
  String get createAccountToManage;

  /// No description provided for @tagTouristAttraction.
  ///
  /// In en, this message translates to:
  /// **'Sight'**
  String get tagTouristAttraction;

  /// No description provided for @tagMuseum.
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get tagMuseum;

  /// No description provided for @tagArtGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get tagArtGallery;

  /// No description provided for @tagArt.
  ///
  /// In en, this message translates to:
  /// **'Art'**
  String get tagArt;

  /// No description provided for @tagCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get tagCulture;

  /// No description provided for @tagHistoricalLandmark.
  ///
  /// In en, this message translates to:
  /// **'Historic site'**
  String get tagHistoricalLandmark;

  /// No description provided for @tagCulturalLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get tagCulturalLandmark;

  /// No description provided for @tagLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get tagLandmark;

  /// No description provided for @tagHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tagHistory;

  /// No description provided for @tagChurch.
  ///
  /// In en, this message translates to:
  /// **'Place of worship'**
  String get tagChurch;

  /// No description provided for @tagPark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get tagPark;

  /// No description provided for @tagGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get tagGarden;

  /// No description provided for @tagMonument.
  ///
  /// In en, this message translates to:
  /// **'Monument'**
  String get tagMonument;

  /// No description provided for @tagNationalPark.
  ///
  /// In en, this message translates to:
  /// **'National park'**
  String get tagNationalPark;

  /// No description provided for @tagObservationDeck.
  ///
  /// In en, this message translates to:
  /// **'Observation deck'**
  String get tagObservationDeck;

  /// No description provided for @tagTheater.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get tagTheater;

  /// No description provided for @tagPlayground.
  ///
  /// In en, this message translates to:
  /// **'Playground'**
  String get tagPlayground;

  /// No description provided for @tagShoppingMall.
  ///
  /// In en, this message translates to:
  /// **'Shopping mall'**
  String get tagShoppingMall;

  /// No description provided for @tagNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get tagNature;

  /// No description provided for @tagNaturalFeature.
  ///
  /// In en, this message translates to:
  /// **'Nature spot'**
  String get tagNaturalFeature;

  /// No description provided for @tagOutdoors.
  ///
  /// In en, this message translates to:
  /// **'Outdoors'**
  String get tagOutdoors;

  /// No description provided for @tagBeach.
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get tagBeach;

  /// No description provided for @tagViewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get tagViewpoint;

  /// No description provided for @tagHiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get tagHiking;

  /// No description provided for @tagFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tagFamily;

  /// No description provided for @tagScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get tagScience;

  /// No description provided for @tagZoo.
  ///
  /// In en, this message translates to:
  /// **'Zoo'**
  String get tagZoo;

  /// No description provided for @tagAquarium.
  ///
  /// In en, this message translates to:
  /// **'Aquarium'**
  String get tagAquarium;

  /// No description provided for @tagAmusementPark.
  ///
  /// In en, this message translates to:
  /// **'Theme park'**
  String get tagAmusementPark;

  /// No description provided for @tagShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get tagShopping;

  /// No description provided for @tagMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get tagMarket;

  /// No description provided for @tagNightlife.
  ///
  /// In en, this message translates to:
  /// **'Nightlife'**
  String get tagNightlife;

  /// No description provided for @tagMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get tagMusic;

  /// No description provided for @tagArchitecture.
  ///
  /// In en, this message translates to:
  /// **'Architecture'**
  String get tagArchitecture;

  /// No description provided for @tagPhotoSpot.
  ///
  /// In en, this message translates to:
  /// **'Photo spot'**
  String get tagPhotoSpot;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo last swipe'**
  String get undo;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'Brought back'**
  String get undone;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @sessionLive.
  ///
  /// In en, this message translates to:
  /// **'Session in progress'**
  String get sessionLive;

  /// No description provided for @sessionTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String sessionTimeLeft(int minutes);

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'your progress'**
  String get yourProgress;

  /// No description provided for @memberDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get memberDone;

  /// No description provided for @whoIsSwiping.
  ///
  /// In en, this message translates to:
  /// **'Who\'s still swiping?'**
  String get whoIsSwiping;

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match!'**
  String get matchTitle;

  /// No description provided for @matchBody.
  ///
  /// In en, this message translates to:
  /// **'{place} made your list.'**
  String matchBody(String place);

  /// No description provided for @matchVotes.
  ///
  /// In en, this message translates to:
  /// **'{likes} of {total} likes'**
  String matchVotes(int likes, int total);

  /// No description provided for @matchSeeResults.
  ///
  /// In en, this message translates to:
  /// **'See all results'**
  String get matchSeeResults;

  /// No description provided for @matchOpenPlace.
  ///
  /// In en, this message translates to:
  /// **'View place'**
  String get matchOpenPlace;

  /// No description provided for @onboarding1Lead.
  ///
  /// In en, this message translates to:
  /// **'Plan together,'**
  String get onboarding1Lead;

  /// No description provided for @onboarding1Accent.
  ///
  /// In en, this message translates to:
  /// **'without endless chats.'**
  String get onboarding1Accent;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Collect ideas, vote and see right away what everyone likes.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Lead.
  ///
  /// In en, this message translates to:
  /// **'Ideas become'**
  String get onboarding2Lead;

  /// No description provided for @onboarding2Accent.
  ///
  /// In en, this message translates to:
  /// **'a day plan.'**
  String get onboarding2Accent;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Out We Go turns your favourite places into short walks on the map, day by day.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Lead.
  ///
  /// In en, this message translates to:
  /// **'Split costs,'**
  String get onboarding3Lead;

  /// No description provided for @onboarding3Accent.
  ///
  /// In en, this message translates to:
  /// **'no maths.'**
  String get onboarding3Accent;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Add who paid for what. Out We Go shows who owes whom and how much.'**
  String get onboarding3Body;

  /// No description provided for @onboardingGuest.
  ///
  /// In en, this message translates to:
  /// **'Just look around as a guest'**
  String get onboardingGuest;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All · {count}'**
  String filterAll(int count);

  /// No description provided for @profileStats.
  ///
  /// In en, this message translates to:
  /// **'{favorites, plural, =1{1 favorite} other{{favorites} favorites}} · {groups, plural, =1{1 trip} other{{groups} trips}}'**
  String profileStats(int favorites, int groups);

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestName;

  /// No description provided for @guestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get guestSubtitle;

  /// No description provided for @loginHeadline.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginHeadline;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your favorite places are waiting.'**
  String get loginSubtitle;

  /// No description provided for @registerHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your adventure starts here.'**
  String get registerHeadline;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save places and plan together.'**
  String get registerSubtitle;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;

  /// No description provided for @nearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get locationTitle;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @currentLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Places around you'**
  String get currentLocationSubtitle;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get searchCity;

  /// No description provided for @popularDestinations.
  ///
  /// In en, this message translates to:
  /// **'Popular destinations'**
  String get popularDestinations;

  /// No description provided for @noCityFound.
  ///
  /// In en, this message translates to:
  /// **'No matching city'**
  String get noCityFound;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @interestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interestsTitle;

  /// No description provided for @interestAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get interestAll;

  /// No description provided for @interestsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows places that match at least one.'**
  String get interestsHint;

  /// No description provided for @radiusTitle.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get radiusTitle;

  /// No description provided for @radiusKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String radiusKm(int km);

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Show places'**
  String get applyFilters;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilters;

  /// No description provided for @interestCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture & museums'**
  String get interestCulture;

  /// No description provided for @interestNature.
  ///
  /// In en, this message translates to:
  /// **'Nature & parks'**
  String get interestNature;

  /// No description provided for @interestHistory.
  ///
  /// In en, this message translates to:
  /// **'Sights & history'**
  String get interestHistory;

  /// No description provided for @interestBeach.
  ///
  /// In en, this message translates to:
  /// **'Beaches'**
  String get interestBeach;

  /// No description provided for @interestViews.
  ///
  /// In en, this message translates to:
  /// **'Viewpoints'**
  String get interestViews;

  /// No description provided for @interestFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get interestFamily;

  /// No description provided for @interestNightlife.
  ///
  /// In en, this message translates to:
  /// **'Nightlife'**
  String get interestNightlife;

  /// No description provided for @interestShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get interestShopping;

  /// No description provided for @emptyNoPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No places here yet'**
  String get emptyNoPlacesTitle;

  /// No description provided for @emptyNoPlacesBody.
  ///
  /// In en, this message translates to:
  /// **'We don\'t have places for {place} yet. Try another destination.'**
  String emptyNoPlacesBody(String place);

  /// No description provided for @emptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your filters'**
  String get emptyFilteredTitle;

  /// No description provided for @emptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Try other interests or a larger distance.'**
  String get emptyFilteredBody;

  /// No description provided for @changePlace.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get changePlace;

  /// No description provided for @locationNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you right now?'**
  String get locationNeededTitle;

  /// No description provided for @locationNeededDenied.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t shared your location. Pick a city to see places there, or allow location access.'**
  String get locationNeededDenied;

  /// No description provided for @locationNeededServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off on this device. Pick a city, or turn them on.'**
  String get locationNeededServicesOff;

  /// No description provided for @locationNeededNoFix.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location just now. Pick a city, or try again.'**
  String get locationNeededNoFix;

  /// No description provided for @locationPickCity.
  ///
  /// In en, this message translates to:
  /// **'Pick a city'**
  String get locationPickCity;

  /// No description provided for @locationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get locationAllow;

  /// No description provided for @locationTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on location'**
  String get locationTurnOn;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeTitle;

  /// No description provided for @promptBestTime.
  ///
  /// In en, this message translates to:
  /// **'Best time'**
  String get promptBestTime;

  /// No description provided for @promptInsiderTip.
  ///
  /// In en, this message translates to:
  /// **'Insider tip'**
  String get promptInsiderTip;

  /// No description provided for @promptDontMiss.
  ///
  /// In en, this message translates to:
  /// **'Don\'t miss'**
  String get promptDontMiss;

  /// No description provided for @promptGoodFor.
  ///
  /// In en, this message translates to:
  /// **'Perfect for'**
  String get promptGoodFor;

  /// No description provided for @promptFunFact.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get promptFunFact;

  /// No description provided for @photoCreditShort.
  ///
  /// In en, this message translates to:
  /// **'Photo: {author}'**
  String photoCreditShort(String author);

  /// No description provided for @photoCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get photoCreditsTitle;

  /// No description provided for @photoCreditsHint.
  ///
  /// In en, this message translates to:
  /// **'Photos belong to their authors and are shown under the terms listed.'**
  String get photoCreditsHint;

  /// No description provided for @photoCreditUnknownAuthor.
  ///
  /// In en, this message translates to:
  /// **'Unknown author'**
  String get photoCreditUnknownAuthor;

  /// No description provided for @photoCreditGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get photoCreditGoogle;

  /// No description provided for @photoCreditWikimedia.
  ///
  /// In en, this message translates to:
  /// **'Wikimedia Commons'**
  String get photoCreditWikimedia;

  /// No description provided for @photoCreditNumber.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photoCreditNumber(int number);

  /// No description provided for @errorOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get errorOpenLink;

  /// No description provided for @mapsChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Get directions with'**
  String get mapsChooseTitle;

  /// No description provided for @appleMaps.
  ///
  /// In en, this message translates to:
  /// **'Apple Maps'**
  String get appleMaps;

  /// No description provided for @googleMaps.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get googleMaps;

  /// No description provided for @fromCalendar.
  ///
  /// In en, this message translates to:
  /// **'From calendar'**
  String get fromCalendar;

  /// No description provided for @calendarPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a trip from your calendar'**
  String get calendarPickTitle;

  /// No description provided for @calendarPickHint.
  ///
  /// In en, this message translates to:
  /// **'We use the event\'s title, place and dates for the group. Nothing else leaves your phone.'**
  String get calendarPickHint;

  /// No description provided for @calendarPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Out We Go has no access to your calendar. You can allow it in the iPhone or Android settings.'**
  String get calendarPermissionDenied;

  /// No description provided for @errorLoadCalendar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your calendar.'**
  String get errorLoadCalendar;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events in your calendar.'**
  String get calendarNoEvents;

  /// No description provided for @calendarCityNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t recognise the city. Please pick it.'**
  String get calendarCityNotFound;

  /// No description provided for @tripDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Travel dates (optional)'**
  String get tripDatesLabel;

  /// No description provided for @clearTripDates.
  ///
  /// In en, this message translates to:
  /// **'Remove dates'**
  String get clearTripDates;

  /// No description provided for @textSourceWikipedia.
  ///
  /// In en, this message translates to:
  /// **'Text: Wikipedia, CC BY-SA'**
  String get textSourceWikipedia;

  /// No description provided for @openingHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get openingHoursLabel;

  /// No description provided for @websiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get websiteLabel;

  /// No description provided for @osmAttribution.
  ///
  /// In en, this message translates to:
  /// **'Map data: © OpenStreetMap contributors'**
  String get osmAttribution;

  /// No description provided for @openingHoursWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Mon,Tue,Wed,Thu,Fri,Sat,Sun'**
  String get openingHoursWeekdays;

  /// No description provided for @openingHoursMonths.
  ///
  /// In en, this message translates to:
  /// **'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec'**
  String get openingHoursMonths;

  /// No description provided for @openingHoursDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get openingHoursDaily;

  /// No description provided for @openingHoursAlwaysOpen.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get openingHoursAlwaysOpen;

  /// No description provided for @openingHoursClosed.
  ///
  /// In en, this message translates to:
  /// **'closed'**
  String get openingHoursClosed;

  /// No description provided for @openingHoursPublicHolidays.
  ///
  /// In en, this message translates to:
  /// **'public holidays'**
  String get openingHoursPublicHolidays;

  /// No description provided for @openingHoursSchoolHolidays.
  ///
  /// In en, this message translates to:
  /// **'school holidays'**
  String get openingHoursSchoolHolidays;

  /// No description provided for @openingHoursSunrise.
  ///
  /// In en, this message translates to:
  /// **'sunrise'**
  String get openingHoursSunrise;

  /// No description provided for @openingHoursSunset.
  ///
  /// In en, this message translates to:
  /// **'sunset'**
  String get openingHoursSunset;

  /// No description provided for @openingHoursEaster.
  ///
  /// In en, this message translates to:
  /// **'Easter'**
  String get openingHoursEaster;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsNone.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get reviewsNone;

  /// No description provided for @reviewsFew.
  ///
  /// In en, this message translates to:
  /// **'Only a few reviews so far. The average appears from 3 reviews.'**
  String get reviewsFew;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @reviewWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get reviewWrite;

  /// No description provided for @reviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get reviewEdit;

  /// No description provided for @reviewSignInToWrite.
  ///
  /// In en, this message translates to:
  /// **'Sign in to write a review'**
  String get reviewSignInToWrite;

  /// No description provided for @reviewSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your review'**
  String get reviewSheetTitle;

  /// No description provided for @reviewTextHint.
  ///
  /// In en, this message translates to:
  /// **'What did you like? (optional)'**
  String get reviewTextHint;

  /// No description provided for @reviewRatingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose 1 to 5 stars.'**
  String get reviewRatingRequired;

  /// No description provided for @reviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your review!'**
  String get reviewSaved;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Review deleted.'**
  String get reviewDeleted;

  /// No description provided for @reviewDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get reviewDeleteButton;

  /// No description provided for @reviewReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reviewReport;

  /// No description provided for @reviewReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this review?'**
  String get reviewReportTitle;

  /// No description provided for @reviewReportBody.
  ///
  /// In en, this message translates to:
  /// **'The text will be hidden until we have checked it.'**
  String get reviewReportBody;

  /// No description provided for @reviewReported.
  ///
  /// In en, this message translates to:
  /// **'Thanks. The review is hidden for now.'**
  String get reviewReported;

  /// No description provided for @reviewAnonymousAuthor.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get reviewAnonymousAuthor;

  /// No description provided for @reviewYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get reviewYou;

  /// No description provided for @reviewStarsLabel.
  ///
  /// In en, this message translates to:
  /// **'{stars} of 5 stars'**
  String reviewStarsLabel(int stars);

  /// No description provided for @errorSaveReview.
  ///
  /// In en, this message translates to:
  /// **'Your review could not be saved.'**
  String get errorSaveReview;

  /// No description provided for @errorLoadReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews could not be loaded.'**
  String get errorLoadReviews;

  /// No description provided for @favoritesMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get favoritesMapTitle;

  /// No description provided for @favoritesShowMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get favoritesShowMap;

  /// No description provided for @favoritesMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your favorites will appear here as pins.'**
  String get favoritesMapEmpty;

  /// No description provided for @mapsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The map is not set up in this build yet (Mapbox token missing).'**
  String get mapsNotConfigured;

  /// No description provided for @dayPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Day plan'**
  String get dayPlanTitle;

  /// No description provided for @dayPlanSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the places for your day plan.'**
  String get dayPlanSelectHint;

  /// No description provided for @dayPlanSelectPlace.
  ///
  /// In en, this message translates to:
  /// **'Select for the day plan'**
  String get dayPlanSelectPlace;

  /// No description provided for @dayPlanCreate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create day plan (1 place)} other{Create day plan ({count} places)}}'**
  String dayPlanCreate(int count);

  /// No description provided for @dayPlanView.
  ///
  /// In en, this message translates to:
  /// **'View day plan'**
  String get dayPlanView;

  /// No description provided for @dayPlanEndNearMe.
  ///
  /// In en, this message translates to:
  /// **'End near me'**
  String get dayPlanEndNearMe;

  /// No description provided for @dayPlanStartNearMe.
  ///
  /// In en, this message translates to:
  /// **'Start near me'**
  String get dayPlanStartNearMe;

  /// No description provided for @dayPlanEndNearMeHint.
  ///
  /// In en, this message translates to:
  /// **'Starts at the farthest place, so you finish near where you\'re staying.'**
  String get dayPlanEndNearMeHint;

  /// No description provided for @dayPlanStartNearMeHint.
  ///
  /// In en, this message translates to:
  /// **'Starts at the closest place and works outwards.'**
  String get dayPlanStartNearMeHint;

  /// No description provided for @dayPlanNoLocation.
  ///
  /// In en, this message translates to:
  /// **'You\'re not near these places, so the route starts at the first stop. Drag to change it.'**
  String get dayPlanNoLocation;

  /// No description provided for @dayPlanLeg.
  ///
  /// In en, this message translates to:
  /// **'{distance} as the crow flies'**
  String dayPlanLeg(String distance);

  /// No description provided for @dayPlanTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {distance} as the crow flies'**
  String dayPlanTotal(String distance);

  /// No description provided for @dayPlanOpenRoute.
  ///
  /// In en, this message translates to:
  /// **'Open route in Google Maps'**
  String get dayPlanOpenRoute;

  /// No description provided for @dayPlanRouteCapped.
  ///
  /// In en, this message translates to:
  /// **'Google Maps shows up to 10 stops; the first 10 are opened.'**
  String get dayPlanRouteCapped;

  /// No description provided for @dayPlanAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the group creator can change the day plan.'**
  String get dayPlanAdminOnly;

  /// No description provided for @dayPlanNone.
  ///
  /// In en, this message translates to:
  /// **'No day plan yet.'**
  String get dayPlanNone;

  /// No description provided for @errorSaveDayPlan.
  ///
  /// In en, this message translates to:
  /// **'The day plan could not be saved.'**
  String get errorSaveDayPlan;

  /// No description provided for @distanceKmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKmValue(String km);

  /// No description provided for @distanceMetersValue.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String distanceMetersValue(int meters);

  /// No description provided for @matchStamp.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get matchStamp;

  /// No description provided for @limitTimeShort.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get limitTimeShort;

  /// No description provided for @sessionSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get sessionSetupTitle;

  /// No description provided for @sessionSwipesValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 swipe} other{{count} swipes}}'**
  String sessionSwipesValue(int count);

  /// No description provided for @sessionMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String sessionMinutesValue(int count);

  /// No description provided for @sessionLimitLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get sessionLimitLess;

  /// No description provided for @sessionLimitMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get sessionLimitMore;

  /// No description provided for @dayPlanEndShort.
  ///
  /// In en, this message translates to:
  /// **'End near me'**
  String get dayPlanEndShort;

  /// No description provided for @dayPlanStartShort.
  ///
  /// In en, this message translates to:
  /// **'Start near me'**
  String get dayPlanStartShort;

  /// No description provided for @placeSectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get placeSectionInfo;

  /// No description provided for @placeSectionSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get placeSectionSources;

  /// No description provided for @tagRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get tagRestaurant;

  /// No description provided for @tagCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get tagCafe;

  /// No description provided for @tagBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get tagBar;

  /// No description provided for @tagPub.
  ///
  /// In en, this message translates to:
  /// **'Pub'**
  String get tagPub;

  /// No description provided for @tagBiergarten.
  ///
  /// In en, this message translates to:
  /// **'Beer garden'**
  String get tagBiergarten;

  /// No description provided for @tagNightClub.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get tagNightClub;

  /// No description provided for @interestFood.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get interestFood;

  /// No description provided for @homeHeadlineCity.
  ///
  /// In en, this message translates to:
  /// **'What are we doing in {city} today?'**
  String homeHeadlineCity(String city);

  /// No description provided for @homeHeadlineNearby.
  ///
  /// In en, this message translates to:
  /// **'What are we doing today?'**
  String get homeHeadlineNearby;

  /// No description provided for @homeStartSwiping.
  ///
  /// In en, this message translates to:
  /// **'Start swiping'**
  String get homeStartSwiping;

  /// No description provided for @homeStartSwipingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No places yet} =1{1 place waiting for you} other{{count} places waiting for you}}'**
  String homeStartSwipingCount(int count);

  /// No description provided for @homeSectionMustSees.
  ///
  /// In en, this message translates to:
  /// **'Must-sees'**
  String get homeSectionMustSees;

  /// No description provided for @homeSectionTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight'**
  String get homeSectionTonight;

  /// No description provided for @homeSectionHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get homeSectionHiddenGems;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeSeeAll;

  /// No description provided for @homeVenuesComingTitle.
  ///
  /// In en, this message translates to:
  /// **'Bars & restaurants coming soon'**
  String get homeVenuesComingTitle;

  /// No description provided for @homeVenuesComingBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re collecting the best spots for your evening.'**
  String get homeVenuesComingBody;

  /// No description provided for @collectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Try another city.'**
  String get collectionEmpty;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @profileFavoritesMap.
  ///
  /// In en, this message translates to:
  /// **'Favorites on the map'**
  String get profileFavoritesMap;

  /// No description provided for @inviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'ABC123'**
  String get inviteCodeHint;

  /// No description provided for @paypalHandleTitle.
  ///
  /// In en, this message translates to:
  /// **'PayPal.me name'**
  String get paypalHandleTitle;

  /// No description provided for @paypalHandleNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get paypalHandleNone;

  /// No description provided for @paypalHandleBody.
  ///
  /// In en, this message translates to:
  /// **'Trip members can pay you back through your paypal.me link. Optional.'**
  String get paypalHandleBody;

  /// No description provided for @paypalHandlePrefix.
  ///
  /// In en, this message translates to:
  /// **'paypal.me/'**
  String get paypalHandlePrefix;

  /// No description provided for @paypalHandleHint.
  ///
  /// In en, this message translates to:
  /// **'yourname'**
  String get paypalHandleHint;

  /// No description provided for @tripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripsTitle;

  /// No description provided for @tripsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned trips'**
  String get tripsPlanned;

  /// No description provided for @tripsPast.
  ///
  /// In en, this message translates to:
  /// **'Past trips'**
  String get tripsPast;

  /// No description provided for @tripsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to next?'**
  String get tripsEmptyTitle;

  /// No description provided for @tripsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Plan together, swipe ideas and split the costs.'**
  String get tripsEmptyBody;

  /// No description provided for @tripNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a new trip'**
  String get tripNewTitle;

  /// No description provided for @tripJoinByCode.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get tripJoinByCode;

  /// No description provided for @tripCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create trip'**
  String get tripCreateButton;

  /// No description provided for @tripCountdown.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{tomorrow} other{in {days} days}}'**
  String tripCountdown(int days);

  /// No description provided for @tripOngoing.
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get tripOngoing;

  /// No description provided for @tripPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String tripPeopleCount(int count);

  /// No description provided for @tripOpenPolls.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open poll} other{{count} open polls}}'**
  String tripOpenPolls(int count);

  /// No description provided for @tripTabPlan.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tripTabPlan;

  /// No description provided for @tripStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'How this trip works'**
  String get tripStepsTitle;

  /// No description provided for @tripStepsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String tripStepsProgress(int done, int total);

  /// No description provided for @tripStepSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe places'**
  String get tripStepSwipeTitle;

  /// No description provided for @tripGuideSwipeBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe through places at your destination: right if you like one, left if not. Places the group likes land on the wishlist.'**
  String get tripGuideSwipeBody;

  /// No description provided for @tripStepSwipeButton.
  ///
  /// In en, this message translates to:
  /// **'Start swiping'**
  String get tripStepSwipeButton;

  /// No description provided for @tripStepFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get tripStepFriendsTitle;

  /// No description provided for @tripStepFriendsBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone swipes on their own phone. The more join, the better the matches. Works alone too.'**
  String get tripStepFriendsBody;

  /// No description provided for @tripStepWishlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill the wishlist'**
  String get tripStepWishlistTitle;

  /// No description provided for @tripStepWishlistBody.
  ///
  /// In en, this message translates to:
  /// **'Collect at least 3 places: by swiping, with search or with \"+ Idea\".'**
  String get tripStepWishlistBody;

  /// No description provided for @tripStepWishlistButton.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get tripStepWishlistButton;

  /// No description provided for @tripStepPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Create the day plan'**
  String get tripStepPlanTitle;

  /// No description provided for @tripStepPlanBody.
  ///
  /// In en, this message translates to:
  /// **'The app spreads your wishlist over the trip days, with a route on the map. You can change everything afterwards.'**
  String get tripStepPlanBody;

  /// No description provided for @tripStepPlanEarly.
  ///
  /// In en, this message translates to:
  /// **'Create the day plan now'**
  String get tripStepPlanEarly;

  /// No description provided for @tripStepsDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip planned'**
  String get tripStepsDoneTitle;

  /// No description provided for @tripStepsOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get tripStepsOptional;

  /// No description provided for @tripStepsTitleSolo.
  ///
  /// In en, this message translates to:
  /// **'How this trip works'**
  String get tripStepsTitleSolo;

  /// No description provided for @tripGuideSwipeBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Swipe through places at your destination: right if you like one, left if not. What you like lands on the wishlist.'**
  String get tripGuideSwipeBodySolo;

  /// No description provided for @tripStepWishlistBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Collect at least 3 places: by swiping, with search or with \"+ Idea\".'**
  String get tripStepWishlistBodySolo;

  /// No description provided for @tripStepPlanBodySolo.
  ///
  /// In en, this message translates to:
  /// **'The app spreads your wishlist over the trip days, with a route on the map. You can change everything afterwards.'**
  String get tripStepPlanBodySolo;

  /// No description provided for @tripStepPlanNeedsDatesSolo.
  ///
  /// In en, this message translates to:
  /// **'Set your travel dates first, otherwise everything lands on one day.'**
  String get tripStepPlanNeedsDatesSolo;

  /// No description provided for @tripMapNoPlanBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Your day plan appears here with its route once you have created it. This is how you get there:'**
  String get tripMapNoPlanBodySolo;

  /// No description provided for @tripWishlistEmptySolo.
  ///
  /// In en, this message translates to:
  /// **'Collect what you want to see and do. Ideas with a place go into the day plan.'**
  String get tripWishlistEmptySolo;

  /// No description provided for @tripExpensesEmptySolo.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet. Add what you spend on the trip to keep track of your budget.'**
  String get tripExpensesEmptySolo;

  /// No description provided for @journalEmptyBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Upload your trip photos to keep them in one place.'**
  String get journalEmptyBodySolo;

  /// No description provided for @recapPlacesSolo.
  ///
  /// In en, this message translates to:
  /// **'Your places'**
  String get recapPlacesSolo;

  /// No description provided for @tripSpentSolo.
  ///
  /// In en, this message translates to:
  /// **'You spent'**
  String get tripSpentSolo;

  /// No description provided for @receiptItemsSolo.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get receiptItemsSolo;

  /// No description provided for @tripCreatedSwipe.
  ///
  /// In en, this message translates to:
  /// **'Start swiping'**
  String get tripCreatedSwipe;

  /// No description provided for @tripStepPlanNeedsDates.
  ///
  /// In en, this message translates to:
  /// **'Set your travel dates first, otherwise everything lands on one day.'**
  String get tripStepPlanNeedsDates;

  /// No description provided for @tripStepPlanOneDay.
  ///
  /// In en, this message translates to:
  /// **'Create it for one day anyway'**
  String get tripStepPlanOneDay;

  /// No description provided for @swipeHintTitle.
  ///
  /// In en, this message translates to:
  /// **'How swiping works'**
  String get swipeHintTitle;

  /// No description provided for @swipeHintBody.
  ///
  /// In en, this message translates to:
  /// **'Swipe right or tap ♥ if you like a place, left or ✕ if not. ★ is a super-like. Tap the card for details.'**
  String get swipeHintBody;

  /// No description provided for @swipeHintGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get swipeHintGotIt;

  /// No description provided for @tripSectionOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'For the trip'**
  String get tripSectionOnTheWay;

  /// No description provided for @tripPhrasesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Key phrases for the local language'**
  String get tripPhrasesSubtitle;

  /// No description provided for @tripMapNoPlanBody.
  ///
  /// In en, this message translates to:
  /// **'Your day plan appears here with its route once you have created it. This is how you get there:'**
  String get tripMapNoPlanBody;

  /// No description provided for @tripTabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tripTabMap;

  /// No description provided for @tripTabJournal.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get tripTabJournal;

  /// No description provided for @tripTabCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get tripTabCosts;

  /// No description provided for @tripInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get tripInvite;

  /// No description provided for @tripInviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get tripInviteFriends;

  /// No description provided for @tripInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join our trip \"{trip}\" on Out We Go: {link}\n\nWith the app: open Trips, tap + and enter the code {code}.'**
  String tripInviteMessage(String trip, String code, String link);

  /// No description provided for @tripInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invitation copied. Paste it into a chat.'**
  String get tripInviteCopied;

  /// No description provided for @tripLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave trip'**
  String get tripLeave;

  /// No description provided for @tripDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete trip'**
  String get tripDelete;

  /// No description provided for @tripNewPoll.
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get tripNewPoll;

  /// No description provided for @tripPollQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Question, e.g. Where do we stay?'**
  String get tripPollQuestionHint;

  /// No description provided for @tripPollOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String tripPollOptionHint(int number);

  /// No description provided for @tripPollAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get tripPollAddOption;

  /// No description provided for @tripPollCreate.
  ///
  /// In en, this message translates to:
  /// **'Start poll'**
  String get tripPollCreate;

  /// No description provided for @tripPollVoted.
  ///
  /// In en, this message translates to:
  /// **'{voters} of {members} voted'**
  String tripPollVoted(int voters, int members);

  /// No description provided for @tripPollClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tripPollClosed;

  /// No description provided for @tripPollClose.
  ///
  /// In en, this message translates to:
  /// **'End poll'**
  String get tripPollClose;

  /// No description provided for @tripPollReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen poll'**
  String get tripPollReopen;

  /// No description provided for @tripWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get tripWishlist;

  /// No description provided for @tripAddIdea.
  ///
  /// In en, this message translates to:
  /// **'+ Idea'**
  String get tripAddIdea;

  /// No description provided for @tripWishlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'Collect what you want to see and do. Ideas with a place go into the day plan.'**
  String get tripWishlistEmpty;

  /// No description provided for @tripAddIdeaTitle.
  ///
  /// In en, this message translates to:
  /// **'New idea'**
  String get tripAddIdeaTitle;

  /// No description provided for @tripIdeaHint.
  ///
  /// In en, this message translates to:
  /// **'Place, activity or link'**
  String get tripIdeaHint;

  /// No description provided for @tripAddIdeaButton.
  ///
  /// In en, this message translates to:
  /// **'Add idea'**
  String get tripAddIdeaButton;

  /// No description provided for @tripIdeaSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Places in {city}'**
  String tripIdeaSuggestions(String city);

  /// No description provided for @tripIdeaBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String tripIdeaBy(String name);

  /// No description provided for @tripIdeaByYou.
  ///
  /// In en, this message translates to:
  /// **'by you'**
  String get tripIdeaByYou;

  /// No description provided for @tripIdeaFromSwipe.
  ///
  /// In en, this message translates to:
  /// **'from swiping'**
  String get tripIdeaFromSwipe;

  /// No description provided for @tripIdeaFromLink.
  ///
  /// In en, this message translates to:
  /// **'link'**
  String get tripIdeaFromLink;

  /// No description provided for @tripIdeaDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete idea?'**
  String get tripIdeaDeleteTitle;

  /// No description provided for @tripLikeIdea.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get tripLikeIdea;

  /// No description provided for @tripBuildPlan.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Build day plan from 1 idea} other{Build day plan from {count} ideas}}'**
  String tripBuildPlan(int count);

  /// No description provided for @tripSwipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect ideas by swiping'**
  String get tripSwipeTitle;

  /// No description provided for @tripSwipeSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone swipes through the same places. Afterwards you see what the group likes and can add it to the wishlist.'**
  String get tripSwipeSheetBody;

  /// No description provided for @tripSwipeLive.
  ///
  /// In en, this message translates to:
  /// **'Swipe round is running'**
  String get tripSwipeLive;

  /// No description provided for @tripImportMatches.
  ///
  /// In en, this message translates to:
  /// **'Add matches to the wishlist'**
  String get tripImportMatches;

  /// No description provided for @tripMatchesImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new matches to add} =1{1 idea added} other{{count} ideas added}}'**
  String tripMatchesImported(int count);

  /// No description provided for @tripNoPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'No day plan yet'**
  String get tripNoPlanTitle;

  /// No description provided for @tripDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {number}'**
  String tripDayN(int number);

  /// No description provided for @tripDaySummary.
  ///
  /// In en, this message translates to:
  /// **'{stops, plural, =1{1 stop} other{{stops} stops}} · {distance} on foot · {minutes} min'**
  String tripDaySummary(int stops, String distance, int minutes);

  /// No description provided for @tripDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day.'**
  String get tripDayEmpty;

  /// No description provided for @tripWalkMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min walk'**
  String tripWalkMinutes(int minutes);

  /// No description provided for @tripYouGet.
  ///
  /// In en, this message translates to:
  /// **'You get'**
  String get tripYouGet;

  /// No description provided for @tripYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get tripYouOwe;

  /// No description provided for @tripAllSettled.
  ///
  /// In en, this message translates to:
  /// **'All settled'**
  String get tripAllSettled;

  /// No description provided for @tripOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String tripOwesYou(String name);

  /// No description provided for @tripYouOweTo.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String tripYouOweTo(String name);

  /// No description provided for @tripOwes.
  ///
  /// In en, this message translates to:
  /// **'{from} owes {to}'**
  String tripOwes(String from, String to);

  /// No description provided for @tripRequestPaypal.
  ///
  /// In en, this message translates to:
  /// **'Request via PayPal link'**
  String get tripRequestPaypal;

  /// No description provided for @tripPayWithPaypal.
  ///
  /// In en, this message translates to:
  /// **'Pay {name} with PayPal'**
  String tripPayWithPaypal(String name);

  /// No description provided for @tripRequestIntro.
  ///
  /// In en, this message translates to:
  /// **'Costs for \"{trip}\":'**
  String tripRequestIntro(String trip);

  /// No description provided for @tripRequestLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}'**
  String tripRequestLine(String name, String amount);

  /// No description provided for @tripPaypalRequestLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}, {link}'**
  String tripPaypalRequestLine(String name, String amount, String link);

  /// No description provided for @tripRequestCopied.
  ///
  /// In en, this message translates to:
  /// **'Request copied. Paste it into your group chat.'**
  String get tripRequestCopied;

  /// No description provided for @tripRequestCopiedNoPaypal.
  ///
  /// In en, this message translates to:
  /// **'Request copied. Add your PayPal.me name in Settings to include a payment link.'**
  String get tripRequestCopiedNoPaypal;

  /// No description provided for @tripExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tripExpenses;

  /// No description provided for @tripExpensesTotal.
  ///
  /// In en, this message translates to:
  /// **'total {amount}'**
  String tripExpensesTotal(String amount);

  /// No description provided for @tripExpensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet. Add what someone paid for the group.'**
  String get tripExpensesEmpty;

  /// No description provided for @tripAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get tripAddExpense;

  /// No description provided for @tripExpenseTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What for? e.g. Dinner'**
  String get tripExpenseTitleHint;

  /// No description provided for @tripExpenseAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get tripExpenseAmountHint;

  /// No description provided for @tripExpensePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get tripExpensePaidBy;

  /// No description provided for @tripExpenseSplitWith.
  ///
  /// In en, this message translates to:
  /// **'Split between'**
  String get tripExpenseSplitWith;

  /// No description provided for @tripExpenseSplitEqually.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get tripExpenseSplitEqually;

  /// No description provided for @tripExpensePerPerson.
  ///
  /// In en, this message translates to:
  /// **'Split equally: {amount} per person'**
  String tripExpensePerPerson(String amount);

  /// No description provided for @tripExpenseTitleMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what the expense was for.'**
  String get tripExpenseTitleMissing;

  /// No description provided for @tripExpenseAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero, e.g. 12,50.'**
  String get tripExpenseAmountInvalid;

  /// No description provided for @tripExpenseNoParticipants.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one person.'**
  String get tripExpenseNoParticipants;

  /// No description provided for @tripExpenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get tripExpenseDeleteTitle;

  /// No description provided for @tripYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tripYou;

  /// No description provided for @tripYouPaid.
  ///
  /// In en, this message translates to:
  /// **'You paid'**
  String get tripYouPaid;

  /// No description provided for @tripSplitEqually.
  ///
  /// In en, this message translates to:
  /// **'split equally'**
  String get tripSplitEqually;

  /// No description provided for @tripSplitPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{only 1 person} other{only {count} people}}'**
  String tripSplitPeople(int count);

  /// No description provided for @tripSplitOnlyFor.
  ///
  /// In en, this message translates to:
  /// **'only for {name}'**
  String tripSplitOnlyFor(String name);

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to set a new password.'**
  String get forgotPasswordBody;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendResetLink;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @resetLinkSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get resetLinkSentTitle;

  /// No description provided for @resetLinkSentBody.
  ///
  /// In en, this message translates to:
  /// **'If there is an account for {email}, a link to reset your password is on its way. It is valid for one hour. Also check your spam folder.'**
  String resetLinkSentBody(String email);

  /// No description provided for @resendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resendResetLink;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds} s'**
  String resendIn(int seconds);

  /// No description provided for @useOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useOtherEmail;

  /// No description provided for @resetLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be sent. Please try again.'**
  String get resetLinkFailed;

  /// No description provided for @resetPasswordSetting.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPasswordSetting;

  /// No description provided for @resetPasswordSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a link to set a new password'**
  String get resetPasswordSettingSubtitle;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes:'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountItemProfile.
  ///
  /// In en, this message translates to:
  /// **'• Your profile: name, email address and profile photo'**
  String get deleteAccountItemProfile;

  /// No description provided for @deleteAccountItemActivity.
  ///
  /// In en, this message translates to:
  /// **'• Your favorites, swipes and place reviews'**
  String get deleteAccountItemActivity;

  /// No description provided for @deleteAccountItemTrips.
  ///
  /// In en, this message translates to:
  /// **'• Your membership in all trips. Trips where you are the only member are deleted completely. In shared trips, the longest-standing member becomes the organizer.'**
  String get deleteAccountItemTrips;

  /// No description provided for @deleteAccountKeptTitle.
  ///
  /// In en, this message translates to:
  /// **'What stays'**
  String get deleteAccountKeptTitle;

  /// No description provided for @deleteAccountKeptBody.
  ///
  /// In en, this message translates to:
  /// **'Expenses, ideas and polls in shared trips stay so the other members\' plans and balances remain correct. They are shown without your name.'**
  String get deleteAccountKeptBody;

  /// No description provided for @deleteAccountIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteAccountIrreversible;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your password'**
  String get deleteAccountPasswordTitle;

  /// No description provided for @deleteAccountPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, please enter your password again to delete your account.'**
  String get deleteAccountPasswordBody;

  /// No description provided for @deleteAccountReauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get deleteAccountReauthTitle;

  /// No description provided for @deleteAccountReauthBody.
  ///
  /// In en, this message translates to:
  /// **'For your security, confirm with {provider} once more. Your account is deleted right after.'**
  String deleteAccountReauthBody(String provider);

  /// No description provided for @deleteAccountReauthButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm with {provider}'**
  String deleteAccountReauthButton(String provider);

  /// No description provided for @deleteAccountInProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deleteAccountInProgress;

  /// No description provided for @deleteAccountDone.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account could not be deleted. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @addToTrip.
  ///
  /// In en, this message translates to:
  /// **'Add to trip'**
  String get addToTrip;

  /// No description provided for @addToTripShort.
  ///
  /// In en, this message translates to:
  /// **'Add to trip'**
  String get addToTripShort;

  /// No description provided for @addToTripSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to {trip}'**
  String addToTripSaved(String trip);

  /// No description provided for @addToTripAlready.
  ///
  /// In en, this message translates to:
  /// **'Already in {trip}'**
  String addToTripAlready(String trip);

  /// No description provided for @addToTripOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get addToTripOpen;

  /// No description provided for @addToTripAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get addToTripAdded;

  /// No description provided for @addToTripNoTrips.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a trip yet. Create one to collect places with your friends.'**
  String get addToTripNoTrips;

  /// No description provided for @addToTripCreate.
  ///
  /// In en, this message translates to:
  /// **'Create trip'**
  String get addToTripCreate;

  /// No description provided for @tripEditExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get tripEditExpense;

  /// No description provided for @tripExpenseAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String tripExpenseAddedBy(String name);

  /// No description provided for @tripExpenseAddedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get tripExpenseAddedByYou;

  /// No description provided for @errorExpenseNotCreator.
  ///
  /// In en, this message translates to:
  /// **'Only the person who added this expense can change it.'**
  String get errorExpenseNotCreator;

  /// No description provided for @tripOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get tripOffline;

  /// No description provided for @tripSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get tripSyncing;

  /// No description provided for @tripOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved on this device and synced when you\'re back online.'**
  String get tripOfflineHint;

  /// No description provided for @journalAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get journalAddEntry;

  /// No description provided for @journalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get journalEmptyTitle;

  /// No description provided for @journalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Upload your photos. Everyone on the trip sees them and can save them, iPhone or Android.'**
  String get journalEmptyBody;

  /// No description provided for @journalDayHeader.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {date}'**
  String journalDayHeader(int day, String date);

  /// No description provided for @journalDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get journalDay;

  /// No description provided for @journalTextHint.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get journalTextHint;

  /// No description provided for @journalAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get journalAddPhotos;

  /// No description provided for @journalCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get journalCamera;

  /// No description provided for @journalRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get journalRemovePhoto;

  /// No description provided for @journalPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} photos per entry.'**
  String journalPhotoLimit(int max);

  /// No description provided for @journalNeedsContent.
  ///
  /// In en, this message translates to:
  /// **'Write something or add a photo.'**
  String get journalNeedsContent;

  /// No description provided for @journalUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo {done} of {total}…'**
  String journalUploading(int done, int total);

  /// No description provided for @journalOfflinePhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos can only be uploaded with a connection. Try again online, or save the text without photos.'**
  String get journalOfflinePhotos;

  /// No description provided for @journalSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the entry.'**
  String get journalSaveError;

  /// No description provided for @journalPickError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your photos.'**
  String get journalPickError;

  /// No description provided for @journalEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get journalEditText;

  /// No description provided for @journalEntryOptions.
  ///
  /// In en, this message translates to:
  /// **'Entry options'**
  String get journalEntryOptions;

  /// No description provided for @journalDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get journalDeleteTitle;

  /// No description provided for @journalDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its photos are deleted too.'**
  String get journalDeleteBody;

  /// No description provided for @journalPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String journalPhotoCount(int count);

  /// No description provided for @journalOpenRecap.
  ///
  /// In en, this message translates to:
  /// **'View recap'**
  String get journalOpenRecap;

  /// No description provided for @journalRecapShort.
  ///
  /// In en, this message translates to:
  /// **'Recap'**
  String get journalRecapShort;

  /// No description provided for @journalAddShort.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get journalAddShort;

  /// No description provided for @passportTitle.
  ///
  /// In en, this message translates to:
  /// **'Stamps'**
  String get passportTitle;

  /// No description provided for @passportCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'STAMPS'**
  String get passportCoverTitle;

  /// No description provided for @passportCoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'YOUR TRAVELS'**
  String get passportCoverSubtitle;

  /// No description provided for @passportDataName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get passportDataName;

  /// No description provided for @passportDataSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get passportDataSince;

  /// No description provided for @passportDataNumber.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get passportDataNumber;

  /// No description provided for @passportDataCountries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get passportDataCountries;

  /// No description provided for @passportDataCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get passportDataCities;

  /// No description provided for @passportShare.
  ///
  /// In en, this message translates to:
  /// **'Share page'**
  String get passportShare;

  /// No description provided for @passportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'My Stamps'**
  String get passportShareTitle;

  /// No description provided for @passportShareStats.
  ///
  /// In en, this message translates to:
  /// **'{countries, plural, =1{1 country} other{{countries} countries}} · {cities, plural, =1{1 city} other{{cities} cities}}'**
  String passportShareStats(int countries, int cities);

  /// No description provided for @passportShareTagline.
  ///
  /// In en, this message translates to:
  /// **'Plan trips together with Out We Go'**
  String get passportShareTagline;

  /// No description provided for @passportShareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the image.'**
  String get passportShareError;

  /// No description provided for @passportPageTitle.
  ///
  /// In en, this message translates to:
  /// **'STAMPS'**
  String get passportPageTitle;

  /// No description provided for @superLike.
  ///
  /// In en, this message translates to:
  /// **'Super-like'**
  String get superLike;

  /// No description provided for @superStamp.
  ///
  /// In en, this message translates to:
  /// **'SUPER'**
  String get superStamp;

  /// No description provided for @tripSwipeVeto.
  ///
  /// In en, this message translates to:
  /// **'Veto'**
  String get tripSwipeVeto;

  /// No description provided for @tripSwipeVetoTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your veto?'**
  String get tripSwipeVetoTitle;

  /// No description provided for @tripSwipeVetoBody.
  ///
  /// In en, this message translates to:
  /// **'{place} won\'t go on the wishlist, however many like it. You have one veto per trip.'**
  String tripSwipeVetoBody(String place);

  /// No description provided for @tripSwipeVetoMove.
  ///
  /// In en, this message translates to:
  /// **'Your veto is on {current}. Move it to {place}?'**
  String tripSwipeVetoMove(String current, String place);

  /// No description provided for @tripSwipeVetoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use veto'**
  String get tripSwipeVetoConfirm;

  /// No description provided for @tripSwipeVetoSet.
  ///
  /// In en, this message translates to:
  /// **'Veto on {place}'**
  String tripSwipeVetoSet(String place);

  /// No description provided for @tripSwipeMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match!'**
  String get tripSwipeMatchTitle;

  /// No description provided for @tripSwipeMatchBody.
  ///
  /// In en, this message translates to:
  /// **'{names} want to go too. It\'s on the wishlist now.'**
  String tripSwipeMatchBody(String names);

  /// No description provided for @tripSwipeMatchContinue.
  ///
  /// In en, this message translates to:
  /// **'Keep swiping'**
  String get tripSwipeMatchContinue;

  /// No description provided for @tripSwipeDone.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen every place'**
  String get tripSwipeDone;

  /// No description provided for @tripSwipeDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Matches land on the trip\'s wishlist as the others swipe.'**
  String get tripSwipeDoneBody;

  /// No description provided for @tripSwipeDoneAloneBody.
  ///
  /// In en, this message translates to:
  /// **'Your likes are already on the wishlist. Invite friends to decide together.'**
  String get tripSwipeDoneAloneBody;

  /// No description provided for @tripSwipeToWishlist.
  ///
  /// In en, this message translates to:
  /// **'To the wishlist'**
  String get tripSwipeToWishlist;

  /// No description provided for @tripSwipeNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places for this city yet.'**
  String get tripSwipeNoPlaces;

  /// No description provided for @passportTapToOpen.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get passportTapToOpen;

  /// No description provided for @passportNextStamp.
  ///
  /// In en, this message translates to:
  /// **'Next stamp'**
  String get passportNextStamp;

  /// No description provided for @passportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every city you travel to gets a stamp here once the trip begins.'**
  String get passportEmpty;

  /// No description provided for @passportPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String passportPage(int page, int total);

  /// No description provided for @passportStampCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stamps yet} =1{1 stamp} other{{count} stamps}}'**
  String passportStampCount(int count);

  /// No description provided for @journalPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total}'**
  String journalPhotoOf(int index, int total);

  /// No description provided for @recapTitle.
  ///
  /// In en, this message translates to:
  /// **'Recap'**
  String get recapTitle;

  /// No description provided for @recapStatDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String recapStatDays(int count);

  /// No description provided for @recapStatMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{traveller} other{travellers}}'**
  String recapStatMembers(int count);

  /// No description provided for @recapStatPlaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{place} other{places}}'**
  String recapStatPlaces(int count);

  /// No description provided for @recapStatPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{photo} other{photos}}'**
  String recapStatPhotos(int count);

  /// No description provided for @recapTotalCosts.
  ///
  /// In en, this message translates to:
  /// **'Total costs'**
  String get recapTotalCosts;

  /// No description provided for @recapPerPerson.
  ///
  /// In en, this message translates to:
  /// **'{amount} per person'**
  String recapPerPerson(String amount);

  /// No description provided for @recapPlaces.
  ///
  /// In en, this message translates to:
  /// **'Your places'**
  String get recapPlaces;

  /// No description provided for @recapShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get recapShare;

  /// No description provided for @recapShareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the image.'**
  String get recapShareError;

  /// No description provided for @phrasesChangeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get phrasesChangeLanguage;

  /// No description provided for @phrasesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the phrases.'**
  String get phrasesLoadError;

  /// No description provided for @phrasesCatBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get phrasesCatBasics;

  /// No description provided for @phrasesCatFood.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get phrasesCatFood;

  /// No description provided for @phrasesCatShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get phrasesCatShopping;

  /// No description provided for @phrasesCatDirections.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get phrasesCatDirections;

  /// No description provided for @phrasesCatEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get phrasesCatEmergency;

  /// No description provided for @phrasesPractice.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get phrasesPractice;

  /// No description provided for @phrasesProgress.
  ///
  /// In en, this message translates to:
  /// **'{known} of {total} learned'**
  String phrasesProgress(int known, int total);

  /// No description provided for @phrasesNoVoice.
  ///
  /// In en, this message translates to:
  /// **'This device has no {language} voice. You can download one in the system settings.'**
  String phrasesNoVoice(String language);

  /// No description provided for @phrasesListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get phrasesListen;

  /// No description provided for @phrasesYourName.
  ///
  /// In en, this message translates to:
  /// **'your name'**
  String get phrasesYourName;

  /// No description provided for @phrasesMarkKnown.
  ///
  /// In en, this message translates to:
  /// **'Mark as learned'**
  String get phrasesMarkKnown;

  /// No description provided for @phrasesHowToSay.
  ///
  /// In en, this message translates to:
  /// **'How do you say this in {language}?'**
  String phrasesHowToSay(String language);

  /// No description provided for @phrasesShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get phrasesShowAnswer;

  /// No description provided for @phrasesAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get phrasesAgain;

  /// No description provided for @phrasesKnowIt.
  ///
  /// In en, this message translates to:
  /// **'I know it'**
  String get phrasesKnowIt;

  /// No description provided for @phrasesDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get phrasesDoneTitle;

  /// No description provided for @phrasesDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You went through {count} phrases.'**
  String phrasesDoneBody(int count);

  /// No description provided for @phrasesRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get phrasesRestart;

  /// No description provided for @photoTranslateTitle.
  ///
  /// In en, this message translates to:
  /// **'Translate a photo'**
  String get photoTranslateTitle;

  /// No description provided for @photoTranslateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Menus, labels, signs. Opens Google Translate.'**
  String get photoTranslateSubtitle;

  /// No description provided for @photoTranslateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Google Translate.'**
  String get photoTranslateError;

  /// No description provided for @quickSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe'**
  String get quickSwipe;

  /// No description provided for @quickPhrases.
  ///
  /// In en, this message translates to:
  /// **'Phrases'**
  String get quickPhrases;

  /// No description provided for @wishlistShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String wishlistShowAll(int count);

  /// No description provided for @wishlistShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get wishlistShowLess;

  /// No description provided for @receiptScan.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get receiptScan;

  /// No description provided for @receiptScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone takes what they had'**
  String get receiptScanSubtitle;

  /// No description provided for @receiptScanSubtitleSolo.
  ///
  /// In en, this message translates to:
  /// **'Snap the receipt instead of typing it'**
  String get receiptScanSubtitleSolo;

  /// No description provided for @receiptTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get receiptTakePhoto;

  /// No description provided for @receiptFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from photos'**
  String get receiptFromLibrary;

  /// No description provided for @receiptReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the receipt …'**
  String get receiptReading;

  /// No description provided for @receiptNotReadable.
  ///
  /// In en, this message translates to:
  /// **'No receipt found in this photo. Try a sharper photo of the whole receipt.'**
  String get receiptNotReadable;

  /// No description provided for @receiptScanError.
  ///
  /// In en, this message translates to:
  /// **'The receipt could not be read. Try a sharper, straight photo of the whole receipt.'**
  String get receiptScanError;

  /// No description provided for @receiptCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check receipt'**
  String get receiptCheckTitle;

  /// No description provided for @receiptForAll.
  ///
  /// In en, this message translates to:
  /// **'For all'**
  String get receiptForAll;

  /// No description provided for @receiptForAllHint.
  ///
  /// In en, this message translates to:
  /// **'Mark what everyone shares, like bread or tax. Everyone takes the rest themselves.'**
  String get receiptForAllHint;

  /// No description provided for @receiptAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get receiptAddLine;

  /// No description provided for @receiptLineNameHint.
  ///
  /// In en, this message translates to:
  /// **'What?'**
  String get receiptLineNameHint;

  /// No description provided for @receiptTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get receiptTax;

  /// No description provided for @receiptTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get receiptTip;

  /// No description provided for @receiptTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get receiptTotal;

  /// No description provided for @receiptMismatch.
  ///
  /// In en, this message translates to:
  /// **'The lines add up to {lines}, the receipt says {receipt}.'**
  String receiptMismatch(String lines, String receipt);

  /// No description provided for @receiptForeignTitle.
  ///
  /// In en, this message translates to:
  /// **'The receipt is in {currency} ({total}). How much did you pay in euros?'**
  String receiptForeignTitle(String currency, String total);

  /// No description provided for @receiptEuroHint.
  ///
  /// In en, this message translates to:
  /// **'Paid in euros'**
  String get receiptEuroHint;

  /// No description provided for @receiptEuroMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what you paid in euros.'**
  String get receiptEuroMissing;

  /// No description provided for @receiptNoLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line.'**
  String get receiptNoLines;

  /// No description provided for @receiptYourShare.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get receiptYourShare;

  /// No description provided for @receiptPaidByName.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String receiptPaidByName(String name);

  /// No description provided for @receiptToClaim.
  ///
  /// In en, this message translates to:
  /// **'Take what you had'**
  String get receiptToClaim;

  /// No description provided for @receiptSharedByAll.
  ///
  /// In en, this message translates to:
  /// **'Shared by all'**
  String get receiptSharedByAll;

  /// No description provided for @receiptUnclaimedNote.
  ///
  /// In en, this message translates to:
  /// **'Lines nobody takes are shared by all.'**
  String get receiptUnclaimedNote;

  /// No description provided for @receiptOpenLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All lines taken} =1{1 line open} other{{count} lines open}}'**
  String receiptOpenLines(int count);

  /// No description provided for @receiptTakenBy.
  ///
  /// In en, this message translates to:
  /// **'Taken by {names}'**
  String receiptTakenBy(String names);

  /// No description provided for @receiptNotParticipant.
  ///
  /// In en, this message translates to:
  /// **'You are not part of this receipt.'**
  String get receiptNotParticipant;

  /// No description provided for @overtureAttribution.
  ///
  /// In en, this message translates to:
  /// **'Place data: Overture Maps Foundation'**
  String get overtureAttribution;

  /// No description provided for @homeCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Home city'**
  String get homeCityTitle;

  /// No description provided for @homeCityPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you live?'**
  String get homeCityPickerTitle;

  /// No description provided for @homeCityNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set: tell us where you live to share local tips'**
  String get homeCityNotSet;

  /// No description provided for @homeCityClear.
  ///
  /// In en, this message translates to:
  /// **'Remove home city'**
  String get homeCityClear;

  /// No description provided for @cityTipBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Know a real hidden gem in {city}?'**
  String cityTipBannerTitle(String city);

  /// No description provided for @cityTipBannerTitleNoCity.
  ///
  /// In en, this message translates to:
  /// **'Know a real hidden gem in your city?'**
  String get cityTipBannerTitleNoCity;

  /// No description provided for @cityTipBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us a place travellers would love but rarely find.'**
  String get cityTipBannerBody;

  /// No description provided for @cityTipStamp.
  ///
  /// In en, this message translates to:
  /// **'Local tip'**
  String get cityTipStamp;

  /// No description provided for @cityTipBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Share a tip'**
  String get cityTipBannerAction;

  /// No description provided for @cityTipBannerNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get cityTipBannerNotNow;

  /// No description provided for @cityTipSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your hidden gem in {city}'**
  String cityTipSheetTitle(String city);

  /// No description provided for @cityTipSheetHint.
  ///
  /// In en, this message translates to:
  /// **'We check every tip before it shows up in Out We Go.'**
  String get cityTipSheetHint;

  /// No description provided for @cityTipPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Place (name or street)'**
  String get cityTipPlaceLabel;

  /// No description provided for @cityTipNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Why is it special? (optional)'**
  String get cityTipNoteLabel;

  /// No description provided for @cityTipSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send tip'**
  String get cityTipSubmit;

  /// No description provided for @cityTipThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! We\'ll take a look at your tip.'**
  String get cityTipThanks;

  /// No description provided for @cityTipSaveError.
  ///
  /// In en, this message translates to:
  /// **'Your tip could not be sent. Please try again.'**
  String get cityTipSaveError;

  /// No description provided for @tripCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your trip is on!'**
  String get tripCreatedTitle;

  /// No description provided for @tripCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'{city} is your next stop. Start by swiping places, then invite your people to plan it together.'**
  String tripCreatedBody(String city);

  /// No description provided for @tripCreatedOpen.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get tripCreatedOpen;

  /// No description provided for @tripJoinedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re in!'**
  String get tripJoinedTitle;

  /// No description provided for @tripJoinedBody.
  ///
  /// In en, this message translates to:
  /// **'Your people are already waiting. Swipe together and plan your trip.'**
  String get tripJoinedBody;

  /// No description provided for @suitcaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Your duck'**
  String get suitcaseTitle;

  /// No description provided for @suitcaseLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String suitcaseLevel(int level);

  /// No description provided for @suitcaseLevel0.
  ///
  /// In en, this message translates to:
  /// **'Duckling'**
  String get suitcaseLevel0;

  /// No description provided for @suitcaseLevel1.
  ///
  /// In en, this message translates to:
  /// **'Young duck'**
  String get suitcaseLevel1;

  /// No description provided for @suitcaseLevel2.
  ///
  /// In en, this message translates to:
  /// **'Hiking duck'**
  String get suitcaseLevel2;

  /// No description provided for @suitcaseLevel3.
  ///
  /// In en, this message translates to:
  /// **'Wanderer'**
  String get suitcaseLevel3;

  /// No description provided for @suitcaseLevel4.
  ///
  /// In en, this message translates to:
  /// **'Globetrotter'**
  String get suitcaseLevel4;

  /// No description provided for @suitcaseMiles.
  ///
  /// In en, this message translates to:
  /// **'{miles} / {next} miles'**
  String suitcaseMiles(int miles, int next);

  /// No description provided for @suitcaseMilesTotal.
  ///
  /// In en, this message translates to:
  /// **'{miles} miles'**
  String suitcaseMilesTotal(int miles);

  /// No description provided for @suitcaseNextExtra.
  ///
  /// In en, this message translates to:
  /// **'Next extra: {extra}, {missing} to go'**
  String suitcaseNextExtra(String extra, String missing);

  /// No description provided for @suitcaseAllExtras.
  ///
  /// In en, this message translates to:
  /// **'All extras collected'**
  String get suitcaseAllExtras;

  /// No description provided for @suitcaseExtraTag.
  ///
  /// In en, this message translates to:
  /// **'Luggage tag'**
  String get suitcaseExtraTag;

  /// No description provided for @suitcaseExtraStrap.
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get suitcaseExtraStrap;

  /// No description provided for @suitcaseExtraGoldWheels.
  ///
  /// In en, this message translates to:
  /// **'Golden feet'**
  String get suitcaseExtraGoldWheels;

  /// No description provided for @suitcaseExtraGoldHandle.
  ///
  /// In en, this message translates to:
  /// **'Sunglasses'**
  String get suitcaseExtraGoldHandle;

  /// No description provided for @suitcaseTrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String suitcaseTrips(int count);

  /// No description provided for @suitcaseCities.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 city} other{{count} cities}}'**
  String suitcaseCities(int count);

  /// No description provided for @suitcaseCountries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 country} other{{count} countries}}'**
  String suitcaseCountries(int count);

  /// No description provided for @suitcaseHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How your duck grows'**
  String get suitcaseHowTitle;

  /// No description provided for @suitcaseEarnHeader.
  ///
  /// In en, this message translates to:
  /// **'Earn miles'**
  String get suitcaseEarnHeader;

  /// No description provided for @suitcaseEarnTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip planned or joined'**
  String get suitcaseEarnTrip;

  /// No description provided for @suitcaseEarnCity.
  ///
  /// In en, this message translates to:
  /// **'New city in your Stamps'**
  String get suitcaseEarnCity;

  /// No description provided for @suitcaseEarnCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in on site'**
  String get suitcaseEarnCheckIn;

  /// No description provided for @suitcaseEarnCountry.
  ///
  /// In en, this message translates to:
  /// **'New country'**
  String get suitcaseEarnCountry;

  /// No description provided for @suitcaseExtrasHeader.
  ///
  /// In en, this message translates to:
  /// **'Extras'**
  String get suitcaseExtrasHeader;

  /// No description provided for @packingTitle.
  ///
  /// In en, this message translates to:
  /// **'Packing list'**
  String get packingTitle;

  /// No description provided for @packingMine.
  ///
  /// In en, this message translates to:
  /// **'My stuff'**
  String get packingMine;

  /// No description provided for @packingShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get packingShared;

  /// No description provided for @packingAllReady.
  ///
  /// In en, this message translates to:
  /// **'Everyone is packed and ready!'**
  String get packingAllReady;

  /// No description provided for @packingCategoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get packingCategoryDocuments;

  /// No description provided for @packingCategoryTech.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get packingCategoryTech;

  /// No description provided for @packingCategoryClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get packingCategoryClothes;

  /// No description provided for @packingCategoryToiletries.
  ///
  /// In en, this message translates to:
  /// **'Toiletries'**
  String get packingCategoryToiletries;

  /// No description provided for @packingCategoryWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get packingCategoryWeather;

  /// No description provided for @packingCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get packingCategoryOther;

  /// No description provided for @packingCategoryOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own items'**
  String get packingCategoryOwn;

  /// No description provided for @packingAddOwn.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get packingAddOwn;

  /// No description provided for @packingAddOwnHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. camera'**
  String get packingAddOwnHint;

  /// No description provided for @packingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get packingAdd;

  /// No description provided for @packingPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Only you see your list. The others only see how far you are.'**
  String get packingPrivateNote;

  /// No description provided for @packingSharedNote.
  ///
  /// In en, this message translates to:
  /// **'Things only one person needs to bring. Tap “I’ll bring it” so nobody packs a second one.'**
  String get packingSharedNote;

  /// No description provided for @packingSharedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the shared list yet.'**
  String get packingSharedEmpty;

  /// No description provided for @packingBring.
  ///
  /// In en, this message translates to:
  /// **'I’ll bring it'**
  String get packingBring;

  /// No description provided for @packingYouBring.
  ///
  /// In en, this message translates to:
  /// **'You’re bringing it'**
  String get packingYouBring;

  /// No description provided for @packingNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get packingNobody;

  /// No description provided for @packingHandBack.
  ///
  /// In en, this message translates to:
  /// **'Don’t bring it after all'**
  String get packingHandBack;

  /// No description provided for @packingSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get packingSuggestions;

  /// No description provided for @packingAddShared.
  ///
  /// In en, this message translates to:
  /// **'Add something for everyone'**
  String get packingAddShared;

  /// No description provided for @packingAddSharedHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. speaker'**
  String get packingAddSharedHint;

  /// No description provided for @packingDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'All packed!'**
  String get packingDoneTitle;

  /// No description provided for @packingDoneClose.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get packingDoneClose;

  /// No description provided for @packingReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your suitcase isn’t packed yet. Open the packing list.'**
  String get packingReminderBody;

  /// No description provided for @packingGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get packingGroup;

  /// No description provided for @suitcaseEarnPacked.
  ///
  /// In en, this message translates to:
  /// **'Fully packed for a trip'**
  String get suitcaseEarnPacked;

  /// No description provided for @packingYouProgress.
  ///
  /// In en, this message translates to:
  /// **'You’re {percent}% packed'**
  String packingYouProgress(int percent);

  /// No description provided for @packingRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You: {percent}% · {ready} of {total} ready'**
  String packingRowSubtitle(int percent, int ready, int total);

  /// No description provided for @packingQty.
  ///
  /// In en, this message translates to:
  /// **'{item} ×{qty}'**
  String packingQty(String item, int qty);

  /// No description provided for @packingBringer.
  ///
  /// In en, this message translates to:
  /// **'{name} brings it'**
  String packingBringer(String name);

  /// No description provided for @packingDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your suitcase for {city} is shut. Have a great trip!'**
  String packingDoneBody(String city);

  /// No description provided for @packingDoneMiles.
  ///
  /// In en, this message translates to:
  /// **'+{miles} miles for your suitcase'**
  String packingDoneMiles(int miles);

  /// No description provided for @packingReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Off to {city} tomorrow!'**
  String packingReminderTitle(String city);

  /// No description provided for @packingPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String packingPercent(int percent);

  /// No description provided for @packingItemIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card / passport'**
  String get packingItemIdCard;

  /// No description provided for @packingItemHealthCard.
  ///
  /// In en, this message translates to:
  /// **'Health insurance card'**
  String get packingItemHealthCard;

  /// No description provided for @packingItemTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets & bookings'**
  String get packingItemTickets;

  /// No description provided for @packingItemWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet & cards'**
  String get packingItemWallet;

  /// No description provided for @packingItemPhoneCharger.
  ///
  /// In en, this message translates to:
  /// **'Phone charger'**
  String get packingItemPhoneCharger;

  /// No description provided for @packingItemPowerBank.
  ///
  /// In en, this message translates to:
  /// **'Power bank'**
  String get packingItemPowerBank;

  /// No description provided for @packingItemHeadphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get packingItemHeadphones;

  /// No description provided for @packingItemPlugAdapter.
  ///
  /// In en, this message translates to:
  /// **'Plug adapter'**
  String get packingItemPlugAdapter;

  /// No description provided for @packingItemUnderwear.
  ///
  /// In en, this message translates to:
  /// **'Underwear'**
  String get packingItemUnderwear;

  /// No description provided for @packingItemSocks.
  ///
  /// In en, this message translates to:
  /// **'Socks'**
  String get packingItemSocks;

  /// No description provided for @packingItemTshirts.
  ///
  /// In en, this message translates to:
  /// **'T-shirts'**
  String get packingItemTshirts;

  /// No description provided for @packingItemTrousers.
  ///
  /// In en, this message translates to:
  /// **'Trousers'**
  String get packingItemTrousers;

  /// No description provided for @packingItemPajamas.
  ///
  /// In en, this message translates to:
  /// **'Pyjamas'**
  String get packingItemPajamas;

  /// No description provided for @packingItemShoes.
  ///
  /// In en, this message translates to:
  /// **'Comfy shoes'**
  String get packingItemShoes;

  /// No description provided for @packingItemToothbrush.
  ///
  /// In en, this message translates to:
  /// **'Toothbrush'**
  String get packingItemToothbrush;

  /// No description provided for @packingItemToothpaste.
  ///
  /// In en, this message translates to:
  /// **'Toothpaste'**
  String get packingItemToothpaste;

  /// No description provided for @packingItemDeodorant.
  ///
  /// In en, this message translates to:
  /// **'Deodorant'**
  String get packingItemDeodorant;

  /// No description provided for @packingItemMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get packingItemMedication;

  /// No description provided for @packingItemSunscreen.
  ///
  /// In en, this message translates to:
  /// **'Sunscreen'**
  String get packingItemSunscreen;

  /// No description provided for @packingItemSunglasses.
  ///
  /// In en, this message translates to:
  /// **'Sunglasses'**
  String get packingItemSunglasses;

  /// No description provided for @packingItemSwimwear.
  ///
  /// In en, this message translates to:
  /// **'Swimwear'**
  String get packingItemSwimwear;

  /// No description provided for @packingItemWarmJacket.
  ///
  /// In en, this message translates to:
  /// **'Warm jacket'**
  String get packingItemWarmJacket;

  /// No description provided for @packingItemGloves.
  ///
  /// In en, this message translates to:
  /// **'Gloves'**
  String get packingItemGloves;

  /// No description provided for @packingItemBeanie.
  ///
  /// In en, this message translates to:
  /// **'Beanie'**
  String get packingItemBeanie;

  /// No description provided for @packingItemRainJacket.
  ///
  /// In en, this message translates to:
  /// **'Rain jacket'**
  String get packingItemRainJacket;

  /// No description provided for @packingItemKeys.
  ///
  /// In en, this message translates to:
  /// **'House keys'**
  String get packingItemKeys;

  /// No description provided for @packingItemWaterBottle.
  ///
  /// In en, this message translates to:
  /// **'Water bottle'**
  String get packingItemWaterBottle;

  /// No description provided for @packingItemSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get packingItemSpeaker;

  /// No description provided for @packingItemFirstAid.
  ///
  /// In en, this message translates to:
  /// **'First aid kit'**
  String get packingItemFirstAid;

  /// No description provided for @packingItemPowerStrip.
  ///
  /// In en, this message translates to:
  /// **'Power strip'**
  String get packingItemPowerStrip;

  /// No description provided for @packingItemCardGame.
  ///
  /// In en, this message translates to:
  /// **'Card game'**
  String get packingItemCardGame;

  /// No description provided for @packingItemHairDryer.
  ///
  /// In en, this message translates to:
  /// **'Hair dryer'**
  String get packingItemHairDryer;

  /// No description provided for @packingItemShampoo.
  ///
  /// In en, this message translates to:
  /// **'Shampoo & shower gel'**
  String get packingItemShampoo;

  /// No description provided for @tripsPlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get tripsPlanTrip;

  /// No description provided for @tripsJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get tripsJoin;

  /// No description provided for @tripNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get tripNextSteps;

  /// No description provided for @tripStepDates.
  ///
  /// In en, this message translates to:
  /// **'Set the dates'**
  String get tripStepDates;

  /// No description provided for @tripStepDatesBody.
  ///
  /// In en, this message translates to:
  /// **'For the countdown and day plans'**
  String get tripStepDatesBody;

  /// No description provided for @tripStepInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Plan and swipe together'**
  String get tripStepInviteBody;

  /// No description provided for @tripStepSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe places'**
  String get tripStepSwipe;

  /// No description provided for @tripStepSwipeBody.
  ///
  /// In en, this message translates to:
  /// **'Matches land on the wishlist'**
  String get tripStepSwipeBody;

  /// No description provided for @tripStepPacking.
  ///
  /// In en, this message translates to:
  /// **'Start your packing list'**
  String get tripStepPacking;

  /// No description provided for @tripStepPackingBody.
  ///
  /// In en, this message translates to:
  /// **'Your own list, only you see it'**
  String get tripStepPackingBody;

  /// No description provided for @errorSaveDates.
  ///
  /// In en, this message translates to:
  /// **'The dates could not be saved.'**
  String get errorSaveDates;

  /// No description provided for @tripsDestinations.
  ///
  /// In en, this message translates to:
  /// **'Popular destinations'**
  String get tripsDestinations;

  /// No description provided for @tripsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How you plan together'**
  String get tripsHowTitle;

  /// No description provided for @tripsHowSwipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe places'**
  String get tripsHowSwipe;

  /// No description provided for @tripsHowSwipeBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone votes, matches land on the wishlist.'**
  String get tripsHowSwipeBody;

  /// No description provided for @tripsHowDays.
  ///
  /// In en, this message translates to:
  /// **'Plan the days'**
  String get tripsHowDays;

  /// No description provided for @tripsHowDaysBody.
  ///
  /// In en, this message translates to:
  /// **'Every day as a route on the map.'**
  String get tripsHowDaysBody;

  /// No description provided for @tripsHowCosts.
  ///
  /// In en, this message translates to:
  /// **'Split costs'**
  String get tripsHowCosts;

  /// No description provided for @tripsHowCostsBody.
  ///
  /// In en, this message translates to:
  /// **'Scan receipts and split them fairly.'**
  String get tripsHowCostsBody;

  /// No description provided for @suitcaseNextLevelAt.
  ///
  /// In en, this message translates to:
  /// **'Level {level} at {miles}'**
  String suitcaseNextLevelAt(int level, int miles);

  /// No description provided for @suitcaseStillNeeded.
  ///
  /// In en, this message translates to:
  /// **'{missing} to go'**
  String suitcaseStillNeeded(String missing);

  /// No description provided for @profileMapTab.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get profileMapTab;

  /// No description provided for @travelMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cities you have been to light up in orange here.'**
  String get travelMapEmpty;

  /// No description provided for @placeSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get placeSearchTooltip;

  /// No description provided for @placeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get placeSearchHint;

  /// No description provided for @placeSearchHintCity.
  ///
  /// In en, this message translates to:
  /// **'Search in {city}'**
  String placeSearchHintCity(String city);

  /// No description provided for @placeSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Find sights, restaurants and cafés in {city} by name.'**
  String placeSearchPrompt(String city);

  /// No description provided for @placeSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String placeSearchEmpty(String query);

  /// No description provided for @placeSearchTop.
  ///
  /// In en, this message translates to:
  /// **'Top in {city}'**
  String placeSearchTop(String city);

  /// No description provided for @placeSearchNoCity.
  ///
  /// In en, this message translates to:
  /// **'Pick a city on Discover to search its places.'**
  String get placeSearchNoCity;

  /// No description provided for @quickSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get quickSearch;

  /// No description provided for @placeSearchAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to wishlist'**
  String get placeSearchAddTooltip;

  /// No description provided for @placeSearchInTrip.
  ///
  /// In en, this message translates to:
  /// **'Already on the wishlist'**
  String get placeSearchInTrip;

  /// No description provided for @placeSearchAdded.
  ///
  /// In en, this message translates to:
  /// **'{place} is on the wishlist'**
  String placeSearchAdded(String place);

  /// No description provided for @tripNextTrip.
  ///
  /// In en, this message translates to:
  /// **'Next trip'**
  String get tripNextTrip;

  /// No description provided for @tripDatesOpen.
  ///
  /// In en, this message translates to:
  /// **'Dates open'**
  String get tripDatesOpen;

  /// No description provided for @tripStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tripStepDone;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @termsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What you may post, and what happens if you don\'t'**
  String get termsSubtitle;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @legalConsentLead.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the'**
  String get legalConsentLead;

  /// No description provided for @legalConsentAnd.
  ///
  /// In en, this message translates to:
  /// **'and the'**
  String get legalConsentAnd;

  /// No description provided for @reviewTermsLead.
  ///
  /// In en, this message translates to:
  /// **'Be fair and friendly: no insults, hate or ads. Reviews must follow the'**
  String get reviewTermsLead;

  /// No description provided for @reviewBlock.
  ///
  /// In en, this message translates to:
  /// **'Hide this person\'s reviews'**
  String get reviewBlock;

  /// No description provided for @reviewBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide reviews from this person?'**
  String get reviewBlockTitle;

  /// No description provided for @reviewBlockBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see any of their reviews again. You can undo this in Settings → Blocked people.'**
  String get reviewBlockBody;

  /// No description provided for @reviewBlocked.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see reviews from this person any more.'**
  String get reviewBlocked;

  /// No description provided for @blockedPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeopleTitle;

  /// No description provided for @blockedPeopleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People whose reviews you hid'**
  String get blockedPeopleSubtitle;

  /// No description provided for @blockedPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'You don\'t see reviews from these people. They are not told.'**
  String get blockedPeopleBody;

  /// No description provided for @blockedPeopleEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedPeopleEmpty;

  /// No description provided for @blockedPeopleUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedPeopleUnblock;

  /// No description provided for @legalConsentTail.
  ///
  /// In en, this message translates to:
  /// **''**
  String get legalConsentTail;

  /// No description provided for @reviewTermsAnd.
  ///
  /// In en, this message translates to:
  /// **'and the'**
  String get reviewTermsAnd;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @devTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get devTitle;

  /// No description provided for @devInfoSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get devInfoSection;

  /// No description provided for @devBuildMode.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get devBuildMode;

  /// No description provided for @devPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get devPlatform;

  /// No description provided for @devLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get devLanguage;

  /// No description provided for @devUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get devUserId;

  /// No description provided for @devSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get devSignedOut;

  /// No description provided for @devCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get devCopied;

  /// No description provided for @devOnboardingSection.
  ///
  /// In en, this message translates to:
  /// **'Onboarding'**
  String get devOnboardingSection;

  /// No description provided for @devOnboardingPreview.
  ///
  /// In en, this message translates to:
  /// **'Show onboarding'**
  String get devOnboardingPreview;

  /// No description provided for @devOnboardingPreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plays it without changing anything'**
  String get devOnboardingPreviewSubtitle;

  /// No description provided for @devOnboardingReset.
  ///
  /// In en, this message translates to:
  /// **'Show it again on the next start'**
  String get devOnboardingReset;

  /// No description provided for @devHintsReset.
  ///
  /// In en, this message translates to:
  /// **'Show tips again'**
  String get devHintsReset;

  /// No description provided for @devHintsResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Swipe tip and guest favourite tip'**
  String get devHintsResetSubtitle;

  /// No description provided for @devDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get devDone;

  /// No description provided for @devCelebrationsSection.
  ///
  /// In en, this message translates to:
  /// **'Celebrations'**
  String get devCelebrationsSection;

  /// No description provided for @devTripCreated.
  ///
  /// In en, this message translates to:
  /// **'Trip created'**
  String get devTripCreated;

  /// No description provided for @devTripJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined a trip'**
  String get devTripJoined;

  /// No description provided for @devPackingDone.
  ///
  /// In en, this message translates to:
  /// **'Packing list complete'**
  String get devPackingDone;

  /// No description provided for @devMatch.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match'**
  String get devMatch;

  /// No description provided for @devStamp.
  ///
  /// In en, this message translates to:
  /// **'Passport stamp'**
  String get devStamp;

  /// No description provided for @devStampSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the stamp to press it again'**
  String get devStampSubtitle;

  /// No description provided for @devDuckSection.
  ///
  /// In en, this message translates to:
  /// **'Duck'**
  String get devDuckSection;

  /// No description provided for @devDuckIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get devDuckIdle;

  /// No description provided for @devDuckWave.
  ///
  /// In en, this message translates to:
  /// **'Wave'**
  String get devDuckWave;

  /// No description provided for @devDuckHop.
  ///
  /// In en, this message translates to:
  /// **'Hop'**
  String get devDuckHop;

  /// No description provided for @devDuckSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get devDuckSleep;

  /// No description provided for @devMessagesSection.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get devMessagesSection;

  /// No description provided for @devSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Short message'**
  String get devSnackbar;

  /// No description provided for @devSnackbarText.
  ///
  /// In en, this message translates to:
  /// **'This is how a short message looks.'**
  String get devSnackbarText;

  /// No description provided for @devErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error message'**
  String get devErrorMessage;

  /// No description provided for @devDialog.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get devDialog;

  /// No description provided for @devDialogDestructive.
  ///
  /// In en, this message translates to:
  /// **'Delete confirmation'**
  String get devDialogDestructive;

  /// No description provided for @devDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Really do this?'**
  String get devDialogTitle;

  /// No description provided for @devDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Only a preview, nothing happens.'**
  String get devDialogBody;

  /// No description provided for @devConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get devConfirm;

  /// No description provided for @devHapticsSection.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get devHapticsSection;

  /// No description provided for @devHapticLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get devHapticLight;

  /// No description provided for @devHapticMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get devHapticMedium;

  /// No description provided for @devHapticHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get devHapticHeavy;

  /// No description provided for @devHapticSelection.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get devHapticSelection;

  /// No description provided for @devSampleCity.
  ///
  /// In en, this message translates to:
  /// **'Lisbon'**
  String get devSampleCity;

  /// No description provided for @devSamplePlace.
  ///
  /// In en, this message translates to:
  /// **'Belém Tower'**
  String get devSamplePlace;

  /// No description provided for @devVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get devVersion;

  /// No description provided for @appBrandName.
  ///
  /// In en, this message translates to:
  /// **'Out We Go'**
  String get appBrandName;

  /// No description provided for @launchTagline.
  ///
  /// In en, this message translates to:
  /// **'Plan trips together.'**
  String get launchTagline;

  /// No description provided for @devCitySceneSection.
  ///
  /// In en, this message translates to:
  /// **'Animated city picture'**
  String get devCitySceneSection;

  /// No description provided for @devCitySceneDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get devCitySceneDay;

  /// No description provided for @devCitySceneSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get devCitySceneSunset;

  /// No description provided for @devCitySceneNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get devCitySceneNight;

  /// No description provided for @devCitySceneNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get devCitySceneNow;

  /// No description provided for @devCitySceneHint.
  ///
  /// In en, this message translates to:
  /// **'Test for trip covers: drawn instead of a photo. Above the big card (animated), here the small list picture (still). \"Now\" uses the local time in the city.'**
  String get devCitySceneHint;

  /// No description provided for @travelFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel friends on the road'**
  String get travelFriendsTitle;

  /// No description provided for @travelFriendWhere.
  ///
  /// In en, this message translates to:
  /// **'{place} · until {date}'**
  String travelFriendWhere(String place, String date);

  /// No description provided for @travelShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Show your travel friends where you are?'**
  String get travelShareTitle;

  /// No description provided for @travelShareBody.
  ///
  /// In en, this message translates to:
  /// **'People you have travelled with see {city} and when your trip ends, never your exact location. You can change this in the settings.'**
  String travelShareBody(String city);

  /// No description provided for @travelShareYes.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get travelShareYes;

  /// No description provided for @travelShareNo.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get travelShareNo;

  /// No description provided for @settingsShareTravel.
  ///
  /// In en, this message translates to:
  /// **'Show travel friends where I travel'**
  String get settingsShareTravel;

  /// No description provided for @settingsShareTravelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Destination and end of your current trip, for people you have travelled with'**
  String get settingsShareTravelSubtitle;

  /// No description provided for @travelMapFriends.
  ///
  /// In en, this message translates to:
  /// **'Travel friends right now'**
  String get travelMapFriends;

  /// No description provided for @groupLocationShare.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get groupLocationShare;

  /// No description provided for @groupLocationSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing my location'**
  String get groupLocationSharing;

  /// No description provided for @groupLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Show the group where you are?'**
  String get groupLocationTitle;

  /// No description provided for @groupLocationBody.
  ///
  /// In en, this message translates to:
  /// **'While the app is open, the others on this trip see your position on the trip map, so you find each other again. Only your latest point is kept, and sharing stops when the trip ends.'**
  String get groupLocationBody;

  /// No description provided for @groupLocationYes.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get groupLocationYes;

  /// No description provided for @groupLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow location access so the group can see you.'**
  String get groupLocationDenied;

  /// No description provided for @groupLocationNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get groupLocationNow;

  /// No description provided for @groupLocationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String groupLocationMinutes(int minutes);

  /// No description provided for @groupLocationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h ago'**
  String groupLocationHours(int hours);

  /// No description provided for @groupLocationOpen.
  ///
  /// In en, this message translates to:
  /// **'Directions to {name}'**
  String groupLocationOpen(String name);

  /// No description provided for @tripDashToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tripDashToday;

  /// No description provided for @tripDashDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String tripDashDays(int count);

  /// No description provided for @tripDashStops.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stop} other{{count} stops}}'**
  String tripDashStops(int count);

  /// No description provided for @tripDashPacked.
  ///
  /// In en, this message translates to:
  /// **'packed'**
  String get tripDashPacked;

  /// No description provided for @tripDashReady.
  ///
  /// In en, this message translates to:
  /// **'{ready}/{total} ready'**
  String tripDashReady(int ready, int total);

  /// No description provided for @tripDashPhrasesPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a language'**
  String get tripDashPhrasesPick;

  /// No description provided for @albumAddNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get albumAddNote;

  /// No description provided for @albumSaveAll.
  ///
  /// In en, this message translates to:
  /// **'Save all photos'**
  String get albumSaveAll;

  /// No description provided for @albumSave.
  ///
  /// In en, this message translates to:
  /// **'Save photo'**
  String get albumSave;

  /// No description provided for @albumPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the photos ready …'**
  String get albumPreparing;

  /// No description provided for @albumUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo could not be uploaded.} other{{count} photos could not be uploaded.}}'**
  String albumUploadFailed(int count);

  /// No description provided for @albumDeletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get albumDeletePhoto;

  /// No description provided for @albumDeletePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears for everyone on the trip.'**
  String get albumDeletePhotoBody;

  /// No description provided for @albumWhichDay.
  ///
  /// In en, this message translates to:
  /// **'Which day are these photos from?'**
  String get albumWhichDay;

  /// No description provided for @albumNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos'**
  String get albumNoPhotos;

  /// No description provided for @tripStepsDoneSub.
  ///
  /// In en, this message translates to:
  /// **'All steps done'**
  String get tripStepsDoneSub;

  /// No description provided for @planAssistantStep.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String planAssistantStep(int current, int total);

  /// No description provided for @planAssistantNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get planAssistantNext;

  /// No description provided for @planAssistantBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get planAssistantBack;

  /// No description provided for @planAssistantBuild.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get planAssistantBuild;

  /// No description provided for @planAssistantSkip.
  ///
  /// In en, this message translates to:
  /// **'Use defaults'**
  String get planAssistantSkip;

  /// No description provided for @planQPace.
  ///
  /// In en, this message translates to:
  /// **'How much per day?'**
  String get planQPace;

  /// No description provided for @planPaceRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get planPaceRelaxed;

  /// No description provided for @planPaceRelaxedBody.
  ///
  /// In en, this message translates to:
  /// **'2–3 places, lots of time at each'**
  String get planPaceRelaxedBody;

  /// No description provided for @planPaceBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get planPaceBalanced;

  /// No description provided for @planPaceBalancedBody.
  ///
  /// In en, this message translates to:
  /// **'3–4 places a day'**
  String get planPaceBalancedBody;

  /// No description provided for @planPacePacked.
  ///
  /// In en, this message translates to:
  /// **'See a lot'**
  String get planPacePacked;

  /// No description provided for @planPacePackedBody.
  ///
  /// In en, this message translates to:
  /// **'5–6 places, shorter at each'**
  String get planPacePackedBody;

  /// No description provided for @planQStart.
  ///
  /// In en, this message translates to:
  /// **'When does the day start?'**
  String get planQStart;

  /// No description provided for @planStartEarly.
  ///
  /// In en, this message translates to:
  /// **'Early'**
  String get planStartEarly;

  /// No description provided for @planStartEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'From 9:00'**
  String get planStartEarlyBody;

  /// No description provided for @planStartNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get planStartNormal;

  /// No description provided for @planStartNormalBody.
  ///
  /// In en, this message translates to:
  /// **'From 10:00'**
  String get planStartNormalBody;

  /// No description provided for @planStartLate.
  ///
  /// In en, this message translates to:
  /// **'Sleep in'**
  String get planStartLate;

  /// No description provided for @planStartLateBody.
  ///
  /// In en, this message translates to:
  /// **'From 11:30'**
  String get planStartLateBody;

  /// No description provided for @planQEdgeDays.
  ///
  /// In en, this message translates to:
  /// **'Arrival and departure day?'**
  String get planQEdgeDays;

  /// No description provided for @planEdgeFull.
  ///
  /// In en, this message translates to:
  /// **'Full days'**
  String get planEdgeFull;

  /// No description provided for @planEdgeFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full programme from the first to the last day'**
  String get planEdgeFullBody;

  /// No description provided for @planEdgeHalf.
  ///
  /// In en, this message translates to:
  /// **'Half days'**
  String get planEdgeHalf;

  /// No description provided for @planEdgeHalfBody.
  ///
  /// In en, this message translates to:
  /// **'Fewer places on the first and the last day'**
  String get planEdgeHalfBody;

  /// No description provided for @planQLunch.
  ///
  /// In en, this message translates to:
  /// **'Plan lunch?'**
  String get planQLunch;

  /// No description provided for @planLunchYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get planLunchYes;

  /// No description provided for @planLunchYesBody.
  ///
  /// In en, this message translates to:
  /// **'A restaurant or café from the wishlist at midday, on the way'**
  String get planLunchYesBody;

  /// No description provided for @planLunchNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get planLunchNo;

  /// No description provided for @planLunchNoBody.
  ///
  /// In en, this message translates to:
  /// **'Food stays spontaneous'**
  String get planLunchNoBody;

  /// No description provided for @planTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get planTipTitle;

  /// No description provided for @planTipDismiss.
  ///
  /// In en, this message translates to:
  /// **'Hide tip'**
  String get planTipDismiss;

  /// No description provided for @planTipApplied.
  ///
  /// In en, this message translates to:
  /// **'Plan updated'**
  String get planTipApplied;

  /// No description provided for @planTipUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get planTipUndo;

  /// No description provided for @planTipClosed.
  ///
  /// In en, this message translates to:
  /// **'{place} is closed on {weekday}.'**
  String planTipClosed(String place, String weekday);

  /// No description provided for @planTipMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to {day}'**
  String planTipMoveTo(String day);

  /// No description provided for @planTipFull.
  ///
  /// In en, this message translates to:
  /// **'Quite a lot: {count} places, {distance} on foot.'**
  String planTipFull(int count, String distance);

  /// No description provided for @planTipMoveOne.
  ///
  /// In en, this message translates to:
  /// **'Move {place} to {day}'**
  String planTipMoveOne(String place, String day);

  /// No description provided for @planTipUnbalanced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing planned here} =1{Only 1 place here} other{Only {count} places here}}, {day} has {otherCount}.'**
  String planTipUnbalanced(int count, String day, int otherCount);

  /// No description provided for @planTipBalance.
  ///
  /// In en, this message translates to:
  /// **'Take {place} over'**
  String planTipBalance(String place);

  /// No description provided for @planTipLongWalk.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to} is {minutes} min on foot.'**
  String planTipLongWalk(String from, String to, int minutes);

  /// No description provided for @planTipReorder.
  ///
  /// In en, this message translates to:
  /// **'Shorter order'**
  String get planTipReorder;

  /// No description provided for @planTipQuiet.
  ///
  /// In en, this message translates to:
  /// **'A quiet day. {place} is {minutes} min away and not planned yet.'**
  String planTipQuiet(String place, int minutes);

  /// No description provided for @planTipQuietEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet. {place} from the wishlist would fit.'**
  String planTipQuietEmpty(String place);

  /// No description provided for @planTipAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get planTipAdd;

  /// No description provided for @planTipQuietSearch.
  ///
  /// In en, this message translates to:
  /// **'A quiet day with one place. There is room for more nearby.'**
  String get planTipQuietSearch;

  /// No description provided for @planTipSearch.
  ///
  /// In en, this message translates to:
  /// **'Find places'**
  String get planTipSearch;

  /// No description provided for @planTipUnplanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 idea from the wishlist is} other{{count} ideas from the wishlist are}} not in the plan yet.'**
  String planTipUnplanned(int count);

  /// No description provided for @planTipPlanIn.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get planTipPlanIn;

  /// No description provided for @planAssistantEdit.
  ///
  /// In en, this message translates to:
  /// **'Plan settings'**
  String get planAssistantEdit;

  /// No description provided for @tripDayStops.
  ///
  /// In en, this message translates to:
  /// **'{stops, plural, =0{No stops} =1{1 stop} other{{stops} stops}}'**
  String tripDayStops(int stops);

  /// No description provided for @onb2WelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan the trip. Not the group chat.'**
  String get onb2WelcomeTitle;

  /// No description provided for @onb2WelcomeLine1.
  ///
  /// In en, this message translates to:
  /// **'Swipe places together.'**
  String get onb2WelcomeLine1;

  /// No description provided for @onb2WelcomeLine2.
  ///
  /// In en, this message translates to:
  /// **'Turn favourites into a day plan.'**
  String get onb2WelcomeLine2;

  /// No description provided for @onb2WelcomeLine3.
  ///
  /// In en, this message translates to:
  /// **'Split costs without maths.'**
  String get onb2WelcomeLine3;

  /// No description provided for @onb2LetsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onb2LetsGo;

  /// No description provided for @onb2HaveInvite.
  ///
  /// In en, this message translates to:
  /// **'I have an invite code or account'**
  String get onb2HaveInvite;

  /// No description provided for @onb2Skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onb2Skip;

  /// No description provided for @onb2StepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onb2StepProgress(int current, int total);

  /// No description provided for @onb2CityTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to first?'**
  String get onb2CityTitle;

  /// No description provided for @onb2CitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll open the app there. Change it anytime.'**
  String get onb2CitySubtitle;

  /// No description provided for @onb2CitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a city'**
  String get onb2CitySearchHint;

  /// No description provided for @onb2CityNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet'**
  String get onb2CityNotSure;

  /// No description provided for @onb2CityNotSureSub.
  ///
  /// In en, this message translates to:
  /// **'Explore nearby or pick later'**
  String get onb2CityNotSureSub;

  /// No description provided for @onb2CityNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching city in our starter list'**
  String get onb2CityNoMatches;

  /// No description provided for @onb2CardHeader.
  ///
  /// In en, this message translates to:
  /// **'FIRST PAGE'**
  String get onb2CardHeader;

  /// No description provided for @onb2CardFallbackCity.
  ///
  /// In en, this message translates to:
  /// **'Your first stop'**
  String get onb2CardFallbackCity;

  /// No description provided for @onb2CardStampCaption.
  ///
  /// In en, this message translates to:
  /// **'Yours once you get there.'**
  String get onb2CardStampCaption;

  /// No description provided for @onb2CommitTitleCity.
  ///
  /// In en, this message translates to:
  /// **'Ready to explore {city}?'**
  String onb2CommitTitleCity(String city);

  /// No description provided for @onb2CommitTitleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Ready to start exploring?'**
  String get onb2CommitTitleGeneric;

  /// No description provided for @onb2HoldHintIdle.
  ///
  /// In en, this message translates to:
  /// **'Press and hold'**
  String get onb2HoldHintIdle;

  /// No description provided for @onb2HoldHintActive.
  ///
  /// In en, this message translates to:
  /// **'Keep holding'**
  String get onb2HoldHintActive;

  /// No description provided for @onb2HoldHintRetry.
  ///
  /// In en, this message translates to:
  /// **'Hold a little longer, or tap the link below'**
  String get onb2HoldHintRetry;

  /// No description provided for @onb2TapFallbackCity.
  ///
  /// In en, this message translates to:
  /// **'Or tap to explore {city}'**
  String onb2TapFallbackCity(String city);

  /// No description provided for @onb2TapFallbackGeneric.
  ///
  /// In en, this message translates to:
  /// **'Or tap to start exploring'**
  String get onb2TapFallbackGeneric;

  /// No description provided for @onb2HoldSemanticsCity.
  ///
  /// In en, this message translates to:
  /// **'Explore {city}'**
  String onb2HoldSemanticsCity(String city);

  /// No description provided for @onb2HoldSemanticsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get onb2HoldSemanticsGeneric;

  /// No description provided for @onb2StampPageTitleCity.
  ///
  /// In en, this message translates to:
  /// **'Your {city} stamp is waiting'**
  String onb2StampPageTitleCity(String city);

  /// No description provided for @onb2StampPageTitleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Your first stamp is waiting'**
  String get onb2StampPageTitleGeneric;

  /// No description provided for @onb2StampPageBodyCity.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip to {city} and check in when you\'re there: the stamp then lands on your profile.'**
  String onb2StampPageBodyCity(String city);

  /// No description provided for @onb2StampPageBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip and check in when you\'re there: every city you visit adds a stamp to your profile.'**
  String get onb2StampPageBodyGeneric;

  /// No description provided for @onb2StampLabelFallback.
  ///
  /// In en, this message translates to:
  /// **'FIRST STOP'**
  String get onb2StampLabelFallback;

  /// No description provided for @onb2InviteSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a trip or sign in'**
  String get onb2InviteSheetTitle;

  /// No description provided for @onb2InviteSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Got a code from a friend? Enter it and we\'ll take you to their trip once you\'re signed in.'**
  String get onb2InviteSheetSubtitle;

  /// No description provided for @onb2InviteContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with code'**
  String get onb2InviteContinue;

  /// No description provided for @onb2InviteOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get onb2InviteOr;

  /// No description provided for @onb2InviteCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invite codes have 6 letters or numbers.'**
  String get onb2InviteCodeInvalid;

  /// No description provided for @onb2InvitePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: nothing was saved and no trip was joined.'**
  String get onb2InvitePreviewNote;

  /// No description provided for @profileSince.
  ///
  /// In en, this message translates to:
  /// **'Traveling since {date}'**
  String profileSince(String date);

  /// No description provided for @profileCollection.
  ///
  /// In en, this message translates to:
  /// **'Your collection'**
  String get profileCollection;

  /// No description provided for @profileFavoritesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved places yet} =1{1 saved place} other{{count} saved places}}'**
  String profileFavoritesCount(int count);

  /// No description provided for @profileMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where you\'ve been'**
  String get profileMapSubtitle;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
