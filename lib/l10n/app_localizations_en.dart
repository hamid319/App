// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get guestFavoritesNote =>
      'You’ll keep the favorites you saved as a guest.';

  @override
  String get gateProfileSubtitle =>
      'Your favorite places, trips and friends. All in one place.';

  @override
  String get dayPlanMoveTo => 'Move to another day';

  @override
  String get dayPlanRemove => 'Remove from plan';

  @override
  String get dayPlanAddStop => 'Add a place';

  @override
  String get dayPlanAddNone => 'Every wishlist place is already planned.';

  @override
  String get dayPlanSwapDay => 'Swap with another day';

  @override
  String get dayPlanPickDay => 'Which day?';

  @override
  String dayPlanMoved(String day) {
    return 'Moved to $day.';
  }

  @override
  String dayPlanSwapped(String day) {
    return 'Swapped with $day.';
  }

  @override
  String get dayPlanDrag => 'Drag to reorder';

  @override
  String get dayPlanReplan => 'Plan again';

  @override
  String get dayPlanReplanTitle => 'Plan again?';

  @override
  String get dayPlanReplanBody =>
      'The plan is made again from the wishlist. Your changes to the days are replaced.';

  @override
  String get pushSettingTitle => 'Notifications';

  @override
  String get pushSettingSubtitle => 'Matches, members, costs, album';

  @override
  String checkInReminderTitle(String city) {
    return 'Arrived in $city?';
  }

  @override
  String get checkInReminderBody => 'Open Out We Go and get your stamp.';

  @override
  String get checkInTitle => 'Get your stamp';

  @override
  String checkInSubtitle(String city) {
    return 'In $city? Check in on site';
  }

  @override
  String get checkInStamped => 'Stamped';

  @override
  String get checkInOpenPass => 'See it in your Stamps';

  @override
  String checkInDone(String city) {
    return 'Stamped! $city is now in your Stamps.';
  }

  @override
  String checkInTooFar(int km, String city) {
    return 'You are still $km km from $city. Check in once you are there.';
  }

  @override
  String get checkInNoLocation =>
      'We need your location for the stamp. Allow it in the settings.';

  @override
  String get passportStampPending => 'Check in on site';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get reload => 'Reload';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get leave => 'Leave';

  @override
  String get join => 'Join';

  @override
  String get create => 'Create';

  @override
  String get end => 'End';

  @override
  String get clear => 'Clear';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navGroups => 'Groups';

  @override
  String get navProfile => 'Profile';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get gateGroupSwipeTitle =>
      'Create an account to swipe together with a group';

  @override
  String get gateGroupsTitle => 'Create an account to create or join a group';

  @override
  String get gateJoinGroupTitle => 'Create an account to join this group';

  @override
  String get gateGroupMatchesTitle =>
      'Create an account to see your group matches';

  @override
  String get gateProfileTitle => 'Make Out We Go yours.';

  @override
  String get gateFavoritesTitle => 'Create an account to keep your favorites';

  @override
  String get gateBody =>
      'It only takes a minute, and the places you liked as a guest come with you.';

  @override
  String get gateCreateAccount => 'Create account';

  @override
  String get gatePerkFavorites => 'Your favorites';

  @override
  String get gatePerkFavoritesBody => 'With you on every device';

  @override
  String get gatePerkGroups => 'Plan together';

  @override
  String get gatePerkGroupsBody => 'Organize trips with friends';

  @override
  String get gatePerkStamps => 'Collect memories';

  @override
  String get gatePerkStampsBody => 'Explore cities and collect stamps';

  @override
  String get gateHaveAccount => 'I already have an account';

  @override
  String get loginTitle => 'Login';

  @override
  String get registerTitle => 'Register';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get nameLabel => 'Name / username';

  @override
  String get nameHint => 'What should others call you?';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get emailInvalid => 'Please enter a valid email';

  @override
  String get passwordRequired => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get nameRequired => 'Please enter a name';

  @override
  String get nameTooShort => 'Name must be at least 2 characters';

  @override
  String get loginButton => 'Login';

  @override
  String get registerButton => 'Create account';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register';

  @override
  String get haveAccountLogin => 'Already a member? Sign in';

  @override
  String get continueAsGuest => 'Continue without an account';

  @override
  String get authUserNotFound => 'No account found with this email';

  @override
  String get authWrongPassword => 'Incorrect password';

  @override
  String get authInvalidEmail => 'Invalid email address';

  @override
  String get authUserDisabled => 'This account has been disabled';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authNetwork =>
      'Network error. Please check your internet connection.';

  @override
  String get authInvalidCredential => 'Incorrect email or password';

  @override
  String get loginFailed => 'Login failed. Please try again.';

  @override
  String continueWithProvider(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get orDivider => 'or use email';

  @override
  String get authAccountExistsOtherMethod =>
      'This email already has an Out We Go account. Log in with your email and password.';

  @override
  String get linkAccountTitle => 'You already have an account';

  @override
  String linkAccountBody(String email, String provider) {
    return '$email already has an Out We Go account with a password. Enter it once to connect $provider. After that you can sign in either way.';
  }

  @override
  String linkAccountButton(String provider) {
    return 'Connect $provider';
  }

  @override
  String get signupFailed => 'Sign-up failed. Please try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorPermissionDenied => 'You don\'t have permission to do that.';

  @override
  String get errorNoConnection =>
      'No connection. Please check your internet and try again.';

  @override
  String get errorNotFound => 'This item no longer exists.';

  @override
  String get errorEmailInUse =>
      'This email already has an account. Please log in instead.';

  @override
  String get errorWeakPassword => 'Please choose a stronger password.';

  @override
  String get errorGroupNotFound => 'Group not found.';

  @override
  String get errorInvalidInviteCode => 'Invalid invite code.';

  @override
  String get errorJoiningDisabled =>
      'Joining is currently disabled for this group.';

  @override
  String get errorAdminOnlyStart => 'Only the admin can start the session.';

  @override
  String get errorAdminOnlyEnd => 'Only the admin can end the session.';

  @override
  String get errorAdminOnlyReorder => 'Only the admin can reorder the list.';

  @override
  String get errorNoPlacesForDestination =>
      'No places found for this destination.';

  @override
  String get errorGroupLocationRequired =>
      'Set a group location before starting a session.';

  @override
  String get errorSessionNotFound => 'This session no longer exists.';

  @override
  String get errorNotLoggedIn => 'Please log in and try again.';

  @override
  String get errorLoadPlaces => 'Could not load places.';

  @override
  String get errorLoadFavorites => 'Could not load your favorites.';

  @override
  String get errorLoadPlace => 'Could not load this place.';

  @override
  String get errorOpenMaps => 'Could not open the Maps app.';

  @override
  String get errorLoadProfile => 'Could not load your profile.';

  @override
  String get errorUpdateProfile => 'Could not update your profile.';

  @override
  String get errorLoadAccount => 'Could not load your account.';

  @override
  String get errorLoadGroups => 'Could not load your groups.';

  @override
  String get errorCreateGroup => 'Could not create the group.';

  @override
  String get errorStartSession => 'Could not start the session.';

  @override
  String get errorJoinGroup => 'Could not join the group.';

  @override
  String get errorDeleteGroup => 'Could not delete the group.';

  @override
  String get errorLoadSessions => 'Could not load past sessions.';

  @override
  String get errorLoadResults => 'Could not load results.';

  @override
  String get discoverTitle => 'Discover Places';

  @override
  String get errorLoadingPlacesTitle => 'Error loading places';

  @override
  String get noMorePlacesTitle => 'No more places!';

  @override
  String get seenAllPlaces => 'You have seen all places';

  @override
  String get guestLikeHint =>
      'Saved! Create an account to keep your favorites for good.';

  @override
  String get signUp => 'Sign up';

  @override
  String get addedToFavorites => 'Added to favorites!';

  @override
  String get skip => 'Skip';

  @override
  String get like => 'Like';

  @override
  String get likeStamp => 'LIKE';

  @override
  String get nopeStamp => 'NOPE';

  @override
  String get favoritesTitle => 'Your Favorites';

  @override
  String get moreOptions => 'More options';

  @override
  String get clearFavoritesMenu => 'Clear favorites & swipe history';

  @override
  String get removeFromFavoritesTooltip => 'Remove from favorites';

  @override
  String placeRemovedFromFavorites(String name) {
    return '$name removed from favorites';
  }

  @override
  String placeAddedToFavorites(String name) {
    return '$name added to favorites!';
  }

  @override
  String get clearEverythingTitle => 'Clear everything?';

  @override
  String get clearEverythingBody =>
      'This removes all your favorites and your swipe history, so places you already swiped will show up again. This cannot be undone.';

  @override
  String get clearedSnack => 'Favorites and swipe history cleared';

  @override
  String get noFavoritesTitle => 'No favorites yet';

  @override
  String get noFavoritesBody =>
      'Start swiping to add places to your favorites!';

  @override
  String get endSessionTitle => 'End session?';

  @override
  String get endSessionBody =>
      'This will end the session for all participants.';

  @override
  String get endSession => 'End session';

  @override
  String get timeIsUp => 'Time is up!';

  @override
  String get waitingForSessionEnd => 'Waiting for session to end...';

  @override
  String get viewedAllPlaces => 'You have viewed all places';

  @override
  String get liked => 'Liked';

  @override
  String get skipped => 'Skipped';

  @override
  String get placeFallbackTitle => 'Place';

  @override
  String get placeNotFound => 'Place not found';

  @override
  String get tags => 'Tags';

  @override
  String get coordinates => 'Coordinates';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get groupResultsTitle => 'Group Results';

  @override
  String get failedToLoadGroup => 'Failed to load group';

  @override
  String get noGroupTitle => 'No Group';

  @override
  String get noGroupMessage => 'Create or join a group first';

  @override
  String get noCompletedSessionsTitle => 'No Completed Sessions';

  @override
  String get noCompletedSessionsBody => 'Finish a session to see results here.';

  @override
  String get noQualifiedPlacesTitle => 'No Qualified Places';

  @override
  String get noQualifiedPlacesBody =>
      'Places need enough likes to appear here.';

  @override
  String get sessionInProgress => 'in progress';

  @override
  String get groupDetailsTitle => 'Group Details';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get loginToUseGroups => 'Please login to use groups';

  @override
  String get groupNotFound => 'Group not found';

  @override
  String get newGroupButton => 'New';

  @override
  String get statusLive => 'Live';

  @override
  String get statusDone => 'Done';

  @override
  String get statusStart => 'Start';

  @override
  String get statusIdle => 'Idle';

  @override
  String get unnamedGroup => 'Unnamed Group';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get noGroupsTitle => 'No Groups Yet';

  @override
  String get noGroupsBody => 'Create a new group or join an existing one';

  @override
  String get createNewGroup => 'Create New Group';

  @override
  String get groupNameLabel => 'Group Name';

  @override
  String get groupNameHint => 'Enter group name';

  @override
  String get countryLabel => 'Country';

  @override
  String get cityLabel => 'City';

  @override
  String groupLocation(String city, String country) {
    return 'Location: $city, $country';
  }

  @override
  String inviteCode(String code) {
    return 'Invite Code: $code';
  }

  @override
  String get inviteCodeCopied => 'Invite code copied to clipboard';

  @override
  String get joiningDisabled => 'Joining is disabled (Session active)';

  @override
  String get waitingForAdmin => 'Waiting for the admin to start a session.';

  @override
  String get adminControls => 'Admin Controls';

  @override
  String get limitType => 'Limit Type: ';

  @override
  String get limitSwipes => 'Swipes';

  @override
  String get limitTime => 'Time (mins)';

  @override
  String get timeLimitLabel => 'Time Limit: ';

  @override
  String get swipeLimitLabel => 'Swipe Limit: ';

  @override
  String get minutesSuffix => 'mins';

  @override
  String get startSession => 'Start Session';

  @override
  String get endSessionEarly => 'End Session Early';

  @override
  String membersHeader(int count) {
    return 'Members ($count)';
  }

  @override
  String memberFallback(int number) {
    return 'Member $number';
  }

  @override
  String memberYou(String name) {
    return '$name (you)';
  }

  @override
  String get admin => 'Admin';

  @override
  String get continueSwiping => 'Continue Swiping';

  @override
  String get viewMatches => 'View Matches';

  @override
  String get leaveGroup => 'Leave Group';

  @override
  String get enterNameAndLocation => 'Please enter name and select location';

  @override
  String get groupCreated => 'Group created successfully!';

  @override
  String get timeLimitRange => 'Time limit must be between 1 and 120 mins';

  @override
  String get swipeLimitRange => 'Swipe limit must be between 1 and 100';

  @override
  String get sessionStarted => 'Session started!';

  @override
  String get joinGroupViaInvite => 'Join Group via Invite';

  @override
  String get inviteCodeFieldLabel => 'Invite Code (6 chars)';

  @override
  String get enterInviteCode => 'Please enter an Invite Code';

  @override
  String get joinedGroup => 'Successfully joined group!';

  @override
  String get leaveGroupTitle => 'Leave Group?';

  @override
  String get leaveGroupBody => 'Are you sure you want to leave this group?';

  @override
  String get leftGroup => 'Left group';

  @override
  String get deleteGroupTitle => 'Delete Group';

  @override
  String deleteGroupBody(String name) {
    return 'Are you sure you want to delete \'$name\'? This cannot be undone.';
  }

  @override
  String get joinedViaLink => 'Joined group via link!';

  @override
  String get joiningGroup => 'Joining Group...';

  @override
  String get profileTitle => 'Profile';

  @override
  String get loginToViewProfile => 'Please login to view your profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get accountInfo => 'Account Info';

  @override
  String get noEmail => 'No email provided';

  @override
  String get displayNameLabel => 'Display Name';

  @override
  String get profileUpdated => 'Profile updated!';

  @override
  String get userFallbackName => 'User';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppSection => 'General';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacySubtitle => 'How your data is used';

  @override
  String get security => 'Security';

  @override
  String get securitySubtitle => 'How your account is protected';

  @override
  String get logout => 'Log out';

  @override
  String get logoutSubtitle => 'Sign out on this device';

  @override
  String get logoutConfirm => 'Do you really want to log out?';

  @override
  String get privacyWhatWeStore => 'What we process';

  @override
  String get privacyItemLocation =>
      '• Location only with your permission, for places nearby, the stamp book check-in and, if you turn it on, your trip group. Only your latest point is stored then, while the trip runs.';

  @override
  String get privacyWhereStored => 'Where it is stored';

  @override
  String get privacyWhereStoredBody =>
      'Your data is stored with Google Firebase, the database in Frankfurt am Main. Maps come from Mapbox, place photos through Cloudflare. Place data comes from OpenStreetMap, Wikidata, Wikimedia Commons and Overture Maps. We don\'t sell data or use ad tracking.';

  @override
  String get privacyRights => 'Your rights';

  @override
  String get privacyRightsBody =>
      'You can request access, correction, deletion and restriction, and withdraw consent at any time. You can delete your account yourself under Settings → Delete account.';

  @override
  String get privacyItemAccount =>
      '• Account: email address, display name, profile picture and, optionally, your PayPal.Me name. Trip members see your name, picture and PayPal.Me name, never your email.';

  @override
  String get privacyItemTrips =>
      '• Trips: members, swipes, wishlist, day plans, costs, packing list and the photo album, visible to the trip\'s members.';

  @override
  String get privacyItemReceipts =>
      '• Receipt photos are read on your device and never uploaded. We store only the recognised items.';

  @override
  String get privacyItemDiagnostics =>
      '• Crash reports through Firebase Crashlytics (90 days) and a push token if you allow notifications.';

  @override
  String get privacyFullPolicy => 'Full privacy policy';

  @override
  String get securityHeader => 'How your account is protected';

  @override
  String get securityItemAuth => '✓ Sign-in handled by Firebase Authentication';

  @override
  String get securityItemHttps =>
      '✓ All data is sent over encrypted connections (HTTPS)';

  @override
  String get securityTips => 'Tips';

  @override
  String get securityTipPassword => '• Use a strong, unique password';

  @override
  String get securityTipLogout => '• Log out on shared devices';

  @override
  String get securityTipUpdate => '• Keep the app up to date';

  @override
  String get securityComingSoon =>
      'Changing your password and two-factor authentication are coming in a future version.';

  @override
  String get createAccountToManage =>
      'Create an account to manage your profile and log in on other devices.';

  @override
  String get tagTouristAttraction => 'Sight';

  @override
  String get tagMuseum => 'Museum';

  @override
  String get tagArtGallery => 'Gallery';

  @override
  String get tagArt => 'Art';

  @override
  String get tagCulture => 'Culture';

  @override
  String get tagHistoricalLandmark => 'Historic site';

  @override
  String get tagCulturalLandmark => 'Landmark';

  @override
  String get tagLandmark => 'Landmark';

  @override
  String get tagHistory => 'History';

  @override
  String get tagChurch => 'Place of worship';

  @override
  String get tagPark => 'Park';

  @override
  String get tagGarden => 'Garden';

  @override
  String get tagMonument => 'Monument';

  @override
  String get tagNationalPark => 'National park';

  @override
  String get tagObservationDeck => 'Observation deck';

  @override
  String get tagTheater => 'Theatre';

  @override
  String get tagPlayground => 'Playground';

  @override
  String get tagShoppingMall => 'Shopping mall';

  @override
  String get tagNature => 'Nature';

  @override
  String get tagNaturalFeature => 'Nature spot';

  @override
  String get tagOutdoors => 'Outdoors';

  @override
  String get tagBeach => 'Beach';

  @override
  String get tagViewpoint => 'Viewpoint';

  @override
  String get tagHiking => 'Hiking';

  @override
  String get tagFamily => 'Family';

  @override
  String get tagScience => 'Science';

  @override
  String get tagZoo => 'Zoo';

  @override
  String get tagAquarium => 'Aquarium';

  @override
  String get tagAmusementPark => 'Theme park';

  @override
  String get tagShopping => 'Shopping';

  @override
  String get tagMarket => 'Market';

  @override
  String get tagNightlife => 'Nightlife';

  @override
  String get tagMusic => 'Music';

  @override
  String get tagArchitecture => 'Architecture';

  @override
  String get tagPhotoSpot => 'Photo spot';

  @override
  String get undo => 'Undo last swipe';

  @override
  String get details => 'Details';

  @override
  String get undone => 'Brought back';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSystem => 'System default';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get sessionLive => 'Session in progress';

  @override
  String sessionTimeLeft(int minutes) {
    return '$minutes min left';
  }

  @override
  String get yourProgress => 'your progress';

  @override
  String get memberDone => 'done';

  @override
  String get whoIsSwiping => 'Who\'s still swiping?';

  @override
  String get matchTitle => 'It\'s a match!';

  @override
  String matchBody(String place) {
    return '$place made your list.';
  }

  @override
  String matchVotes(int likes, int total) {
    return '$likes of $total likes';
  }

  @override
  String get matchSeeResults => 'See all results';

  @override
  String get matchOpenPlace => 'View place';

  @override
  String get onboarding1Lead => 'Plan together,';

  @override
  String get onboarding1Accent => 'without endless chats.';

  @override
  String get onboarding1Body =>
      'Collect ideas, vote and see right away what everyone likes.';

  @override
  String get onboarding2Lead => 'Ideas become';

  @override
  String get onboarding2Accent => 'a day plan.';

  @override
  String get onboarding2Body =>
      'Out We Go turns your favourite places into short walks on the map, day by day.';

  @override
  String get onboarding3Lead => 'Split costs,';

  @override
  String get onboarding3Accent => 'no maths.';

  @override
  String get onboarding3Body =>
      'Add who paid for what. Out We Go shows who owes whom and how much.';

  @override
  String get onboardingGuest => 'Just look around as a guest';

  @override
  String filterAll(int count) {
    return 'All · $count';
  }

  @override
  String profileStats(int favorites, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      favorites,
      locale: localeName,
      other: '$favorites favorites',
      one: '1 favorite',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups trips',
      one: '1 trip',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get guestName => 'Guest';

  @override
  String get guestSubtitle => 'Not signed in';

  @override
  String get loginHeadline => 'Welcome back!';

  @override
  String get loginSubtitle => 'Your favorite places are waiting.';

  @override
  String get registerHeadline => 'Your adventure starts here.';

  @override
  String get registerSubtitle => 'Save places and plan together.';

  @override
  String get licenses => 'Open source licenses';

  @override
  String get nearby => 'Nearby';

  @override
  String get locationTitle => 'Where to?';

  @override
  String get currentLocation => 'Current location';

  @override
  String get currentLocationSubtitle => 'Places around you';

  @override
  String get searchCity => 'Search city';

  @override
  String get popularDestinations => 'Popular destinations';

  @override
  String get noCityFound => 'No matching city';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get interestsTitle => 'Interests';

  @override
  String get interestAll => 'All';

  @override
  String get interestsHint => 'Shows places that match at least one.';

  @override
  String get radiusTitle => 'Distance';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get applyFilters => 'Show places';

  @override
  String get resetFilters => 'Reset';

  @override
  String get interestCulture => 'Culture & museums';

  @override
  String get interestNature => 'Nature & parks';

  @override
  String get interestHistory => 'Sights & history';

  @override
  String get interestBeach => 'Beaches';

  @override
  String get interestViews => 'Viewpoints';

  @override
  String get interestFamily => 'Family';

  @override
  String get interestNightlife => 'Nightlife';

  @override
  String get interestShopping => 'Shopping';

  @override
  String get emptyNoPlacesTitle => 'No places here yet';

  @override
  String emptyNoPlacesBody(String place) {
    return 'We don\'t have places for $place yet. Try another destination.';
  }

  @override
  String get emptyFilteredTitle => 'Nothing matches your filters';

  @override
  String get emptyFilteredBody => 'Try other interests or a larger distance.';

  @override
  String get changePlace => 'Change place';

  @override
  String get locationNeededTitle => 'Where are you right now?';

  @override
  String get locationNeededDenied =>
      'You haven\'t shared your location. Pick a city to see places there, or allow location access.';

  @override
  String get locationNeededServicesOff =>
      'Location services are off on this device. Pick a city, or turn them on.';

  @override
  String get locationNeededNoFix =>
      'We couldn\'t find your location just now. Pick a city, or try again.';

  @override
  String get locationPickCity => 'Pick a city';

  @override
  String get locationAllow => 'Allow location';

  @override
  String get locationTurnOn => 'Turn on location';

  @override
  String get inviteCodeTitle => 'Invite code';

  @override
  String get promptBestTime => 'Best time';

  @override
  String get promptInsiderTip => 'Insider tip';

  @override
  String get promptDontMiss => 'Don\'t miss';

  @override
  String get promptGoodFor => 'Perfect for';

  @override
  String get promptFunFact => 'Did you know?';

  @override
  String photoCreditShort(String author) {
    return 'Photo: $author';
  }

  @override
  String get photoCreditsTitle => 'Photo credits';

  @override
  String get photoCreditsHint =>
      'Photos belong to their authors and are shown under the terms listed.';

  @override
  String get photoCreditUnknownAuthor => 'Unknown author';

  @override
  String get photoCreditGoogle => 'Google Maps';

  @override
  String get photoCreditWikimedia => 'Wikimedia Commons';

  @override
  String photoCreditNumber(int number) {
    return 'Photo $number';
  }

  @override
  String get errorOpenLink => 'Couldn\'t open the link.';

  @override
  String get mapsChooseTitle => 'Get directions with';

  @override
  String get appleMaps => 'Apple Maps';

  @override
  String get googleMaps => 'Google Maps';

  @override
  String get fromCalendar => 'From calendar';

  @override
  String get calendarPickTitle => 'Pick a trip from your calendar';

  @override
  String get calendarPickHint =>
      'We use the event\'s title, place and dates for the group. Nothing else leaves your phone.';

  @override
  String get calendarPermissionDenied =>
      'Out We Go has no access to your calendar. You can allow it in the iPhone or Android settings.';

  @override
  String get errorLoadCalendar => 'Couldn\'t load your calendar.';

  @override
  String get calendarNoEvents => 'No upcoming events in your calendar.';

  @override
  String get calendarCityNotFound =>
      'We couldn\'t recognise the city. Please pick it.';

  @override
  String get tripDatesLabel => 'Travel dates (optional)';

  @override
  String get clearTripDates => 'Remove dates';

  @override
  String get textSourceWikipedia => 'Text: Wikipedia, CC BY-SA';

  @override
  String get openingHoursLabel => 'Opening hours';

  @override
  String get websiteLabel => 'Website';

  @override
  String get osmAttribution => 'Map data: © OpenStreetMap contributors';

  @override
  String get openingHoursWeekdays => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get openingHoursMonths =>
      'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';

  @override
  String get openingHoursDaily => 'Daily';

  @override
  String get openingHoursAlwaysOpen => 'Open 24 hours';

  @override
  String get openingHoursClosed => 'closed';

  @override
  String get openingHoursPublicHolidays => 'public holidays';

  @override
  String get openingHoursSchoolHolidays => 'school holidays';

  @override
  String get openingHoursSunrise => 'sunrise';

  @override
  String get openingHoursSunset => 'sunset';

  @override
  String get openingHoursEaster => 'Easter';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewsNone => 'No reviews yet.';

  @override
  String get reviewsFew =>
      'Only a few reviews so far. The average appears from 3 reviews.';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get reviewWrite => 'Write a review';

  @override
  String get reviewEdit => 'Edit your review';

  @override
  String get reviewSignInToWrite => 'Sign in to write a review';

  @override
  String get reviewSheetTitle => 'Your review';

  @override
  String get reviewTextHint => 'What did you like? (optional)';

  @override
  String get reviewRatingRequired => 'Choose 1 to 5 stars.';

  @override
  String get reviewSaved => 'Thanks for your review!';

  @override
  String get reviewDeleted => 'Review deleted.';

  @override
  String get reviewDeleteButton => 'Delete review';

  @override
  String get reviewReport => 'Report';

  @override
  String get reviewReportTitle => 'Report this review?';

  @override
  String get reviewReportBody =>
      'The text will be hidden until we have checked it.';

  @override
  String get reviewReported => 'Thanks. The review is hidden for now.';

  @override
  String get reviewAnonymousAuthor => 'Anonymous';

  @override
  String get reviewYou => 'You';

  @override
  String reviewStarsLabel(int stars) {
    return '$stars of 5 stars';
  }

  @override
  String get errorSaveReview => 'Your review could not be saved.';

  @override
  String get errorLoadReviews => 'Reviews could not be loaded.';

  @override
  String get favoritesMapTitle => 'Map';

  @override
  String get favoritesShowMap => 'Show on map';

  @override
  String get favoritesMapEmpty => 'Your favorites will appear here as pins.';

  @override
  String get mapsNotConfigured =>
      'The map is not set up in this build yet (Mapbox token missing).';

  @override
  String get dayPlanTitle => 'Day plan';

  @override
  String get dayPlanSelectHint => 'Tick the places for your day plan.';

  @override
  String get dayPlanSelectPlace => 'Select for the day plan';

  @override
  String dayPlanCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create day plan ($count places)',
      one: 'Create day plan (1 place)',
    );
    return '$_temp0';
  }

  @override
  String get dayPlanView => 'View day plan';

  @override
  String get dayPlanEndNearMe => 'End near me';

  @override
  String get dayPlanStartNearMe => 'Start near me';

  @override
  String get dayPlanEndNearMeHint =>
      'Starts at the farthest place, so you finish near where you\'re staying.';

  @override
  String get dayPlanStartNearMeHint =>
      'Starts at the closest place and works outwards.';

  @override
  String get dayPlanNoLocation =>
      'You\'re not near these places, so the route starts at the first stop. Drag to change it.';

  @override
  String dayPlanLeg(String distance) {
    return '$distance as the crow flies';
  }

  @override
  String dayPlanTotal(String distance) {
    return 'Total: $distance as the crow flies';
  }

  @override
  String get dayPlanOpenRoute => 'Open route in Google Maps';

  @override
  String get dayPlanRouteCapped =>
      'Google Maps shows up to 10 stops; the first 10 are opened.';

  @override
  String get dayPlanAdminOnly =>
      'Only the group creator can change the day plan.';

  @override
  String get dayPlanNone => 'No day plan yet.';

  @override
  String get errorSaveDayPlan => 'The day plan could not be saved.';

  @override
  String distanceKmValue(String km) {
    return '$km km';
  }

  @override
  String distanceMetersValue(int meters) {
    return '$meters m';
  }

  @override
  String get matchStamp => 'Match';

  @override
  String get limitTimeShort => 'Time';

  @override
  String get sessionSetupTitle => 'New session';

  @override
  String sessionSwipesValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swipes',
      one: '1 swipe',
    );
    return '$_temp0';
  }

  @override
  String sessionMinutesValue(int count) {
    return '$count min';
  }

  @override
  String get sessionLimitLess => 'Less';

  @override
  String get sessionLimitMore => 'More';

  @override
  String get dayPlanEndShort => 'End near me';

  @override
  String get dayPlanStartShort => 'Start near me';

  @override
  String get placeSectionInfo => 'Info';

  @override
  String get placeSectionSources => 'Sources';

  @override
  String get tagRestaurant => 'Restaurant';

  @override
  String get tagCafe => 'Café';

  @override
  String get tagBar => 'Bar';

  @override
  String get tagPub => 'Pub';

  @override
  String get tagBiergarten => 'Beer garden';

  @override
  String get tagNightClub => 'Club';

  @override
  String get interestFood => 'Food & drink';

  @override
  String homeHeadlineCity(String city) {
    return 'What are we doing in $city today?';
  }

  @override
  String get homeHeadlineNearby => 'What are we doing today?';

  @override
  String get homeStartSwiping => 'Start swiping';

  @override
  String homeStartSwipingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places waiting for you',
      one: '1 place waiting for you',
      zero: 'No places yet',
    );
    return '$_temp0';
  }

  @override
  String get homeSectionMustSees => 'Must-sees';

  @override
  String get homeSectionTonight => 'Tonight';

  @override
  String get homeSectionHiddenGems => 'Hidden gems';

  @override
  String get homeSeeAll => 'All';

  @override
  String get homeVenuesComingTitle => 'Bars & restaurants coming soon';

  @override
  String get homeVenuesComingBody =>
      'We\'re collecting the best spots for your evening.';

  @override
  String get collectionEmpty => 'Nothing here yet. Try another city.';

  @override
  String get navTrips => 'Trips';

  @override
  String get profileFavoritesMap => 'Favorites on the map';

  @override
  String get inviteCodeHint => 'ABC123';

  @override
  String get paypalHandleTitle => 'PayPal.me name';

  @override
  String get paypalHandleNone => 'Not set';

  @override
  String get paypalHandleBody =>
      'Trip members can pay you back through your paypal.me link. Optional.';

  @override
  String get paypalHandlePrefix => 'paypal.me/';

  @override
  String get paypalHandleHint => 'yourname';

  @override
  String get tripsTitle => 'Trips';

  @override
  String get tripsPlanned => 'Planned trips';

  @override
  String get tripsPast => 'Past trips';

  @override
  String get tripsEmptyTitle => 'Where to next?';

  @override
  String get tripsEmptyBody =>
      'Plan together, swipe ideas and split the costs.';

  @override
  String get tripNewTitle => 'Plan a new trip';

  @override
  String get tripJoinByCode => 'Join with a code';

  @override
  String get tripCreateButton => 'Create trip';

  @override
  String tripCountdown(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get tripOngoing => 'On the road';

  @override
  String tripPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String tripOpenPolls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open polls',
      one: '1 open poll',
    );
    return '$_temp0';
  }

  @override
  String get tripTabPlan => 'Overview';

  @override
  String get tripStepsTitle => 'How this trip works';

  @override
  String tripStepsProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get tripStepSwipeTitle => 'Swipe places';

  @override
  String get tripGuideSwipeBody =>
      'Swipe through places at your destination: right if you like one, left if not. Places the group likes land on the wishlist.';

  @override
  String get tripStepSwipeButton => 'Start swiping';

  @override
  String get tripStepFriendsTitle => 'Invite friends';

  @override
  String get tripStepFriendsBody =>
      'Everyone swipes on their own phone. The more join, the better the matches. Works alone too.';

  @override
  String get tripStepWishlistTitle => 'Fill the wishlist';

  @override
  String get tripStepWishlistBody =>
      'Collect at least 3 places: by swiping, with search or with \"+ Idea\".';

  @override
  String get tripStepWishlistButton => 'Search places';

  @override
  String get tripStepPlanTitle => 'Create the day plan';

  @override
  String get tripStepPlanBody =>
      'The app spreads your wishlist over the trip days, with a route on the map. You can change everything afterwards.';

  @override
  String get tripStepPlanEarly => 'Create the day plan now';

  @override
  String get tripStepsDoneTitle => 'Trip planned';

  @override
  String get tripStepsOptional => 'Optional';

  @override
  String get tripStepsTitleSolo => 'How this trip works';

  @override
  String get tripGuideSwipeBodySolo =>
      'Swipe through places at your destination: right if you like one, left if not. What you like lands on the wishlist.';

  @override
  String get tripStepWishlistBodySolo =>
      'Collect at least 3 places: by swiping, with search or with \"+ Idea\".';

  @override
  String get tripStepPlanBodySolo =>
      'The app spreads your wishlist over the trip days, with a route on the map. You can change everything afterwards.';

  @override
  String get tripStepPlanNeedsDatesSolo =>
      'Set your travel dates first, otherwise everything lands on one day.';

  @override
  String get tripMapNoPlanBodySolo =>
      'Your day plan appears here with its route once you have created it. This is how you get there:';

  @override
  String get tripWishlistEmptySolo =>
      'Collect what you want to see and do. Ideas with a place go into the day plan.';

  @override
  String get tripExpensesEmptySolo =>
      'No expenses yet. Add what you spend on the trip to keep track of your budget.';

  @override
  String get journalEmptyBodySolo =>
      'Upload your trip photos to keep them in one place.';

  @override
  String get recapPlacesSolo => 'Your places';

  @override
  String get tripSpentSolo => 'You spent';

  @override
  String get receiptItemsSolo => 'Items';

  @override
  String get tripCreatedSwipe => 'Start swiping';

  @override
  String get tripStepPlanNeedsDates =>
      'Set your travel dates first, otherwise everything lands on one day.';

  @override
  String get tripStepPlanOneDay => 'Create it for one day anyway';

  @override
  String get swipeHintTitle => 'How swiping works';

  @override
  String get swipeHintBody =>
      'Swipe right or tap ♥ if you like a place, left or ✕ if not. ★ is a super-like. Tap the card for details.';

  @override
  String get swipeHintGotIt => 'Got it';

  @override
  String get tripSectionOnTheWay => 'For the trip';

  @override
  String get tripPhrasesSubtitle => 'Key phrases for the local language';

  @override
  String get tripMapNoPlanBody =>
      'Your day plan appears here with its route once you have created it. This is how you get there:';

  @override
  String get tripTabMap => 'Map';

  @override
  String get tripTabJournal => 'Album';

  @override
  String get tripTabCosts => 'Costs';

  @override
  String get tripInvite => 'Invite';

  @override
  String get tripInviteFriends => 'Invite friends';

  @override
  String tripInviteMessage(String trip, String code, String link) {
    return 'Join our trip \"$trip\" on Out We Go: $link\n\nWith the app: open Trips, tap + and enter the code $code.';
  }

  @override
  String get tripInviteCopied => 'Invitation copied. Paste it into a chat.';

  @override
  String get tripLeave => 'Leave trip';

  @override
  String get tripDelete => 'Delete trip';

  @override
  String get tripNewPoll => 'New poll';

  @override
  String get tripPollQuestionHint => 'Question, e.g. Where do we stay?';

  @override
  String tripPollOptionHint(int number) {
    return 'Option $number';
  }

  @override
  String get tripPollAddOption => 'Add option';

  @override
  String get tripPollCreate => 'Start poll';

  @override
  String tripPollVoted(int voters, int members) {
    return '$voters of $members voted';
  }

  @override
  String get tripPollClosed => 'Closed';

  @override
  String get tripPollClose => 'End poll';

  @override
  String get tripPollReopen => 'Reopen poll';

  @override
  String get tripWishlist => 'Wishlist';

  @override
  String get tripAddIdea => '+ Idea';

  @override
  String get tripWishlistEmpty =>
      'Collect what you want to see and do. Ideas with a place go into the day plan.';

  @override
  String get tripAddIdeaTitle => 'New idea';

  @override
  String get tripIdeaHint => 'Place, activity or link';

  @override
  String get tripAddIdeaButton => 'Add idea';

  @override
  String tripIdeaSuggestions(String city) {
    return 'Places in $city';
  }

  @override
  String tripIdeaBy(String name) {
    return 'by $name';
  }

  @override
  String get tripIdeaByYou => 'by you';

  @override
  String get tripIdeaFromSwipe => 'from swiping';

  @override
  String get tripIdeaFromLink => 'link';

  @override
  String get tripIdeaDeleteTitle => 'Delete idea?';

  @override
  String get tripLikeIdea => 'Like';

  @override
  String tripBuildPlan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Build day plan from $count ideas',
      one: 'Build day plan from 1 idea',
    );
    return '$_temp0';
  }

  @override
  String get tripSwipeTitle => 'Collect ideas by swiping';

  @override
  String get tripSwipeSheetBody =>
      'Everyone swipes through the same places. Afterwards you see what the group likes and can add it to the wishlist.';

  @override
  String get tripSwipeLive => 'Swipe round is running';

  @override
  String get tripImportMatches => 'Add matches to the wishlist';

  @override
  String tripMatchesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas added',
      one: '1 idea added',
      zero: 'No new matches to add',
    );
    return '$_temp0';
  }

  @override
  String get tripNoPlanTitle => 'No day plan yet';

  @override
  String tripDayN(int number) {
    return 'Day $number';
  }

  @override
  String tripDaySummary(int stops, String distance, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
    );
    return '$_temp0 · $distance on foot · $minutes min';
  }

  @override
  String get tripDayEmpty => 'Nothing planned for this day.';

  @override
  String tripWalkMinutes(int minutes) {
    return '$minutes min walk';
  }

  @override
  String get tripYouGet => 'You get';

  @override
  String get tripYouOwe => 'You owe';

  @override
  String get tripAllSettled => 'All settled';

  @override
  String tripOwesYou(String name) {
    return '$name owes you';
  }

  @override
  String tripYouOweTo(String name) {
    return 'You owe $name';
  }

  @override
  String tripOwes(String from, String to) {
    return '$from owes $to';
  }

  @override
  String get tripRequestPaypal => 'Request via PayPal link';

  @override
  String tripPayWithPaypal(String name) {
    return 'Pay $name with PayPal';
  }

  @override
  String tripRequestIntro(String trip) {
    return 'Costs for \"$trip\":';
  }

  @override
  String tripRequestLine(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String tripPaypalRequestLine(String name, String amount, String link) {
    return '$name: $amount, $link';
  }

  @override
  String get tripRequestCopied =>
      'Request copied. Paste it into your group chat.';

  @override
  String get tripRequestCopiedNoPaypal =>
      'Request copied. Add your PayPal.me name in Settings to include a payment link.';

  @override
  String get tripExpenses => 'Expenses';

  @override
  String tripExpensesTotal(String amount) {
    return 'total $amount';
  }

  @override
  String get tripExpensesEmpty =>
      'No expenses yet. Add what someone paid for the group.';

  @override
  String get tripAddExpense => 'Add expense';

  @override
  String get tripExpenseTitleHint => 'What for? e.g. Dinner';

  @override
  String get tripExpenseAmountHint => 'Amount';

  @override
  String get tripExpensePaidBy => 'Paid by';

  @override
  String get tripExpenseSplitWith => 'Split between';

  @override
  String get tripExpenseSplitEqually => 'Split equally';

  @override
  String tripExpensePerPerson(String amount) {
    return 'Split equally: $amount per person';
  }

  @override
  String get tripExpenseTitleMissing => 'Enter what the expense was for.';

  @override
  String get tripExpenseAmountInvalid =>
      'Enter an amount above zero, e.g. 12,50.';

  @override
  String get tripExpenseNoParticipants => 'Choose at least one person.';

  @override
  String get tripExpenseDeleteTitle => 'Delete expense?';

  @override
  String get tripYou => 'You';

  @override
  String get tripYouPaid => 'You paid';

  @override
  String get tripSplitEqually => 'split equally';

  @override
  String tripSplitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'only $count people',
      one: 'only 1 person',
    );
    return '$_temp0';
  }

  @override
  String tripSplitOnlyFor(String name) {
    return 'only for $name';
  }

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot your password?';

  @override
  String get forgotPasswordBody =>
      'Enter your email and we\'ll send you a link to set a new password.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get resetLinkSentTitle => 'Check your inbox';

  @override
  String resetLinkSentBody(String email) {
    return 'If there is an account for $email, a link to reset your password is on its way. It is valid for one hour. Also check your spam folder.';
  }

  @override
  String get resendResetLink => 'Send again';

  @override
  String resendIn(int seconds) {
    return 'Send again in $seconds s';
  }

  @override
  String get useOtherEmail => 'Use a different email';

  @override
  String get resetLinkFailed => 'The link could not be sent. Please try again.';

  @override
  String get resetPasswordSetting => 'Reset password';

  @override
  String get resetPasswordSettingSubtitle =>
      'We\'ll email you a link to set a new password';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account and data';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountIntro => 'This permanently deletes:';

  @override
  String get deleteAccountItemProfile =>
      '• Your profile: name, email address and profile photo';

  @override
  String get deleteAccountItemActivity =>
      '• Your favorites, swipes and place reviews';

  @override
  String get deleteAccountItemTrips =>
      '• Your membership in all trips. Trips where you are the only member are deleted completely. In shared trips, the longest-standing member becomes the organizer.';

  @override
  String get deleteAccountKeptTitle => 'What stays';

  @override
  String get deleteAccountKeptBody =>
      'Expenses, ideas and polls in shared trips stay so the other members\' plans and balances remain correct. They are shown without your name.';

  @override
  String get deleteAccountIrreversible => 'This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get deleteAccountPasswordTitle => 'Confirm with your password';

  @override
  String get deleteAccountPasswordBody =>
      'For your security, please enter your password again to delete your account.';

  @override
  String get deleteAccountReauthTitle => 'Confirm it\'s you';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'For your security, confirm with $provider once more. Your account is deleted right after.';
  }

  @override
  String deleteAccountReauthButton(String provider) {
    return 'Confirm with $provider';
  }

  @override
  String get deleteAccountInProgress => 'Deleting your account…';

  @override
  String get deleteAccountDone => 'Your account has been deleted.';

  @override
  String get deleteAccountFailed =>
      'Your account could not be deleted. Please try again.';

  @override
  String get addToTrip => 'Add to trip';

  @override
  String get addToTripShort => 'Add to trip';

  @override
  String addToTripSaved(String trip) {
    return 'Saved to $trip';
  }

  @override
  String addToTripAlready(String trip) {
    return 'Already in $trip';
  }

  @override
  String get addToTripOpen => 'Open';

  @override
  String get addToTripAdded => 'Added';

  @override
  String get addToTripNoTrips =>
      'You don\'t have a trip yet. Create one to collect places with your friends.';

  @override
  String get addToTripCreate => 'Create trip';

  @override
  String get tripEditExpense => 'Edit expense';

  @override
  String tripExpenseAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get tripExpenseAddedByYou => 'Added by you';

  @override
  String get errorExpenseNotCreator =>
      'Only the person who added this expense can change it.';

  @override
  String get tripOffline => 'Offline';

  @override
  String get tripSyncing => 'Syncing…';

  @override
  String get tripOfflineHint =>
      'Changes are saved on this device and synced when you\'re back online.';

  @override
  String get journalAddEntry => 'Add note';

  @override
  String get journalEmptyTitle => 'No photos yet';

  @override
  String get journalEmptyBody =>
      'Upload your photos. Everyone on the trip sees them and can save them, iPhone or Android.';

  @override
  String journalDayHeader(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get journalDay => 'Day';

  @override
  String get journalTextHint => 'What happened?';

  @override
  String get journalAddPhotos => 'Add photos';

  @override
  String get journalCamera => 'Camera';

  @override
  String get journalRemovePhoto => 'Remove photo';

  @override
  String journalPhotoLimit(int max) {
    return 'Up to $max photos per entry.';
  }

  @override
  String get journalNeedsContent => 'Write something or add a photo.';

  @override
  String journalUploading(int done, int total) {
    return 'Uploading photo $done of $total…';
  }

  @override
  String get journalOfflinePhotos =>
      'Photos can only be uploaded with a connection. Try again online, or save the text without photos.';

  @override
  String get journalSaveError => 'Couldn\'t save the entry.';

  @override
  String get journalPickError => 'Couldn\'t open your photos.';

  @override
  String get journalEditText => 'Edit text';

  @override
  String get journalEntryOptions => 'Entry options';

  @override
  String get journalDeleteTitle => 'Delete entry?';

  @override
  String get journalDeleteBody => 'Its photos are deleted too.';

  @override
  String journalPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get journalOpenRecap => 'View recap';

  @override
  String get journalRecapShort => 'Recap';

  @override
  String get journalAddShort => 'Photos';

  @override
  String get passportTitle => 'Stamps';

  @override
  String get passportCoverTitle => 'STAMPS';

  @override
  String get passportCoverSubtitle => 'YOUR TRAVELS';

  @override
  String get passportDataName => 'Name';

  @override
  String get passportDataSince => 'Member since';

  @override
  String get passportDataNumber => 'No.';

  @override
  String get passportDataCountries => 'Countries';

  @override
  String get passportDataCities => 'Cities';

  @override
  String get passportShare => 'Share page';

  @override
  String get passportShareTitle => 'My Stamps';

  @override
  String passportShareStats(int countries, int cities) {
    String _temp0 = intl.Intl.pluralLogic(
      countries,
      locale: localeName,
      other: '$countries countries',
      one: '1 country',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cities,
      locale: localeName,
      other: '$cities cities',
      one: '1 city',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get passportShareTagline => 'Plan trips together with Out We Go';

  @override
  String get passportShareError => 'Couldn\'t create the image.';

  @override
  String get passportPageTitle => 'STAMPS';

  @override
  String get superLike => 'Super-like';

  @override
  String get superStamp => 'SUPER';

  @override
  String get tripSwipeVeto => 'Veto';

  @override
  String get tripSwipeVetoTitle => 'Use your veto?';

  @override
  String tripSwipeVetoBody(String place) {
    return '$place won\'t go on the wishlist, however many like it. You have one veto per trip.';
  }

  @override
  String tripSwipeVetoMove(String current, String place) {
    return 'Your veto is on $current. Move it to $place?';
  }

  @override
  String get tripSwipeVetoConfirm => 'Use veto';

  @override
  String tripSwipeVetoSet(String place) {
    return 'Veto on $place';
  }

  @override
  String get tripSwipeMatchTitle => 'It\'s a match!';

  @override
  String tripSwipeMatchBody(String names) {
    return '$names want to go too. It\'s on the wishlist now.';
  }

  @override
  String get tripSwipeMatchContinue => 'Keep swiping';

  @override
  String get tripSwipeDone => 'You\'ve seen every place';

  @override
  String get tripSwipeDoneBody =>
      'Matches land on the trip\'s wishlist as the others swipe.';

  @override
  String get tripSwipeDoneAloneBody =>
      'Your likes are already on the wishlist. Invite friends to decide together.';

  @override
  String get tripSwipeToWishlist => 'To the wishlist';

  @override
  String get tripSwipeNoPlaces => 'No places for this city yet.';

  @override
  String get passportTapToOpen => 'Tap to open';

  @override
  String get passportNextStamp => 'Next stamp';

  @override
  String get passportEmpty =>
      'Every city you travel to gets a stamp here once the trip begins.';

  @override
  String passportPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String passportStampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stamps',
      one: '1 stamp',
      zero: 'No stamps yet',
    );
    return '$_temp0';
  }

  @override
  String journalPhotoOf(int index, int total) {
    return 'Photo $index of $total';
  }

  @override
  String get recapTitle => 'Recap';

  @override
  String recapStatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String recapStatMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'travellers',
      one: 'traveller',
    );
    return '$_temp0';
  }

  @override
  String recapStatPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'places',
      one: 'place',
    );
    return '$_temp0';
  }

  @override
  String recapStatPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'photos',
      one: 'photo',
    );
    return '$_temp0';
  }

  @override
  String get recapTotalCosts => 'Total costs';

  @override
  String recapPerPerson(String amount) {
    return '$amount per person';
  }

  @override
  String get recapPlaces => 'Your places';

  @override
  String get recapShare => 'Share';

  @override
  String get recapShareError => 'Couldn\'t create the image.';

  @override
  String get phrasesChangeLanguage => 'Change language';

  @override
  String get phrasesLoadError => 'Couldn\'t load the phrases.';

  @override
  String get phrasesCatBasics => 'Basics';

  @override
  String get phrasesCatFood => 'Restaurant';

  @override
  String get phrasesCatShopping => 'Shopping';

  @override
  String get phrasesCatDirections => 'Getting around';

  @override
  String get phrasesCatEmergency => 'Emergency';

  @override
  String get phrasesPractice => 'Practise';

  @override
  String phrasesProgress(int known, int total) {
    return '$known of $total learned';
  }

  @override
  String phrasesNoVoice(String language) {
    return 'This device has no $language voice. You can download one in the system settings.';
  }

  @override
  String get phrasesListen => 'Listen';

  @override
  String get phrasesYourName => 'your name';

  @override
  String get phrasesMarkKnown => 'Mark as learned';

  @override
  String phrasesHowToSay(String language) {
    return 'How do you say this in $language?';
  }

  @override
  String get phrasesShowAnswer => 'Show answer';

  @override
  String get phrasesAgain => 'Again';

  @override
  String get phrasesKnowIt => 'I know it';

  @override
  String get phrasesDoneTitle => 'Well done!';

  @override
  String phrasesDoneBody(int count) {
    return 'You went through $count phrases.';
  }

  @override
  String get phrasesRestart => 'Start over';

  @override
  String get photoTranslateTitle => 'Translate a photo';

  @override
  String get photoTranslateSubtitle =>
      'Menus, labels, signs. Opens Google Translate.';

  @override
  String get photoTranslateError => 'Couldn\'t open Google Translate.';

  @override
  String get quickSwipe => 'Swipe';

  @override
  String get quickPhrases => 'Phrases';

  @override
  String wishlistShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get wishlistShowLess => 'Show less';

  @override
  String get receiptScan => 'Scan receipt';

  @override
  String get receiptScanSubtitle => 'Everyone takes what they had';

  @override
  String get receiptScanSubtitleSolo => 'Snap the receipt instead of typing it';

  @override
  String get receiptTakePhoto => 'Take photo';

  @override
  String get receiptFromLibrary => 'Choose from photos';

  @override
  String get receiptReading => 'Reading the receipt …';

  @override
  String get receiptNotReadable =>
      'No receipt found in this photo. Try a sharper photo of the whole receipt.';

  @override
  String get receiptScanError =>
      'The receipt could not be read. Try a sharper, straight photo of the whole receipt.';

  @override
  String get receiptCheckTitle => 'Check receipt';

  @override
  String get receiptForAll => 'For all';

  @override
  String get receiptForAllHint =>
      'Mark what everyone shares, like bread or tax. Everyone takes the rest themselves.';

  @override
  String get receiptAddLine => 'Add line';

  @override
  String get receiptLineNameHint => 'What?';

  @override
  String get receiptTax => 'Tax';

  @override
  String get receiptTip => 'Tip';

  @override
  String get receiptTotal => 'Total';

  @override
  String receiptMismatch(String lines, String receipt) {
    return 'The lines add up to $lines, the receipt says $receipt.';
  }

  @override
  String receiptForeignTitle(String currency, String total) {
    return 'The receipt is in $currency ($total). How much did you pay in euros?';
  }

  @override
  String get receiptEuroHint => 'Paid in euros';

  @override
  String get receiptEuroMissing => 'Enter what you paid in euros.';

  @override
  String get receiptNoLines => 'Add at least one line.';

  @override
  String get receiptYourShare => 'Your share';

  @override
  String receiptPaidByName(String name) {
    return 'Paid by $name';
  }

  @override
  String get receiptToClaim => 'Take what you had';

  @override
  String get receiptSharedByAll => 'Shared by all';

  @override
  String get receiptUnclaimedNote => 'Lines nobody takes are shared by all.';

  @override
  String receiptOpenLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines open',
      one: '1 line open',
      zero: 'All lines taken',
    );
    return '$_temp0';
  }

  @override
  String receiptTakenBy(String names) {
    return 'Taken by $names';
  }

  @override
  String get receiptNotParticipant => 'You are not part of this receipt.';

  @override
  String get overtureAttribution => 'Place data: Overture Maps Foundation';

  @override
  String get homeCityTitle => 'Home city';

  @override
  String get homeCityPickerTitle => 'Where do you live?';

  @override
  String get homeCityNotSet =>
      'Not set: tell us where you live to share local tips';

  @override
  String get homeCityClear => 'Remove home city';

  @override
  String cityTipBannerTitle(String city) {
    return 'Know a real hidden gem in $city?';
  }

  @override
  String get cityTipBannerTitleNoCity => 'Know a real hidden gem in your city?';

  @override
  String get cityTipBannerBody =>
      'Tell us a place travellers would love but rarely find.';

  @override
  String get cityTipStamp => 'Local tip';

  @override
  String get cityTipBannerAction => 'Share a tip';

  @override
  String get cityTipBannerNotNow => 'Not now';

  @override
  String cityTipSheetTitle(String city) {
    return 'Your hidden gem in $city';
  }

  @override
  String get cityTipSheetHint =>
      'We check every tip before it shows up in Out We Go.';

  @override
  String get cityTipPlaceLabel => 'Place (name or street)';

  @override
  String get cityTipNoteLabel => 'Why is it special? (optional)';

  @override
  String get cityTipSubmit => 'Send tip';

  @override
  String get cityTipThanks => 'Thanks! We\'ll take a look at your tip.';

  @override
  String get cityTipSaveError =>
      'Your tip could not be sent. Please try again.';

  @override
  String get tripCreatedTitle => 'Your trip is on!';

  @override
  String tripCreatedBody(String city) {
    return '$city is your next stop. Start by swiping places, then invite your people to plan it together.';
  }

  @override
  String get tripCreatedOpen => 'Open trip';

  @override
  String get tripJoinedTitle => 'You\'re in!';

  @override
  String get tripJoinedBody =>
      'Your people are already waiting. Swipe together and plan your trip.';

  @override
  String get suitcaseTitle => 'Your duck';

  @override
  String suitcaseLevel(int level) {
    return 'Level $level';
  }

  @override
  String get suitcaseLevel0 => 'Duckling';

  @override
  String get suitcaseLevel1 => 'Young duck';

  @override
  String get suitcaseLevel2 => 'Hiking duck';

  @override
  String get suitcaseLevel3 => 'Wanderer';

  @override
  String get suitcaseLevel4 => 'Globetrotter';

  @override
  String suitcaseMiles(int miles, int next) {
    return '$miles / $next miles';
  }

  @override
  String suitcaseMilesTotal(int miles) {
    return '$miles miles';
  }

  @override
  String suitcaseNextExtra(String extra, String missing) {
    return 'Next extra: $extra, $missing to go';
  }

  @override
  String get suitcaseAllExtras => 'All extras collected';

  @override
  String get suitcaseExtraTag => 'Luggage tag';

  @override
  String get suitcaseExtraStrap => 'Scarf';

  @override
  String get suitcaseExtraGoldWheels => 'Golden feet';

  @override
  String get suitcaseExtraGoldHandle => 'Sunglasses';

  @override
  String suitcaseTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String suitcaseCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cities',
      one: '1 city',
    );
    return '$_temp0';
  }

  @override
  String suitcaseCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries',
      one: '1 country',
    );
    return '$_temp0';
  }

  @override
  String get suitcaseHowTitle => 'How your duck grows';

  @override
  String get suitcaseEarnHeader => 'Earn miles';

  @override
  String get suitcaseEarnTrip => 'Trip planned or joined';

  @override
  String get suitcaseEarnCity => 'New city in your Stamps';

  @override
  String get suitcaseEarnCheckIn => 'Check-in on site';

  @override
  String get suitcaseEarnCountry => 'New country';

  @override
  String get suitcaseExtrasHeader => 'Extras';

  @override
  String get packingTitle => 'Packing list';

  @override
  String get packingMine => 'My stuff';

  @override
  String get packingShared => 'Shared';

  @override
  String get packingAllReady => 'Everyone is packed and ready!';

  @override
  String get packingCategoryDocuments => 'Documents';

  @override
  String get packingCategoryTech => 'Tech';

  @override
  String get packingCategoryClothes => 'Clothes';

  @override
  String get packingCategoryToiletries => 'Toiletries';

  @override
  String get packingCategoryWeather => 'Weather';

  @override
  String get packingCategoryOther => 'Other';

  @override
  String get packingCategoryOwn => 'Your own items';

  @override
  String get packingAddOwn => 'Add your own';

  @override
  String get packingAddOwnHint => 'e.g. camera';

  @override
  String get packingAdd => 'Add';

  @override
  String get packingPrivateNote =>
      'Only you see your list. The others only see how far you are.';

  @override
  String get packingSharedNote =>
      'Things only one person needs to bring. Tap “I’ll bring it” so nobody packs a second one.';

  @override
  String get packingSharedEmpty => 'Nothing on the shared list yet.';

  @override
  String get packingBring => 'I’ll bring it';

  @override
  String get packingYouBring => 'You’re bringing it';

  @override
  String get packingNobody => 'Nobody yet';

  @override
  String get packingHandBack => 'Don’t bring it after all';

  @override
  String get packingSuggestions => 'Suggestions';

  @override
  String get packingAddShared => 'Add something for everyone';

  @override
  String get packingAddSharedHint => 'e.g. speaker';

  @override
  String get packingDoneTitle => 'All packed!';

  @override
  String get packingDoneClose => 'Great';

  @override
  String get packingReminderBody =>
      'Your suitcase isn’t packed yet. Open the packing list.';

  @override
  String get packingGroup => 'Group';

  @override
  String get suitcaseEarnPacked => 'Fully packed for a trip';

  @override
  String packingYouProgress(int percent) {
    return 'You’re $percent% packed';
  }

  @override
  String packingRowSubtitle(int percent, int ready, int total) {
    return 'You: $percent% · $ready of $total ready';
  }

  @override
  String packingQty(String item, int qty) {
    return '$item ×$qty';
  }

  @override
  String packingBringer(String name) {
    return '$name brings it';
  }

  @override
  String packingDoneBody(String city) {
    return 'Your suitcase for $city is shut. Have a great trip!';
  }

  @override
  String packingDoneMiles(int miles) {
    return '+$miles miles for your suitcase';
  }

  @override
  String packingReminderTitle(String city) {
    return 'Off to $city tomorrow!';
  }

  @override
  String packingPercent(int percent) {
    return '$percent%';
  }

  @override
  String get packingItemIdCard => 'ID card / passport';

  @override
  String get packingItemHealthCard => 'Health insurance card';

  @override
  String get packingItemTickets => 'Tickets & bookings';

  @override
  String get packingItemWallet => 'Wallet & cards';

  @override
  String get packingItemPhoneCharger => 'Phone charger';

  @override
  String get packingItemPowerBank => 'Power bank';

  @override
  String get packingItemHeadphones => 'Headphones';

  @override
  String get packingItemPlugAdapter => 'Plug adapter';

  @override
  String get packingItemUnderwear => 'Underwear';

  @override
  String get packingItemSocks => 'Socks';

  @override
  String get packingItemTshirts => 'T-shirts';

  @override
  String get packingItemTrousers => 'Trousers';

  @override
  String get packingItemPajamas => 'Pyjamas';

  @override
  String get packingItemShoes => 'Comfy shoes';

  @override
  String get packingItemToothbrush => 'Toothbrush';

  @override
  String get packingItemToothpaste => 'Toothpaste';

  @override
  String get packingItemDeodorant => 'Deodorant';

  @override
  String get packingItemMedication => 'Medication';

  @override
  String get packingItemSunscreen => 'Sunscreen';

  @override
  String get packingItemSunglasses => 'Sunglasses';

  @override
  String get packingItemSwimwear => 'Swimwear';

  @override
  String get packingItemWarmJacket => 'Warm jacket';

  @override
  String get packingItemGloves => 'Gloves';

  @override
  String get packingItemBeanie => 'Beanie';

  @override
  String get packingItemRainJacket => 'Rain jacket';

  @override
  String get packingItemKeys => 'House keys';

  @override
  String get packingItemWaterBottle => 'Water bottle';

  @override
  String get packingItemSpeaker => 'Speaker';

  @override
  String get packingItemFirstAid => 'First aid kit';

  @override
  String get packingItemPowerStrip => 'Power strip';

  @override
  String get packingItemCardGame => 'Card game';

  @override
  String get packingItemHairDryer => 'Hair dryer';

  @override
  String get packingItemShampoo => 'Shampoo & shower gel';

  @override
  String get tripsPlanTrip => 'Plan a trip';

  @override
  String get tripsJoin => 'Join';

  @override
  String get tripNextSteps => 'Next steps';

  @override
  String get tripStepDates => 'Set the dates';

  @override
  String get tripStepDatesBody => 'For the countdown and day plans';

  @override
  String get tripStepInviteBody => 'Plan and swipe together';

  @override
  String get tripStepSwipe => 'Swipe places';

  @override
  String get tripStepSwipeBody => 'Matches land on the wishlist';

  @override
  String get tripStepPacking => 'Start your packing list';

  @override
  String get tripStepPackingBody => 'Your own list, only you see it';

  @override
  String get errorSaveDates => 'The dates could not be saved.';

  @override
  String get tripsDestinations => 'Popular destinations';

  @override
  String get tripsHowTitle => 'How you plan together';

  @override
  String get tripsHowSwipe => 'Swipe places';

  @override
  String get tripsHowSwipeBody =>
      'Everyone votes, matches land on the wishlist.';

  @override
  String get tripsHowDays => 'Plan the days';

  @override
  String get tripsHowDaysBody => 'Every day as a route on the map.';

  @override
  String get tripsHowCosts => 'Split costs';

  @override
  String get tripsHowCostsBody => 'Scan receipts and split them fairly.';

  @override
  String suitcaseNextLevelAt(int level, int miles) {
    return 'Level $level at $miles';
  }

  @override
  String suitcaseStillNeeded(String missing) {
    return '$missing to go';
  }

  @override
  String get profileMapTab => 'Map';

  @override
  String get travelMapEmpty =>
      'Cities you have been to light up in orange here.';

  @override
  String get placeSearchTooltip => 'Search places';

  @override
  String get placeSearchHint => 'Search places';

  @override
  String placeSearchHintCity(String city) {
    return 'Search in $city';
  }

  @override
  String placeSearchPrompt(String city) {
    return 'Find sights, restaurants and cafés in $city by name.';
  }

  @override
  String placeSearchEmpty(String query) {
    return 'Nothing found for “$query”.';
  }

  @override
  String placeSearchTop(String city) {
    return 'Top in $city';
  }

  @override
  String get placeSearchNoCity =>
      'Pick a city on Discover to search its places.';

  @override
  String get quickSearch => 'Search';

  @override
  String get placeSearchAddTooltip => 'Add to wishlist';

  @override
  String get placeSearchInTrip => 'Already on the wishlist';

  @override
  String placeSearchAdded(String place) {
    return '$place is on the wishlist';
  }

  @override
  String get tripNextTrip => 'Next trip';

  @override
  String get tripDatesOpen => 'Dates open';

  @override
  String get tripStepDone => 'Done';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get termsSubtitle =>
      'What you may post, and what happens if you don\'t';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get legalConsentLead => 'By continuing you agree to the';

  @override
  String get legalConsentAnd => 'and the';

  @override
  String get reviewTermsLead =>
      'Be fair and friendly: no insults, hate or ads. Reviews must follow the';

  @override
  String get reviewBlock => 'Hide this person\'s reviews';

  @override
  String get reviewBlockTitle => 'Hide reviews from this person?';

  @override
  String get reviewBlockBody =>
      'You won\'t see any of their reviews again. You can undo this in Settings → Blocked people.';

  @override
  String get reviewBlocked =>
      'You won\'t see reviews from this person any more.';

  @override
  String get blockedPeopleTitle => 'Blocked people';

  @override
  String get blockedPeopleSubtitle => 'People whose reviews you hid';

  @override
  String get blockedPeopleBody =>
      'You don\'t see reviews from these people. They are not told.';

  @override
  String get blockedPeopleEmpty => 'You haven\'t blocked anyone.';

  @override
  String get blockedPeopleUnblock => 'Unblock';

  @override
  String get legalConsentTail => '';

  @override
  String get reviewTermsAnd => 'and the';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get devTitle => 'Developer';

  @override
  String get devInfoSection => 'App';

  @override
  String get devBuildMode => 'Build';

  @override
  String get devPlatform => 'Platform';

  @override
  String get devLanguage => 'Language';

  @override
  String get devUserId => 'User ID';

  @override
  String get devSignedOut => 'Not signed in';

  @override
  String get devCopied => 'Copied';

  @override
  String get devOnboardingSection => 'Onboarding';

  @override
  String get devOnboardingPreview => 'Show onboarding';

  @override
  String get devOnboardingPreviewSubtitle =>
      'Plays it without changing anything';

  @override
  String get devOnboardingReset => 'Show it again on the next start';

  @override
  String get devHintsReset => 'Show tips again';

  @override
  String get devHintsResetSubtitle => 'Swipe tip and guest favourite tip';

  @override
  String get devDone => 'Done';

  @override
  String get devCelebrationsSection => 'Celebrations';

  @override
  String get devTripCreated => 'Trip created';

  @override
  String get devTripJoined => 'Joined a trip';

  @override
  String get devPackingDone => 'Packing list complete';

  @override
  String get devMatch => 'It\'s a match';

  @override
  String get devStamp => 'Passport stamp';

  @override
  String get devStampSubtitle => 'Tap the stamp to press it again';

  @override
  String get devDuckSection => 'Duck';

  @override
  String get devDuckIdle => 'Idle';

  @override
  String get devDuckWave => 'Wave';

  @override
  String get devDuckHop => 'Hop';

  @override
  String get devDuckSleep => 'Sleep';

  @override
  String get devMessagesSection => 'Messages';

  @override
  String get devSnackbar => 'Short message';

  @override
  String get devSnackbarText => 'This is how a short message looks.';

  @override
  String get devErrorMessage => 'Error message';

  @override
  String get devDialog => 'Confirmation';

  @override
  String get devDialogDestructive => 'Delete confirmation';

  @override
  String get devDialogTitle => 'Really do this?';

  @override
  String get devDialogBody => 'Only a preview, nothing happens.';

  @override
  String get devConfirm => 'Confirm';

  @override
  String get devHapticsSection => 'Haptics';

  @override
  String get devHapticLight => 'Light';

  @override
  String get devHapticMedium => 'Medium';

  @override
  String get devHapticHeavy => 'Heavy';

  @override
  String get devHapticSelection => 'Selection';

  @override
  String get devSampleCity => 'Lisbon';

  @override
  String get devSamplePlace => 'Belém Tower';

  @override
  String get devVersion => 'Version';

  @override
  String get appBrandName => 'Out We Go';

  @override
  String get launchTagline => 'Plan trips together.';

  @override
  String get devCitySceneSection => 'Animated city picture';

  @override
  String get devCitySceneDay => 'Day';

  @override
  String get devCitySceneSunset => 'Sunset';

  @override
  String get devCitySceneNight => 'Night';

  @override
  String get devCitySceneNow => 'Now';

  @override
  String get devCitySceneHint =>
      'Test for trip covers: drawn instead of a photo. Above the big card (animated), here the small list picture (still). \"Now\" uses the local time in the city.';

  @override
  String get travelFriendsTitle => 'Travel friends on the road';

  @override
  String travelFriendWhere(String place, String date) {
    return '$place · until $date';
  }

  @override
  String get travelShareTitle => 'Show your travel friends where you are?';

  @override
  String travelShareBody(String city) {
    return 'People you have travelled with see $city and when your trip ends, never your exact location. You can change this in the settings.';
  }

  @override
  String get travelShareYes => 'Show';

  @override
  String get travelShareNo => 'Not now';

  @override
  String get settingsShareTravel => 'Show travel friends where I travel';

  @override
  String get settingsShareTravelSubtitle =>
      'Destination and end of your current trip, for people you have travelled with';

  @override
  String get travelMapFriends => 'Travel friends right now';

  @override
  String get groupLocationShare => 'Share my location';

  @override
  String get groupLocationSharing => 'Sharing my location';

  @override
  String get groupLocationTitle => 'Show the group where you are?';

  @override
  String get groupLocationBody =>
      'While the app is open, the others on this trip see your position on the trip map, so you find each other again. Only your latest point is kept, and sharing stops when the trip ends.';

  @override
  String get groupLocationYes => 'Share';

  @override
  String get groupLocationDenied =>
      'Allow location access so the group can see you.';

  @override
  String get groupLocationNow => 'just now';

  @override
  String groupLocationMinutes(int minutes) {
    return '$minutes min ago';
  }

  @override
  String groupLocationHours(int hours) {
    return '$hours h ago';
  }

  @override
  String groupLocationOpen(String name) {
    return 'Directions to $name';
  }

  @override
  String get tripDashToday => 'Today';

  @override
  String tripDashDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String tripDashStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String get tripDashPacked => 'packed';

  @override
  String tripDashReady(int ready, int total) {
    return '$ready/$total ready';
  }

  @override
  String get tripDashPhrasesPick => 'Pick a language';

  @override
  String get albumAddNote => 'Note';

  @override
  String get albumSaveAll => 'Save all photos';

  @override
  String get albumSave => 'Save photo';

  @override
  String get albumPreparing => 'Getting the photos ready …';

  @override
  String albumUploadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be uploaded.',
      one: '1 photo could not be uploaded.',
    );
    return '$_temp0';
  }

  @override
  String get albumDeletePhoto => 'Delete this photo?';

  @override
  String get albumDeletePhotoBody => 'It disappears for everyone on the trip.';

  @override
  String get albumWhichDay => 'Which day are these photos from?';

  @override
  String get albumNoPhotos => 'No photos';

  @override
  String get tripStepsDoneSub => 'All steps done';

  @override
  String planAssistantStep(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get planAssistantNext => 'Next';

  @override
  String get planAssistantBack => 'Back';

  @override
  String get planAssistantBuild => 'Create plan';

  @override
  String get planAssistantSkip => 'Use defaults';

  @override
  String get planQPace => 'How much per day?';

  @override
  String get planPaceRelaxed => 'Relaxed';

  @override
  String get planPaceRelaxedBody => '2–3 places, lots of time at each';

  @override
  String get planPaceBalanced => 'Balanced';

  @override
  String get planPaceBalancedBody => '3–4 places a day';

  @override
  String get planPacePacked => 'See a lot';

  @override
  String get planPacePackedBody => '5–6 places, shorter at each';

  @override
  String get planQStart => 'When does the day start?';

  @override
  String get planStartEarly => 'Early';

  @override
  String get planStartEarlyBody => 'From 9:00';

  @override
  String get planStartNormal => 'Normal';

  @override
  String get planStartNormalBody => 'From 10:00';

  @override
  String get planStartLate => 'Sleep in';

  @override
  String get planStartLateBody => 'From 11:30';

  @override
  String get planQEdgeDays => 'Arrival and departure day?';

  @override
  String get planEdgeFull => 'Full days';

  @override
  String get planEdgeFullBody =>
      'Full programme from the first to the last day';

  @override
  String get planEdgeHalf => 'Half days';

  @override
  String get planEdgeHalfBody => 'Fewer places on the first and the last day';

  @override
  String get planQLunch => 'Plan lunch?';

  @override
  String get planLunchYes => 'Yes';

  @override
  String get planLunchYesBody =>
      'A restaurant or café from the wishlist at midday, on the way';

  @override
  String get planLunchNo => 'No';

  @override
  String get planLunchNoBody => 'Food stays spontaneous';

  @override
  String get planTipTitle => 'Tip';

  @override
  String get planTipDismiss => 'Hide tip';

  @override
  String get planTipApplied => 'Plan updated';

  @override
  String get planTipUndo => 'Undo';

  @override
  String planTipClosed(String place, String weekday) {
    return '$place is closed on $weekday.';
  }

  @override
  String planTipMoveTo(String day) {
    return 'Move to $day';
  }

  @override
  String planTipFull(int count, String distance) {
    return 'Quite a lot: $count places, $distance on foot.';
  }

  @override
  String planTipMoveOne(String place, String day) {
    return 'Move $place to $day';
  }

  @override
  String planTipUnbalanced(int count, String day, int otherCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count places here',
      one: 'Only 1 place here',
      zero: 'Nothing planned here',
    );
    return '$_temp0, $day has $otherCount.';
  }

  @override
  String planTipBalance(String place) {
    return 'Take $place over';
  }

  @override
  String planTipLongWalk(String from, String to, int minutes) {
    return 'From $from to $to is $minutes min on foot.';
  }

  @override
  String get planTipReorder => 'Shorter order';

  @override
  String planTipQuiet(String place, int minutes) {
    return 'A quiet day. $place is $minutes min away and not planned yet.';
  }

  @override
  String planTipQuietEmpty(String place) {
    return 'Nothing planned yet. $place from the wishlist would fit.';
  }

  @override
  String get planTipAdd => 'Add';

  @override
  String get planTipQuietSearch =>
      'A quiet day with one place. There is room for more nearby.';

  @override
  String get planTipSearch => 'Find places';

  @override
  String planTipUnplanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ideas from the wishlist are',
      one: '1 idea from the wishlist is',
    );
    return '$_temp0 not in the plan yet.';
  }

  @override
  String get planTipPlanIn => 'Add to plan';

  @override
  String get planAssistantEdit => 'Plan settings';

  @override
  String tripDayStops(int stops) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
      zero: 'No stops',
    );
    return '$_temp0';
  }

  @override
  String get onb2WelcomeTitle => 'Plan the trip. Not the group chat.';

  @override
  String get onb2WelcomeLine1 => 'Swipe places together.';

  @override
  String get onb2WelcomeLine2 => 'Turn favourites into a day plan.';

  @override
  String get onb2WelcomeLine3 => 'Split costs without maths.';

  @override
  String get onb2LetsGo => 'Let\'s go';

  @override
  String get onb2HaveInvite => 'I have an invite code or account';

  @override
  String get onb2Skip => 'Skip';

  @override
  String onb2StepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onb2CityTitle => 'Where to first?';

  @override
  String get onb2CitySubtitle =>
      'We\'ll open the app there. Change it anytime.';

  @override
  String get onb2CitySearchHint => 'Search a city';

  @override
  String get onb2CityNotSure => 'Not sure yet';

  @override
  String get onb2CityNotSureSub => 'Explore nearby or pick later';

  @override
  String get onb2CityNoMatches => 'No matching city in our starter list';

  @override
  String get onb2CardHeader => 'FIRST PAGE';

  @override
  String get onb2CardFallbackCity => 'Your first stop';

  @override
  String get onb2CardStampCaption => 'Yours once you get there.';

  @override
  String onb2CommitTitleCity(String city) {
    return 'Ready to explore $city?';
  }

  @override
  String get onb2CommitTitleGeneric => 'Ready to start exploring?';

  @override
  String get onb2HoldHintIdle => 'Press and hold';

  @override
  String get onb2HoldHintActive => 'Keep holding';

  @override
  String get onb2HoldHintRetry => 'Hold a little longer, or tap the link below';

  @override
  String onb2TapFallbackCity(String city) {
    return 'Or tap to explore $city';
  }

  @override
  String get onb2TapFallbackGeneric => 'Or tap to start exploring';

  @override
  String onb2HoldSemanticsCity(String city) {
    return 'Explore $city';
  }

  @override
  String get onb2HoldSemanticsGeneric => 'Start exploring';

  @override
  String onb2StampPageTitleCity(String city) {
    return 'Your $city stamp is waiting';
  }

  @override
  String get onb2StampPageTitleGeneric => 'Your first stamp is waiting';

  @override
  String onb2StampPageBodyCity(String city) {
    return 'Plan a trip to $city and check in when you\'re there: the stamp then lands on your profile.';
  }

  @override
  String get onb2StampPageBodyGeneric =>
      'Plan a trip and check in when you\'re there: every city you visit adds a stamp to your profile.';

  @override
  String get onb2StampLabelFallback => 'FIRST STOP';

  @override
  String get onb2InviteSheetTitle => 'Join a trip or sign in';

  @override
  String get onb2InviteSheetSubtitle =>
      'Got a code from a friend? Enter it and we\'ll take you to their trip once you\'re signed in.';

  @override
  String get onb2InviteContinue => 'Continue with code';

  @override
  String get onb2InviteOr => 'or';

  @override
  String get onb2InviteCodeInvalid => 'Invite codes have 6 letters or numbers.';

  @override
  String get onb2InvitePreviewNote =>
      'Preview: nothing was saved and no trip was joined.';

  @override
  String profileSince(String date) {
    return 'Traveling since $date';
  }

  @override
  String get profileCollection => 'Your collection';

  @override
  String profileFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved places',
      one: '1 saved place',
      zero: 'No saved places yet',
    );
    return '$_temp0';
  }

  @override
  String get profileMapSubtitle => 'Where you\'ve been';
}
