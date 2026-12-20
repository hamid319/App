// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get authHidePassword => 'Passwort ausblenden';

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get guestFavoritesNote =>
      'Deine Favoriten aus dem Gastmodus bleiben dir erhalten.';

  @override
  String get gateProfileSubtitle =>
      'Deine Lieblingsorte, deine Reisen und deine Freunde. Alles an einem Ort.';

  @override
  String get dayPlanMoveTo => 'Auf anderen Tag verschieben';

  @override
  String get dayPlanRemove => 'Aus dem Plan entfernen';

  @override
  String get dayPlanAddStop => 'Ort hinzufügen';

  @override
  String get dayPlanAddNone =>
      'Alle Orte der Wunschliste sind schon eingeplant.';

  @override
  String get dayPlanSwapDay => 'Mit anderem Tag tauschen';

  @override
  String get dayPlanPickDay => 'Welcher Tag?';

  @override
  String dayPlanMoved(String day) {
    return 'Auf $day verschoben.';
  }

  @override
  String dayPlanSwapped(String day) {
    return 'Mit $day getauscht.';
  }

  @override
  String get dayPlanDrag => 'Ziehen zum Sortieren';

  @override
  String get dayPlanReplan => 'Neu planen';

  @override
  String get dayPlanReplanTitle => 'Neu planen?';

  @override
  String get dayPlanReplanBody =>
      'Der Plan wird neu aus der Wunschliste erstellt. Deine Änderungen an den Tagen gehen verloren.';

  @override
  String get pushSettingTitle => 'Benachrichtigungen';

  @override
  String get pushSettingSubtitle => 'Matches, Mitglieder, Kosten, Album';

  @override
  String checkInReminderTitle(String city) {
    return 'Angekommen in $city?';
  }

  @override
  String get checkInReminderBody =>
      'Öffne Out We Go und hol dir deinen Stempel.';

  @override
  String get checkInTitle => 'Stempel holen';

  @override
  String checkInSubtitle(String city) {
    return 'In $city? Check vor Ort ein';
  }

  @override
  String get checkInStamped => 'Gestempelt';

  @override
  String get checkInOpenPass => 'In deinem Stempelheft ansehen';

  @override
  String checkInDone(String city) {
    return 'Gestempelt! $city ist jetzt in deinem Stempelheft.';
  }

  @override
  String checkInTooFar(int km, String city) {
    return 'Du bist noch $km km von $city entfernt. Check ein, sobald du da bist.';
  }

  @override
  String get checkInNoLocation =>
      'Für den Stempel brauchen wir deinen Standort. Erlaube ihn in den Einstellungen.';

  @override
  String get passportStampPending => 'Vor Ort einchecken';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get tryAgain => 'Nochmal versuchen';

  @override
  String get reload => 'Neu laden';

  @override
  String get back => 'Zurück';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get leave => 'Verlassen';

  @override
  String get join => 'Beitreten';

  @override
  String get create => 'Erstellen';

  @override
  String get end => 'Beenden';

  @override
  String get clear => 'Löschen';

  @override
  String get navDiscover => 'Entdecken';

  @override
  String get navGroups => 'Gruppen';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingGetStarted => 'Los geht\'s';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get gateGroupSwipeTitle =>
      'Erstelle ein Konto, um gemeinsam mit einer Gruppe zu swipen';

  @override
  String get gateGroupsTitle =>
      'Erstelle ein Konto, um eine Gruppe zu erstellen oder beizutreten';

  @override
  String get gateJoinGroupTitle =>
      'Erstelle ein Konto, um dieser Gruppe beizutreten';

  @override
  String get gateGroupMatchesTitle =>
      'Erstelle ein Konto, um eure Gruppen-Matches zu sehen';

  @override
  String get gateProfileTitle => 'Mach Out We Go zu deinem.';

  @override
  String get gateFavoritesTitle =>
      'Erstelle ein Konto, um deine Favoriten zu behalten';

  @override
  String get gateBody =>
      'Das dauert nur eine Minute, und die Orte, die du als Gast gemocht hast, nimmst du mit.';

  @override
  String get gateCreateAccount => 'Konto erstellen';

  @override
  String get gatePerkFavorites => 'Deine Favoriten';

  @override
  String get gatePerkFavoritesBody => 'Überall dabei, auf jedem Gerät';

  @override
  String get gatePerkGroups => 'Gemeinsam planen';

  @override
  String get gatePerkGroupsBody => 'Reisen mit Freunden organisieren';

  @override
  String get gatePerkStamps => 'Erinnerungen sammeln';

  @override
  String get gatePerkStampsBody => 'Entdecke Städte und sammle Stempel';

  @override
  String get gateHaveAccount => 'Ich habe schon ein Konto';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get registerTitle => 'Registrieren';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get nameLabel => 'Name / Benutzername';

  @override
  String get nameHint => 'Wie sollen andere dich nennen?';

  @override
  String get emailRequired => 'Bitte gib deine E-Mail-Adresse ein';

  @override
  String get emailInvalid => 'Bitte gib eine gültige E-Mail-Adresse ein';

  @override
  String get passwordRequired => 'Bitte gib dein Passwort ein';

  @override
  String get passwordTooShort =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get nameRequired => 'Bitte gib einen Namen ein';

  @override
  String get nameTooShort => 'Der Name muss mindestens 2 Zeichen lang sein';

  @override
  String get loginButton => 'Anmelden';

  @override
  String get registerButton => 'Konto erstellen';

  @override
  String get noAccountRegister => 'Noch kein Konto? Registrieren';

  @override
  String get haveAccountLogin => 'Schon dabei? Anmelden';

  @override
  String get continueAsGuest => 'Ohne Konto weiter';

  @override
  String get authUserNotFound => 'Zu dieser E-Mail gibt es kein Konto';

  @override
  String get authWrongPassword => 'Falsches Passwort';

  @override
  String get authInvalidEmail => 'Ungültige E-Mail-Adresse';

  @override
  String get authUserDisabled => 'Dieses Konto wurde deaktiviert';

  @override
  String get authTooManyRequests =>
      'Zu viele Versuche. Bitte versuch es später noch einmal.';

  @override
  String get authNetwork =>
      'Netzwerkfehler. Bitte prüf deine Internetverbindung.';

  @override
  String get authInvalidCredential => 'E-Mail oder Passwort ist falsch';

  @override
  String get loginFailed =>
      'Anmeldung fehlgeschlagen. Bitte versuch es noch einmal.';

  @override
  String continueWithProvider(String provider) {
    return 'Weiter mit $provider';
  }

  @override
  String get orDivider => 'oder mit E-Mail';

  @override
  String get authAccountExistsOtherMethod =>
      'Für diese E-Mail gibt es schon ein Out-We-Go-Konto. Melde dich mit E-Mail und Passwort an.';

  @override
  String get linkAccountTitle => 'Du hast schon ein Konto';

  @override
  String linkAccountBody(String email, String provider) {
    return 'Zu $email gibt es schon ein Out-We-Go-Konto mit Passwort. Gib es einmal ein, um $provider zu verbinden. Danach kannst du dich auf beiden Wegen anmelden.';
  }

  @override
  String linkAccountButton(String provider) {
    return '$provider verbinden';
  }

  @override
  String get signupFailed =>
      'Registrierung fehlgeschlagen. Bitte versuch es noch einmal.';

  @override
  String get errorGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuch es noch einmal.';

  @override
  String get errorPermissionDenied => 'Dafür fehlt dir die Berechtigung.';

  @override
  String get errorNoConnection =>
      'Keine Verbindung. Bitte prüf dein Internet und versuch es noch einmal.';

  @override
  String get errorNotFound => 'Das gibt es nicht mehr.';

  @override
  String get errorEmailInUse =>
      'Zu dieser E-Mail gibt es schon ein Konto. Bitte melde dich an.';

  @override
  String get errorWeakPassword => 'Bitte wähle ein sichereres Passwort.';

  @override
  String get errorGroupNotFound => 'Gruppe nicht gefunden.';

  @override
  String get errorInvalidInviteCode => 'Ungültiger Einladungscode.';

  @override
  String get errorJoiningDisabled =>
      'Dieser Gruppe kann gerade niemand beitreten.';

  @override
  String get errorAdminOnlyStart => 'Nur der Admin kann die Session starten.';

  @override
  String get errorAdminOnlyEnd => 'Nur der Admin kann die Session beenden.';

  @override
  String get errorAdminOnlyReorder =>
      'Nur der Admin kann die Liste umsortieren.';

  @override
  String get errorNoPlacesForDestination =>
      'Für dieses Ziel wurden keine Orte gefunden.';

  @override
  String get errorGroupLocationRequired =>
      'Lege einen Ort für die Gruppe fest, bevor du eine Session startest.';

  @override
  String get errorSessionNotFound => 'Diese Session gibt es nicht mehr.';

  @override
  String get errorNotLoggedIn =>
      'Bitte melde dich an und versuch es noch einmal.';

  @override
  String get errorLoadPlaces => 'Orte konnten nicht geladen werden.';

  @override
  String get errorLoadFavorites =>
      'Deine Favoriten konnten nicht geladen werden.';

  @override
  String get errorLoadPlace => 'Dieser Ort konnte nicht geladen werden.';

  @override
  String get errorOpenMaps => 'Die Karten-App konnte nicht geöffnet werden.';

  @override
  String get errorLoadProfile => 'Dein Profil konnte nicht geladen werden.';

  @override
  String get errorUpdateProfile =>
      'Dein Profil konnte nicht gespeichert werden.';

  @override
  String get errorLoadAccount => 'Dein Konto konnte nicht geladen werden.';

  @override
  String get errorLoadGroups => 'Deine Gruppen konnten nicht geladen werden.';

  @override
  String get errorCreateGroup => 'Die Gruppe konnte nicht erstellt werden.';

  @override
  String get errorStartSession => 'Die Session konnte nicht gestartet werden.';

  @override
  String get errorJoinGroup => 'Du konntest der Gruppe nicht beitreten.';

  @override
  String get errorDeleteGroup => 'Die Gruppe konnte nicht gelöscht werden.';

  @override
  String get errorLoadSessions =>
      'Frühere Sessions konnten nicht geladen werden.';

  @override
  String get errorLoadResults => 'Ergebnisse konnten nicht geladen werden.';

  @override
  String get discoverTitle => 'Orte entdecken';

  @override
  String get errorLoadingPlacesTitle => 'Fehler beim Laden der Orte';

  @override
  String get noMorePlacesTitle => 'Keine weiteren Orte!';

  @override
  String get seenAllPlaces => 'Du hast alle Orte gesehen';

  @override
  String get guestLikeHint =>
      'Gespeichert! Erstelle ein Konto, damit deine Favoriten erhalten bleiben.';

  @override
  String get signUp => 'Registrieren';

  @override
  String get addedToFavorites => 'Zu Favoriten hinzugefügt!';

  @override
  String get skip => 'Überspringen';

  @override
  String get like => 'Gefällt mir';

  @override
  String get likeStamp => 'LIKE';

  @override
  String get nopeStamp => 'NOPE';

  @override
  String get favoritesTitle => 'Deine Favoriten';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get clearFavoritesMenu => 'Favoriten & Swipe-Verlauf löschen';

  @override
  String get removeFromFavoritesTooltip => 'Aus Favoriten entfernen';

  @override
  String placeRemovedFromFavorites(String name) {
    return '$name aus Favoriten entfernt';
  }

  @override
  String placeAddedToFavorites(String name) {
    return '$name zu Favoriten hinzugefügt!';
  }

  @override
  String get clearEverythingTitle => 'Alles löschen?';

  @override
  String get clearEverythingBody =>
      'Damit werden alle Favoriten und dein Swipe-Verlauf gelöscht. Orte, die du schon geswipt hast, tauchen wieder auf. Das lässt sich nicht rückgängig machen.';

  @override
  String get clearedSnack => 'Favoriten und Swipe-Verlauf gelöscht';

  @override
  String get noFavoritesTitle => 'Noch keine Favoriten';

  @override
  String get noFavoritesBody =>
      'Fang an zu swipen, um Orte zu deinen Favoriten hinzuzufügen!';

  @override
  String get endSessionTitle => 'Session beenden?';

  @override
  String get endSessionBody =>
      'Damit endet die Session für alle Teilnehmenden.';

  @override
  String get endSession => 'Session beenden';

  @override
  String get timeIsUp => 'Die Zeit ist um!';

  @override
  String get waitingForSessionEnd => 'Warte auf das Ende der Session...';

  @override
  String get viewedAllPlaces => 'Du hast alle Orte angesehen';

  @override
  String get liked => 'Gemocht';

  @override
  String get skipped => 'Übersprungen';

  @override
  String get placeFallbackTitle => 'Ort';

  @override
  String get placeNotFound => 'Ort nicht gefunden';

  @override
  String get tags => 'Tags';

  @override
  String get coordinates => 'Koordinaten';

  @override
  String get openInMaps => 'In Karten öffnen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get groupResultsTitle => 'Gruppen-Ergebnisse';

  @override
  String get failedToLoadGroup => 'Gruppe konnte nicht geladen werden';

  @override
  String get noGroupTitle => 'Keine Gruppe';

  @override
  String get noGroupMessage =>
      'Erstelle zuerst eine Gruppe oder tritt einer bei';

  @override
  String get noCompletedSessionsTitle => 'Keine abgeschlossenen Sessions';

  @override
  String get noCompletedSessionsBody =>
      'Schließt eine Session ab, um hier Ergebnisse zu sehen.';

  @override
  String get noQualifiedPlacesTitle => 'Keine passenden Orte';

  @override
  String get noQualifiedPlacesBody =>
      'Orte erscheinen hier, sobald sie genug Likes haben.';

  @override
  String get sessionInProgress => 'läuft';

  @override
  String get groupDetailsTitle => 'Gruppendetails';

  @override
  String get groupsTitle => 'Gruppen';

  @override
  String get notLoggedIn => 'Nicht angemeldet';

  @override
  String get loginToUseGroups => 'Bitte melde dich an, um Gruppen zu nutzen';

  @override
  String get groupNotFound => 'Gruppe nicht gefunden';

  @override
  String get newGroupButton => 'Neu';

  @override
  String get statusLive => 'Live';

  @override
  String get statusDone => 'Fertig';

  @override
  String get statusStart => 'Starten';

  @override
  String get statusIdle => 'Wartet';

  @override
  String get unnamedGroup => 'Unbenannte Gruppe';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '1 Mitglied',
    );
    return '$_temp0';
  }

  @override
  String get noGroupsTitle => 'Noch keine Gruppen';

  @override
  String get noGroupsBody =>
      'Erstelle eine neue Gruppe oder tritt einer bestehenden bei';

  @override
  String get createNewGroup => 'Neue Gruppe erstellen';

  @override
  String get groupNameLabel => 'Gruppenname';

  @override
  String get groupNameHint => 'Gruppennamen eingeben';

  @override
  String get countryLabel => 'Land';

  @override
  String get cityLabel => 'Stadt';

  @override
  String groupLocation(String city, String country) {
    return 'Ort: $city, $country';
  }

  @override
  String inviteCode(String code) {
    return 'Einladungscode: $code';
  }

  @override
  String get inviteCodeCopied => 'Einladungscode kopiert';

  @override
  String get joiningDisabled => 'Beitreten nicht möglich (Session läuft)';

  @override
  String get waitingForAdmin =>
      'Warte darauf, dass der Admin eine Session startet.';

  @override
  String get adminControls => 'Admin-Einstellungen';

  @override
  String get limitType => 'Limit: ';

  @override
  String get limitSwipes => 'Swipes';

  @override
  String get limitTime => 'Zeit (Min.)';

  @override
  String get timeLimitLabel => 'Zeitlimit: ';

  @override
  String get swipeLimitLabel => 'Swipe-Limit: ';

  @override
  String get minutesSuffix => 'Min.';

  @override
  String get startSession => 'Session starten';

  @override
  String get endSessionEarly => 'Session vorzeitig beenden';

  @override
  String membersHeader(int count) {
    return 'Mitglieder ($count)';
  }

  @override
  String memberFallback(int number) {
    return 'Mitglied $number';
  }

  @override
  String memberYou(String name) {
    return '$name (du)';
  }

  @override
  String get admin => 'Admin';

  @override
  String get continueSwiping => 'Weiter swipen';

  @override
  String get viewMatches => 'Matches ansehen';

  @override
  String get leaveGroup => 'Gruppe verlassen';

  @override
  String get enterNameAndLocation =>
      'Bitte gib einen Namen ein und wähle einen Ort';

  @override
  String get groupCreated => 'Gruppe erstellt!';

  @override
  String get timeLimitRange =>
      'Das Zeitlimit muss zwischen 1 und 120 Minuten liegen';

  @override
  String get swipeLimitRange =>
      'Das Swipe-Limit muss zwischen 1 und 100 liegen';

  @override
  String get sessionStarted => 'Session gestartet!';

  @override
  String get joinGroupViaInvite => 'Per Einladung beitreten';

  @override
  String get inviteCodeFieldLabel => 'Einladungscode (6 Zeichen)';

  @override
  String get enterInviteCode => 'Bitte gib einen Einladungscode ein';

  @override
  String get joinedGroup => 'Du bist der Gruppe beigetreten!';

  @override
  String get leaveGroupTitle => 'Gruppe verlassen?';

  @override
  String get leaveGroupBody => 'Willst du diese Gruppe wirklich verlassen?';

  @override
  String get leftGroup => 'Gruppe verlassen';

  @override
  String get deleteGroupTitle => 'Gruppe löschen';

  @override
  String deleteGroupBody(String name) {
    return 'Willst du „$name“ wirklich löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get joinedViaLink => 'Per Link der Gruppe beigetreten!';

  @override
  String get joiningGroup => 'Trete Gruppe bei...';

  @override
  String get profileTitle => 'Profil';

  @override
  String get loginToViewProfile =>
      'Bitte melde dich an, um dein Profil zu sehen';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get accountInfo => 'Kontoinformationen';

  @override
  String get noEmail => 'Keine E-Mail hinterlegt';

  @override
  String get displayNameLabel => 'Anzeigename';

  @override
  String get profileUpdated => 'Profil gespeichert!';

  @override
  String get userFallbackName => 'Nutzer';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAppSection => 'Allgemein';

  @override
  String get settingsAccountSection => 'Konto';

  @override
  String get settingsLegalSection => 'Rechtliches';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get privacySubtitle => 'Wie deine Daten genutzt werden';

  @override
  String get security => 'Sicherheit';

  @override
  String get securitySubtitle => 'Wie dein Konto geschützt ist';

  @override
  String get logout => 'Abmelden';

  @override
  String get logoutSubtitle => 'Auf diesem Gerät abmelden';

  @override
  String get logoutConfirm => 'Willst du dich wirklich abmelden?';

  @override
  String get privacyWhatWeStore => 'Was wir verarbeiten';

  @override
  String get privacyItemLocation =>
      '• Standort nur mit deiner Erlaubnis, für Orte in der Nähe, den Check-in im Stempelheft und, wenn du es einschaltest, für deine Reisegruppe. Gespeichert wird dann nur dein letzter Punkt, solange die Reise läuft.';

  @override
  String get privacyWhereStored => 'Wo die Daten liegen';

  @override
  String get privacyWhereStoredBody =>
      'Deine Daten liegen bei Google Firebase, die Datenbank in Frankfurt am Main. Karten kommen von Mapbox, Ortsfotos über Cloudflare. Ortsdaten stammen aus OpenStreetMap, Wikidata, Wikimedia Commons und Overture Maps. Wir verkaufen keine Daten und nutzen kein Werbe-Tracking.';

  @override
  String get privacyRights => 'Deine Rechte';

  @override
  String get privacyRightsBody =>
      'Du kannst Auskunft, Berichtigung, Löschung und Einschränkung verlangen und Einwilligungen jederzeit widerrufen. Dein Konto löschst du selbst unter Einstellungen → Konto löschen.';

  @override
  String get privacyItemAccount =>
      '• Konto: E-Mail-Adresse, Anzeigename, Profilbild und optional dein PayPal.Me-Name. Mitreisende sehen Name, Bild und PayPal.Me-Namen, nie deine E-Mail.';

  @override
  String get privacyItemTrips =>
      '• Reisen: Mitglieder, Swipes, Wunschliste, Tagespläne, Kosten, Packliste und das Fotoalbum, sichtbar für die Mitglieder der Reise.';

  @override
  String get privacyItemReceipts =>
      '• Belegfotos werden direkt auf deinem Gerät ausgelesen und nicht hochgeladen. Wir speichern nur die erkannten Positionen.';

  @override
  String get privacyItemDiagnostics =>
      '• Absturzberichte über Firebase Crashlytics (90 Tage) und ein Push-Token, wenn du Benachrichtigungen erlaubst.';

  @override
  String get privacyFullPolicy => 'Vollständige Datenschutzerklärung';

  @override
  String get securityHeader => 'Wie dein Konto geschützt ist';

  @override
  String get securityItemAuth => '✓ Anmeldung über Firebase Authentication';

  @override
  String get securityItemHttps =>
      '✓ Alle Daten werden verschlüsselt übertragen (HTTPS)';

  @override
  String get securityTips => 'Tipps';

  @override
  String get securityTipPassword =>
      '• Nutze ein starkes, einzigartiges Passwort';

  @override
  String get securityTipLogout => '• Melde dich auf fremden Geräten ab';

  @override
  String get securityTipUpdate => '• Halte die App aktuell';

  @override
  String get securityComingSoon =>
      'Passwort ändern und Zwei-Faktor-Authentifizierung kommen in einer späteren Version.';

  @override
  String get createAccountToManage =>
      'Erstelle ein Konto, um dein Profil zu verwalten und dich auf anderen Geräten anzumelden.';

  @override
  String get tagTouristAttraction => 'Sehenswürdigkeit';

  @override
  String get tagMuseum => 'Museum';

  @override
  String get tagArtGallery => 'Galerie';

  @override
  String get tagArt => 'Kunst';

  @override
  String get tagCulture => 'Kultur';

  @override
  String get tagHistoricalLandmark => 'Historischer Ort';

  @override
  String get tagCulturalLandmark => 'Wahrzeichen';

  @override
  String get tagLandmark => 'Wahrzeichen';

  @override
  String get tagHistory => 'Geschichte';

  @override
  String get tagChurch => 'Gotteshaus';

  @override
  String get tagPark => 'Park';

  @override
  String get tagGarden => 'Garten';

  @override
  String get tagMonument => 'Denkmal';

  @override
  String get tagNationalPark => 'Nationalpark';

  @override
  String get tagObservationDeck => 'Aussichtsplattform';

  @override
  String get tagTheater => 'Theater';

  @override
  String get tagPlayground => 'Spielplatz';

  @override
  String get tagShoppingMall => 'Einkaufszentrum';

  @override
  String get tagNature => 'Natur';

  @override
  String get tagNaturalFeature => 'Naturspot';

  @override
  String get tagOutdoors => 'Draußen';

  @override
  String get tagBeach => 'Strand';

  @override
  String get tagViewpoint => 'Aussichtspunkt';

  @override
  String get tagHiking => 'Wandern';

  @override
  String get tagFamily => 'Familie';

  @override
  String get tagScience => 'Wissenschaft';

  @override
  String get tagZoo => 'Zoo';

  @override
  String get tagAquarium => 'Aquarium';

  @override
  String get tagAmusementPark => 'Freizeitpark';

  @override
  String get tagShopping => 'Shopping';

  @override
  String get tagMarket => 'Markt';

  @override
  String get tagNightlife => 'Nachtleben';

  @override
  String get tagMusic => 'Musik';

  @override
  String get tagArchitecture => 'Architektur';

  @override
  String get tagPhotoSpot => 'Fotospot';

  @override
  String get undo => 'Letzten Swipe rückgängig machen';

  @override
  String get details => 'Details';

  @override
  String get undone => 'Zurückgeholt';

  @override
  String get appearanceTitle => 'Darstellung';

  @override
  String get appearanceSystem => 'Wie System';

  @override
  String get appearanceLight => 'Hell';

  @override
  String get appearanceDark => 'Dunkel';

  @override
  String get navFavorites => 'Favoriten';

  @override
  String get sessionLive => 'Session läuft';

  @override
  String sessionTimeLeft(int minutes) {
    return 'noch $minutes Min.';
  }

  @override
  String get yourProgress => 'dein Fortschritt';

  @override
  String get memberDone => 'fertig';

  @override
  String get whoIsSwiping => 'Wer swipt noch?';

  @override
  String get matchTitle => 'Ihr seid euch einig!';

  @override
  String matchBody(String place) {
    return '$place steht auf eurer Liste.';
  }

  @override
  String matchVotes(int likes, int total) {
    return '$likes von $total Likes';
  }

  @override
  String get matchSeeResults => 'Alle Ergebnisse ansehen';

  @override
  String get matchOpenPlace => 'Ort ansehen';

  @override
  String get onboarding1Lead => 'Plant zusammen,';

  @override
  String get onboarding1Accent => 'ohne endlose Chats.';

  @override
  String get onboarding1Body =>
      'Sammelt Ideen, stimmt ab und seht sofort, was allen gefällt.';

  @override
  String get onboarding2Lead => 'Aus Ideen wird';

  @override
  String get onboarding2Accent => 'ein Tagesplan.';

  @override
  String get onboarding2Body =>
      'Out We Go ordnet eure Lieblingsorte zu kurzen Wegen auf der Karte, Tag für Tag.';

  @override
  String get onboarding3Lead => 'Kosten teilen,';

  @override
  String get onboarding3Accent => 'ohne Rechnen.';

  @override
  String get onboarding3Body =>
      'Tragt ein, wer was bezahlt hat. Out We Go zeigt, wer wem wie viel schuldet.';

  @override
  String get onboardingGuest => 'Erst mal als Gast umsehen';

  @override
  String filterAll(int count) {
    return 'Alle · $count';
  }

  @override
  String profileStats(int favorites, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      favorites,
      locale: localeName,
      other: '$favorites Favoriten',
      one: '1 Favorit',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups Reisen',
      one: '1 Reise',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get guestName => 'Gast';

  @override
  String get guestSubtitle => 'Nicht angemeldet';

  @override
  String get loginHeadline => 'Willkommen zurück!';

  @override
  String get loginSubtitle => 'Deine Lieblingsorte warten auf dich.';

  @override
  String get registerHeadline => 'Dein Abenteuer beginnt.';

  @override
  String get registerSubtitle => 'Speichere Orte und plane gemeinsam.';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get nearby => 'In der Nähe';

  @override
  String get locationTitle => 'Wohin geht\'s?';

  @override
  String get currentLocation => 'Aktueller Standort';

  @override
  String get currentLocationSubtitle => 'Orte in deiner Umgebung';

  @override
  String get searchCity => 'Stadt suchen';

  @override
  String get popularDestinations => 'Beliebte Ziele';

  @override
  String get noCityFound => 'Keine passende Stadt';

  @override
  String get filtersTitle => 'Filter';

  @override
  String get interestsTitle => 'Interessen';

  @override
  String get interestAll => 'Alles';

  @override
  String get interestsHint => 'Zeigt Orte, die zu mindestens einem passen.';

  @override
  String get radiusTitle => 'Umkreis';

  @override
  String radiusKm(int km) {
    return '$km km';
  }

  @override
  String get applyFilters => 'Orte anzeigen';

  @override
  String get resetFilters => 'Zurücksetzen';

  @override
  String get interestCulture => 'Kultur & Museen';

  @override
  String get interestNature => 'Natur & Parks';

  @override
  String get interestHistory => 'Sehenswürdigkeiten & Geschichte';

  @override
  String get interestBeach => 'Strände';

  @override
  String get interestViews => 'Aussichtspunkte';

  @override
  String get interestFamily => 'Familie';

  @override
  String get interestNightlife => 'Nachtleben';

  @override
  String get interestShopping => 'Shopping';

  @override
  String get emptyNoPlacesTitle => 'Hier gibt es noch keine Orte';

  @override
  String emptyNoPlacesBody(String place) {
    return 'Für $place haben wir noch keine Orte. Probier ein anderes Ziel.';
  }

  @override
  String get emptyFilteredTitle => 'Nichts passt zu deinen Filtern';

  @override
  String get emptyFilteredBody =>
      'Probier andere Interessen oder einen größeren Umkreis.';

  @override
  String get changePlace => 'Ort ändern';

  @override
  String get locationNeededTitle => 'Wo bist du gerade?';

  @override
  String get locationNeededDenied =>
      'Du hast deinen Standort nicht freigegeben. Wähl eine Stadt, um dort Orte zu sehen, oder gib den Standort frei.';

  @override
  String get locationNeededServicesOff =>
      'Die Ortungsdienste sind auf diesem Gerät aus. Wähl eine Stadt oder schalte sie ein.';

  @override
  String get locationNeededNoFix =>
      'Wir konnten deinen Standort gerade nicht finden. Wähl eine Stadt oder versuch es noch einmal.';

  @override
  String get locationPickCity => 'Stadt wählen';

  @override
  String get locationAllow => 'Standort freigeben';

  @override
  String get locationTurnOn => 'Ortungsdienste einschalten';

  @override
  String get inviteCodeTitle => 'Einladungscode';

  @override
  String get promptBestTime => 'Am besten';

  @override
  String get promptInsiderTip => 'Insider-Tipp';

  @override
  String get promptDontMiss => 'Nicht verpassen';

  @override
  String get promptGoodFor => 'Ideal für';

  @override
  String get promptFunFact => 'Schon gewusst?';

  @override
  String photoCreditShort(String author) {
    return 'Foto: $author';
  }

  @override
  String get photoCreditsTitle => 'Bildnachweise';

  @override
  String get photoCreditsHint =>
      'Die Fotos gehören ihren Urhebern und werden zu den genannten Bedingungen gezeigt.';

  @override
  String get photoCreditUnknownAuthor => 'Unbekannter Urheber';

  @override
  String get photoCreditGoogle => 'Google Maps';

  @override
  String get photoCreditWikimedia => 'Wikimedia Commons';

  @override
  String photoCreditNumber(int number) {
    return 'Foto $number';
  }

  @override
  String get errorOpenLink => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get mapsChooseTitle => 'Route öffnen mit';

  @override
  String get appleMaps => 'Apple Karten';

  @override
  String get googleMaps => 'Google Maps';

  @override
  String get fromCalendar => 'Aus Kalender übernehmen';

  @override
  String get calendarPickTitle => 'Reise aus deinem Kalender wählen';

  @override
  String get calendarPickHint =>
      'Wir übernehmen Titel, Ort und Datum des Termins für die Gruppe. Sonst verlässt nichts dein Handy.';

  @override
  String get calendarPermissionDenied =>
      'Out We Go hat keinen Zugriff auf deinen Kalender. Du kannst ihn in den Einstellungen deines iPhones oder Android-Geräts erlauben.';

  @override
  String get errorLoadCalendar => 'Dein Kalender konnte nicht geladen werden.';

  @override
  String get calendarNoEvents => 'Keine kommenden Termine in deinem Kalender.';

  @override
  String get calendarCityNotFound =>
      'Die Stadt wurde nicht erkannt. Bitte wähle sie aus.';

  @override
  String get tripDatesLabel => 'Reisezeitraum (optional)';

  @override
  String get clearTripDates => 'Zeitraum entfernen';

  @override
  String get textSourceWikipedia => 'Text: Wikipedia, CC BY-SA';

  @override
  String get openingHoursLabel => 'Öffnungszeiten';

  @override
  String get websiteLabel => 'Website';

  @override
  String get osmAttribution => 'Kartendaten: © OpenStreetMap-Mitwirkende';

  @override
  String get openingHoursWeekdays => 'Mo,Di,Mi,Do,Fr,Sa,So';

  @override
  String get openingHoursMonths =>
      'Jan,Feb,Mär,Apr,Mai,Jun,Jul,Aug,Sep,Okt,Nov,Dez';

  @override
  String get openingHoursDaily => 'Täglich';

  @override
  String get openingHoursAlwaysOpen => 'Rund um die Uhr geöffnet';

  @override
  String get openingHoursClosed => 'geschlossen';

  @override
  String get openingHoursPublicHolidays => 'Feiertage';

  @override
  String get openingHoursSchoolHolidays => 'Schulferien';

  @override
  String get openingHoursSunrise => 'Sonnenaufgang';

  @override
  String get openingHoursSunset => 'Sonnenuntergang';

  @override
  String get openingHoursEaster => 'Ostern';

  @override
  String get reviewsTitle => 'Bewertungen';

  @override
  String get reviewsNone => 'Noch keine Bewertungen.';

  @override
  String get reviewsFew =>
      'Bisher nur wenige Bewertungen. Der Durchschnitt erscheint ab 3 Bewertungen.';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bewertungen',
      one: '1 Bewertung',
    );
    return '$_temp0';
  }

  @override
  String get reviewWrite => 'Bewerten';

  @override
  String get reviewEdit => 'Deine Bewertung bearbeiten';

  @override
  String get reviewSignInToWrite => 'Melde dich an, um zu bewerten';

  @override
  String get reviewSheetTitle => 'Deine Bewertung';

  @override
  String get reviewTextHint => 'Was hat dir gefallen? (optional)';

  @override
  String get reviewRatingRequired => 'Wähle 1 bis 5 Sterne.';

  @override
  String get reviewSaved => 'Danke für deine Bewertung!';

  @override
  String get reviewDeleted => 'Bewertung gelöscht.';

  @override
  String get reviewDeleteButton => 'Bewertung löschen';

  @override
  String get reviewReport => 'Melden';

  @override
  String get reviewReportTitle => 'Diese Bewertung melden?';

  @override
  String get reviewReportBody =>
      'Der Text wird ausgeblendet, bis wir ihn geprüft haben.';

  @override
  String get reviewReported => 'Danke. Die Bewertung ist vorerst ausgeblendet.';

  @override
  String get reviewAnonymousAuthor => 'Anonym';

  @override
  String get reviewYou => 'Du';

  @override
  String reviewStarsLabel(int stars) {
    return '$stars von 5 Sternen';
  }

  @override
  String get errorSaveReview =>
      'Deine Bewertung konnte nicht gespeichert werden.';

  @override
  String get errorLoadReviews => 'Bewertungen konnten nicht geladen werden.';

  @override
  String get favoritesMapTitle => 'Karte';

  @override
  String get favoritesShowMap => 'Auf der Karte zeigen';

  @override
  String get favoritesMapEmpty => 'Deine Favoriten erscheinen hier als Pins.';

  @override
  String get mapsNotConfigured =>
      'Die Karte ist in dieser Version noch nicht eingerichtet (Mapbox-Token fehlt).';

  @override
  String get dayPlanTitle => 'Tagesplan';

  @override
  String get dayPlanSelectHint => 'Hake die Orte für euren Tagesplan an.';

  @override
  String get dayPlanSelectPlace => 'Für den Tagesplan auswählen';

  @override
  String dayPlanCreate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tagesplan erstellen ($count Orte)',
      one: 'Tagesplan erstellen (1 Ort)',
    );
    return '$_temp0';
  }

  @override
  String get dayPlanView => 'Tagesplan ansehen';

  @override
  String get dayPlanEndNearMe => 'In meiner Nähe enden';

  @override
  String get dayPlanStartNearMe => 'In meiner Nähe starten';

  @override
  String get dayPlanEndNearMeHint =>
      'Beginnt beim weitesten Ort, damit ihr am Ende in der Nähe eurer Unterkunft seid.';

  @override
  String get dayPlanStartNearMeHint =>
      'Beginnt beim nächsten Ort und führt von dort weg.';

  @override
  String get dayPlanNoLocation =>
      'Du bist nicht in der Nähe dieser Orte, daher beginnt die Route beim ersten Stopp. Zum Ändern ziehen.';

  @override
  String dayPlanLeg(String distance) {
    return '$distance Luftlinie';
  }

  @override
  String dayPlanTotal(String distance) {
    return 'Gesamt: $distance Luftlinie';
  }

  @override
  String get dayPlanOpenRoute => 'Route in Google Maps öffnen';

  @override
  String get dayPlanRouteCapped =>
      'Google Maps zeigt höchstens 10 Stopps; die ersten 10 werden geöffnet.';

  @override
  String get dayPlanAdminOnly =>
      'Nur der Gruppen-Ersteller kann den Tagesplan ändern.';

  @override
  String get dayPlanNone => 'Noch kein Tagesplan.';

  @override
  String get errorSaveDayPlan =>
      'Der Tagesplan konnte nicht gespeichert werden.';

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
  String get limitTimeShort => 'Zeit';

  @override
  String get sessionSetupTitle => 'Neue Session';

  @override
  String sessionSwipesValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Swipes',
      one: '1 Swipe',
    );
    return '$_temp0';
  }

  @override
  String sessionMinutesValue(int count) {
    return '$count Min.';
  }

  @override
  String get sessionLimitLess => 'Weniger';

  @override
  String get sessionLimitMore => 'Mehr';

  @override
  String get dayPlanEndShort => 'Ende bei mir';

  @override
  String get dayPlanStartShort => 'Start bei mir';

  @override
  String get placeSectionInfo => 'Infos';

  @override
  String get placeSectionSources => 'Quellen';

  @override
  String get tagRestaurant => 'Restaurant';

  @override
  String get tagCafe => 'Café';

  @override
  String get tagBar => 'Bar';

  @override
  String get tagPub => 'Kneipe';

  @override
  String get tagBiergarten => 'Biergarten';

  @override
  String get tagNightClub => 'Club';

  @override
  String get interestFood => 'Essen & Trinken';

  @override
  String homeHeadlineCity(String city) {
    return 'Was machen wir heute in $city?';
  }

  @override
  String get homeHeadlineNearby => 'Was machen wir heute?';

  @override
  String get homeStartSwiping => 'Swipen starten';

  @override
  String homeStartSwipingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte warten auf dich',
      one: '1 Ort wartet auf dich',
      zero: 'Noch keine Orte',
    );
    return '$_temp0';
  }

  @override
  String get homeSectionMustSees => 'Must-sees';

  @override
  String get homeSectionTonight => 'Heute Abend';

  @override
  String get homeSectionHiddenGems => 'Geheimtipps';

  @override
  String get homeSeeAll => 'Alle';

  @override
  String get homeVenuesComingTitle => 'Bars und Restaurants kommen bald';

  @override
  String get homeVenuesComingBody =>
      'Wir sammeln gerade die besten Adressen für deinen Abend.';

  @override
  String get collectionEmpty =>
      'Hier ist noch nichts. Probier eine andere Stadt.';

  @override
  String get navTrips => 'Reisen';

  @override
  String get profileFavoritesMap => 'Favoriten auf der Karte';

  @override
  String get inviteCodeHint => 'ABC123';

  @override
  String get paypalHandleTitle => 'PayPal.me-Name';

  @override
  String get paypalHandleNone => 'Nicht festgelegt';

  @override
  String get paypalHandleBody =>
      'Mitreisende können dir über deinen paypal.me-Link Geld zurückzahlen. Optional.';

  @override
  String get paypalHandlePrefix => 'paypal.me/';

  @override
  String get paypalHandleHint => 'deinname';

  @override
  String get tripsTitle => 'Reisen';

  @override
  String get tripsPlanned => 'Geplante Reisen';

  @override
  String get tripsPast => 'Vergangene Reisen';

  @override
  String get tripsEmptyTitle => 'Wohin geht\'s als Nächstes?';

  @override
  String get tripsEmptyBody =>
      'Plant zusammen, swipt Ideen und teilt die Kosten.';

  @override
  String get tripNewTitle => 'Neue Reise planen';

  @override
  String get tripJoinByCode => 'Mit Code beitreten';

  @override
  String get tripCreateButton => 'Reise erstellen';

  @override
  String tripCountdown(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days Tagen',
      one: 'morgen',
      zero: 'heute',
    );
    return '$_temp0';
  }

  @override
  String get tripOngoing => 'Unterwegs';

  @override
  String tripPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String tripOpenPolls(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abstimmungen offen',
      one: '1 Abstimmung offen',
    );
    return '$_temp0';
  }

  @override
  String get tripTabPlan => 'Übersicht';

  @override
  String get tripStepsTitle => 'So plant ihr eure Reise';

  @override
  String tripStepsProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get tripStepSwipeTitle => 'Orte swipen';

  @override
  String get tripGuideSwipeBody =>
      'Wischt durch Orte am Reiseziel: nach rechts, wenn dir einer gefällt, nach links, wenn nicht. Was der Gruppe gefällt, landet auf der Wunschliste.';

  @override
  String get tripStepSwipeButton => 'Jetzt swipen';

  @override
  String get tripStepFriendsTitle => 'Freunde einladen';

  @override
  String get tripStepFriendsBody =>
      'Jeder swipt auf seinem eigenen Handy. Je mehr mitmachen, desto besser passen die Treffer. Alleine geht es auch.';

  @override
  String get tripStepWishlistTitle => 'Wunschliste füllen';

  @override
  String get tripStepWishlistBody =>
      'Sammelt mindestens 3 Orte: durch Swipen, über die Suche oder mit „+ Idee“.';

  @override
  String get tripStepWishlistButton => 'Orte suchen';

  @override
  String get tripStepPlanTitle => 'Tagesplan erstellen';

  @override
  String get tripStepPlanBody =>
      'Die App verteilt eure Wunschorte auf die Reisetage, mit Route auf der Karte. Danach könnt ihr alles ändern.';

  @override
  String get tripStepPlanEarly => 'Tagesplan schon jetzt erstellen';

  @override
  String get tripStepsDoneTitle => 'Reise geplant';

  @override
  String get tripStepsOptional => 'Optional';

  @override
  String get tripStepsTitleSolo => 'So planst du deine Reise';

  @override
  String get tripGuideSwipeBodySolo =>
      'Wisch durch Orte am Reiseziel: nach rechts, wenn dir einer gefällt, nach links, wenn nicht. Was dir gefällt, landet auf der Wunschliste.';

  @override
  String get tripStepWishlistBodySolo =>
      'Sammle mindestens 3 Orte: durch Swipen, über die Suche oder mit „+ Idee“.';

  @override
  String get tripStepPlanBodySolo =>
      'Die App verteilt deine Wunschorte auf die Reisetage, mit Route auf der Karte. Danach kannst du alles ändern.';

  @override
  String get tripStepPlanNeedsDatesSolo =>
      'Leg zuerst fest, wann du reist, sonst landet alles an einem Tag.';

  @override
  String get tripMapNoPlanBodySolo =>
      'Hier erscheint dein Tagesplan mit Route, sobald du ihn erstellt hast. So kommst du dahin:';

  @override
  String get tripWishlistEmptySolo =>
      'Sammle, was du sehen und machen willst. Ideen mit Ort kommen in den Tagesplan.';

  @override
  String get tripExpensesEmptySolo =>
      'Noch keine Ausgaben. Trag ein, was du auf der Reise ausgibst, dann behältst du dein Budget im Blick.';

  @override
  String get journalEmptyBodySolo =>
      'Lade deine Reisefotos hoch, dann hast du sie an einem Ort.';

  @override
  String get recapPlacesSolo => 'Deine Orte';

  @override
  String get tripSpentSolo => 'Du hast ausgegeben';

  @override
  String get receiptItemsSolo => 'Positionen';

  @override
  String get tripCreatedSwipe => 'Jetzt swipen';

  @override
  String get tripStepPlanNeedsDates =>
      'Legt zuerst fest, wann ihr reist, sonst landet alles an einem Tag.';

  @override
  String get tripStepPlanOneDay => 'Trotzdem für einen Tag erstellen';

  @override
  String get swipeHintTitle => 'So funktioniert Swipen';

  @override
  String get swipeHintBody =>
      'Nach rechts wischen oder ♥, wenn dir ein Ort gefällt, nach links oder ✕, wenn nicht. ★ ist ein Super-Like. Tipp auf die Karte für Details.';

  @override
  String get swipeHintGotIt => 'Verstanden';

  @override
  String get tripSectionOnTheWay => 'Für unterwegs';

  @override
  String get tripPhrasesSubtitle =>
      'Die wichtigsten Sätze in der Landessprache';

  @override
  String get tripMapNoPlanBody =>
      'Hier erscheint euer Tagesplan mit Route, sobald ihr ihn erstellt habt. So kommt ihr dahin:';

  @override
  String get tripTabMap => 'Karte';

  @override
  String get tripTabJournal => 'Album';

  @override
  String get tripTabCosts => 'Kosten';

  @override
  String get tripInvite => 'Einladen';

  @override
  String get tripInviteFriends => 'Freunde einladen';

  @override
  String tripInviteMessage(String trip, String code, String link) {
    return 'Komm mit auf unsere Reise „$trip“ in Out We Go: $link\n\nMit der App: Reisen öffnen, auf + tippen und den Code $code eingeben.';
  }

  @override
  String get tripInviteCopied =>
      'Einladung kopiert. Füge sie in einen Chat ein.';

  @override
  String get tripLeave => 'Reise verlassen';

  @override
  String get tripDelete => 'Reise löschen';

  @override
  String get tripNewPoll => 'Neue Abstimmung';

  @override
  String get tripPollQuestionHint => 'Frage, z. B. Wo übernachten wir?';

  @override
  String tripPollOptionHint(int number) {
    return 'Option $number';
  }

  @override
  String get tripPollAddOption => 'Option hinzufügen';

  @override
  String get tripPollCreate => 'Abstimmung starten';

  @override
  String tripPollVoted(int voters, int members) {
    return '$voters von $members haben abgestimmt';
  }

  @override
  String get tripPollClosed => 'Beendet';

  @override
  String get tripPollClose => 'Abstimmung beenden';

  @override
  String get tripPollReopen => 'Abstimmung wieder öffnen';

  @override
  String get tripWishlist => 'Wunschliste';

  @override
  String get tripAddIdea => '+ Idee';

  @override
  String get tripWishlistEmpty =>
      'Sammelt, was ihr sehen und machen wollt. Ideen mit Ort kommen in den Tagesplan.';

  @override
  String get tripAddIdeaTitle => 'Neue Idee';

  @override
  String get tripIdeaHint => 'Ort, Aktivität oder Link';

  @override
  String get tripAddIdeaButton => 'Idee hinzufügen';

  @override
  String tripIdeaSuggestions(String city) {
    return 'Orte in $city';
  }

  @override
  String tripIdeaBy(String name) {
    return 'von $name';
  }

  @override
  String get tripIdeaByYou => 'von dir';

  @override
  String get tripIdeaFromSwipe => 'aus dem Swipen';

  @override
  String get tripIdeaFromLink => 'Link';

  @override
  String get tripIdeaDeleteTitle => 'Idee löschen?';

  @override
  String get tripLikeIdea => 'Gefällt mir';

  @override
  String tripBuildPlan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tagesplan aus $count Ideen erstellen',
      one: 'Tagesplan aus 1 Idee erstellen',
    );
    return '$_temp0';
  }

  @override
  String get tripSwipeTitle => 'Ideen per Swipe sammeln';

  @override
  String get tripSwipeSheetBody =>
      'Alle swipen durch dieselben Orte. Danach seht ihr, was der Gruppe gefällt, und könnt es zur Wunschliste hinzufügen.';

  @override
  String get tripSwipeLive => 'Swipe-Runde läuft';

  @override
  String get tripImportMatches => 'Treffer zur Wunschliste hinzufügen';

  @override
  String tripMatchesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ideen hinzugefügt',
      one: '1 Idee hinzugefügt',
      zero: 'Keine neuen Treffer',
    );
    return '$_temp0';
  }

  @override
  String get tripNoPlanTitle => 'Noch kein Tagesplan';

  @override
  String tripDayN(int number) {
    return 'Tag $number';
  }

  @override
  String tripDaySummary(int stops, String distance, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops Stopps',
      one: '1 Stopp',
    );
    return '$_temp0 · $distance zu Fuß · $minutes Min.';
  }

  @override
  String get tripDayEmpty => 'Für diesen Tag ist nichts geplant.';

  @override
  String tripWalkMinutes(int minutes) {
    return '$minutes Min. zu Fuß';
  }

  @override
  String get tripYouGet => 'Du bekommst';

  @override
  String get tripYouOwe => 'Du schuldest';

  @override
  String get tripAllSettled => 'Alles ausgeglichen';

  @override
  String tripOwesYou(String name) {
    return '$name schuldet dir';
  }

  @override
  String tripYouOweTo(String name) {
    return 'Du schuldest $name';
  }

  @override
  String tripOwes(String from, String to) {
    return '$from schuldet $to';
  }

  @override
  String get tripRequestPaypal => 'Per PayPal-Link anfordern';

  @override
  String tripPayWithPaypal(String name) {
    return '$name per PayPal bezahlen';
  }

  @override
  String tripRequestIntro(String trip) {
    return 'Kosten für „$trip“:';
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
      'Zahlungsaufforderung kopiert. Füge sie in euren Gruppenchat ein.';

  @override
  String get tripRequestCopiedNoPaypal =>
      'Zahlungsaufforderung kopiert. Mit deinem PayPal.me-Namen in den Einstellungen kommt ein Bezahllink dazu.';

  @override
  String get tripExpenses => 'Ausgaben';

  @override
  String tripExpensesTotal(String amount) {
    return 'gesamt $amount';
  }

  @override
  String get tripExpensesEmpty =>
      'Noch keine Ausgaben. Trag ein, was jemand für die Gruppe bezahlt hat.';

  @override
  String get tripAddExpense => 'Ausgabe hinzufügen';

  @override
  String get tripExpenseTitleHint => 'Wofür? z. B. Abendessen';

  @override
  String get tripExpenseAmountHint => 'Betrag';

  @override
  String get tripExpensePaidBy => 'Bezahlt von';

  @override
  String get tripExpenseSplitWith => 'Geteilt zwischen';

  @override
  String get tripExpenseSplitEqually => 'Gleich geteilt';

  @override
  String tripExpensePerPerson(String amount) {
    return 'Gleich geteilt: $amount pro Person';
  }

  @override
  String get tripExpenseTitleMissing => 'Gib an, wofür die Ausgabe war.';

  @override
  String get tripExpenseAmountInvalid =>
      'Gib einen Betrag über null ein, z. B. 12,50.';

  @override
  String get tripExpenseNoParticipants => 'Wähle mindestens eine Person.';

  @override
  String get tripExpenseDeleteTitle => 'Ausgabe löschen?';

  @override
  String get tripYou => 'Du';

  @override
  String get tripYouPaid => 'Du hast bezahlt';

  @override
  String get tripSplitEqually => 'gleich geteilt';

  @override
  String tripSplitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nur $count Personen',
      one: 'nur 1 Person',
    );
    return '$_temp0';
  }

  @override
  String tripSplitOnlyFor(String name) {
    return 'nur für $name';
  }

  @override
  String get forgotPasswordLink => 'Passwort vergessen?';

  @override
  String get forgotPasswordTitle => 'Passwort vergessen?';

  @override
  String get forgotPasswordBody =>
      'Gib deine E-Mail-Adresse ein. Wir schicken dir einen Link, mit dem du ein neues Passwort festlegst.';

  @override
  String get sendResetLink => 'Link senden';

  @override
  String get backToLogin => 'Zurück zum Login';

  @override
  String get resetLinkSentTitle => 'Schau in dein Postfach';

  @override
  String resetLinkSentBody(String email) {
    return 'Wenn es ein Konto für $email gibt, ist ein Link zum Zurücksetzen unterwegs. Er ist eine Stunde gültig. Sieh auch im Spam-Ordner nach.';
  }

  @override
  String get resendResetLink => 'Erneut senden';

  @override
  String resendIn(int seconds) {
    return 'Erneut senden in $seconds s';
  }

  @override
  String get useOtherEmail => 'Andere E-Mail-Adresse verwenden';

  @override
  String get resetLinkFailed =>
      'Der Link konnte nicht gesendet werden. Bitte versuch es noch einmal.';

  @override
  String get resetPasswordSetting => 'Passwort zurücksetzen';

  @override
  String get resetPasswordSettingSubtitle =>
      'Wir schicken dir einen Link für ein neues Passwort';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountSubtitle =>
      'Dein Konto und deine Daten endgültig löschen';

  @override
  String get deleteAccountDialogTitle => 'Konto löschen?';

  @override
  String get deleteAccountIntro => 'Dabei wird endgültig gelöscht:';

  @override
  String get deleteAccountItemProfile =>
      '• Dein Profil: Name, E-Mail-Adresse und Profilfoto';

  @override
  String get deleteAccountItemActivity =>
      '• Deine Favoriten, Swipes und Bewertungen von Orten';

  @override
  String get deleteAccountItemTrips =>
      '• Deine Mitgliedschaft in allen Reisen. Reisen, in denen du allein bist, werden komplett gelöscht. In gemeinsamen Reisen wird das Mitglied, das am längsten dabei ist, zum Organisator.';

  @override
  String get deleteAccountKeptTitle => 'Was bleibt';

  @override
  String get deleteAccountKeptBody =>
      'Ausgaben, Ideen und Umfragen in gemeinsamen Reisen bleiben erhalten, damit Pläne und Salden der anderen stimmen. Sie werden ohne deinen Namen angezeigt.';

  @override
  String get deleteAccountIrreversible =>
      'Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get deleteAccountPasswordTitle => 'Mit Passwort bestätigen';

  @override
  String get deleteAccountPasswordBody =>
      'Gib zur Sicherheit noch einmal dein Passwort ein, um dein Konto zu löschen.';

  @override
  String get deleteAccountReauthTitle => 'Bestätige, dass du es bist';

  @override
  String deleteAccountReauthBody(String provider) {
    return 'Bestätige zur Sicherheit noch einmal mit $provider. Danach wird dein Konto sofort gelöscht.';
  }

  @override
  String deleteAccountReauthButton(String provider) {
    return 'Mit $provider bestätigen';
  }

  @override
  String get deleteAccountInProgress => 'Dein Konto wird gelöscht …';

  @override
  String get deleteAccountDone => 'Dein Konto wurde gelöscht.';

  @override
  String get deleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Bitte versuch es noch einmal.';

  @override
  String get addToTrip => 'Zur Reise hinzufügen';

  @override
  String get addToTripShort => 'Zur Reise';

  @override
  String addToTripSaved(String trip) {
    return 'In $trip gemerkt';
  }

  @override
  String addToTripAlready(String trip) {
    return 'Schon in $trip';
  }

  @override
  String get addToTripOpen => 'Öffnen';

  @override
  String get addToTripAdded => 'Hinzugefügt';

  @override
  String get addToTripNoTrips =>
      'Du hast noch keine Reise. Leg eine an, um mit deinen Freunden Orte zu sammeln.';

  @override
  String get addToTripCreate => 'Reise anlegen';

  @override
  String get tripEditExpense => 'Ausgabe bearbeiten';

  @override
  String tripExpenseAddedBy(String name) {
    return 'Hinzugefügt von $name';
  }

  @override
  String get tripExpenseAddedByYou => 'Von dir hinzugefügt';

  @override
  String get errorExpenseNotCreator =>
      'Nur wer die Ausgabe hinzugefügt hat, kann sie ändern.';

  @override
  String get tripOffline => 'Offline';

  @override
  String get tripSyncing => 'Wird synchronisiert …';

  @override
  String get tripOfflineHint =>
      'Änderungen werden auf diesem Gerät gespeichert und synchronisiert, sobald du wieder online bist.';

  @override
  String get journalAddEntry => 'Notiz hinzufügen';

  @override
  String get journalEmptyTitle => 'Noch keine Fotos';

  @override
  String get journalEmptyBody =>
      'Ladet eure Fotos hoch. Alle in der Reise sehen sie und können sie sichern, egal ob iPhone oder Android.';

  @override
  String journalDayHeader(int day, String date) {
    return 'Tag $day · $date';
  }

  @override
  String get journalDay => 'Tag';

  @override
  String get journalTextHint => 'Was ist passiert?';

  @override
  String get journalAddPhotos => 'Fotos hinzufügen';

  @override
  String get journalCamera => 'Kamera';

  @override
  String get journalRemovePhoto => 'Foto entfernen';

  @override
  String journalPhotoLimit(int max) {
    return 'Bis zu $max Fotos pro Eintrag.';
  }

  @override
  String get journalNeedsContent => 'Schreib etwas oder füge ein Foto hinzu.';

  @override
  String journalUploading(int done, int total) {
    return 'Foto $done von $total wird hochgeladen …';
  }

  @override
  String get journalOfflinePhotos =>
      'Fotos lassen sich nur mit Verbindung hochladen. Versuch es online noch einmal oder speichere den Text ohne Fotos.';

  @override
  String get journalSaveError => 'Der Eintrag konnte nicht gespeichert werden.';

  @override
  String get journalPickError => 'Deine Fotos konnten nicht geöffnet werden.';

  @override
  String get journalEditText => 'Text bearbeiten';

  @override
  String get journalEntryOptions => 'Eintragsoptionen';

  @override
  String get journalDeleteTitle => 'Eintrag löschen?';

  @override
  String get journalDeleteBody => 'Die Fotos werden mit gelöscht.';

  @override
  String journalPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
    );
    return '$_temp0';
  }

  @override
  String get journalOpenRecap => 'Rückblick ansehen';

  @override
  String get journalRecapShort => 'Rückblick';

  @override
  String get journalAddShort => 'Fotos';

  @override
  String get passportTitle => 'Stempelheft';

  @override
  String get passportCoverTitle => 'STEMPELHEFT';

  @override
  String get passportCoverSubtitle => 'DEINE REISESTEMPEL';

  @override
  String get passportDataName => 'Name';

  @override
  String get passportDataSince => 'Mitglied seit';

  @override
  String get passportDataNumber => 'Heft-Nr.';

  @override
  String get passportDataCountries => 'Länder';

  @override
  String get passportDataCities => 'Städte';

  @override
  String get passportShare => 'Seite teilen';

  @override
  String get passportShareTitle => 'Mein Stempelheft';

  @override
  String passportShareStats(int countries, int cities) {
    String _temp0 = intl.Intl.pluralLogic(
      countries,
      locale: localeName,
      other: '$countries Länder',
      one: '1 Land',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cities,
      locale: localeName,
      other: '$cities Städte',
      one: '1 Stadt',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get passportShareTagline => 'Reisen gemeinsam planen mit Out We Go';

  @override
  String get passportShareError => 'Das Bild konnte nicht erstellt werden.';

  @override
  String get passportPageTitle => 'STEMPEL';

  @override
  String get superLike => 'Super-Like';

  @override
  String get superStamp => 'SUPER';

  @override
  String get tripSwipeVeto => 'Veto';

  @override
  String get tripSwipeVetoTitle => 'Veto einlegen?';

  @override
  String tripSwipeVetoBody(String place) {
    return '$place kommt nicht auf die Wunschliste, egal wie viele es mögen. Du hast ein Veto pro Reise.';
  }

  @override
  String tripSwipeVetoMove(String current, String place) {
    return 'Dein Veto liegt auf $current. Auf $place verschieben?';
  }

  @override
  String get tripSwipeVetoConfirm => 'Veto einlegen';

  @override
  String tripSwipeVetoSet(String place) {
    return 'Veto auf $place';
  }

  @override
  String get tripSwipeMatchTitle => 'Match!';

  @override
  String tripSwipeMatchBody(String names) {
    return '$names wollen da auch hin. Steht jetzt auf der Wunschliste.';
  }

  @override
  String get tripSwipeMatchContinue => 'Weiter swipen';

  @override
  String get tripSwipeDone => 'Du hast alle Orte gesehen';

  @override
  String get tripSwipeDoneBody =>
      'Matches landen auf der Wunschliste, sobald die anderen swipen.';

  @override
  String get tripSwipeDoneAloneBody =>
      'Deine Likes stehen schon auf der Wunschliste. Lade Freunde ein, dann entscheidet ihr gemeinsam.';

  @override
  String get tripSwipeToWishlist => 'Zur Wunschliste';

  @override
  String get tripSwipeNoPlaces => 'Für diese Stadt gibt es noch keine Orte.';

  @override
  String get passportTapToOpen => 'Zum Öffnen tippen';

  @override
  String get passportNextStamp => 'Nächster Stempel';

  @override
  String get passportEmpty =>
      'Jede Stadt, in die du reist, bekommt hier einen Stempel, sobald die Reise beginnt.';

  @override
  String passportPage(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String passportStampCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stempel',
      one: '1 Stempel',
      zero: 'Noch keine Stempel',
    );
    return '$_temp0';
  }

  @override
  String journalPhotoOf(int index, int total) {
    return 'Foto $index von $total';
  }

  @override
  String get recapTitle => 'Rückblick';

  @override
  String recapStatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String recapStatMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Personen',
      one: 'Person',
    );
    return '$_temp0';
  }

  @override
  String recapStatPlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Orte',
      one: 'Ort',
    );
    return '$_temp0';
  }

  @override
  String recapStatPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fotos',
      one: 'Foto',
    );
    return '$_temp0';
  }

  @override
  String get recapTotalCosts => 'Gesamtkosten';

  @override
  String recapPerPerson(String amount) {
    return '$amount pro Person';
  }

  @override
  String get recapPlaces => 'Eure Orte';

  @override
  String get recapShare => 'Teilen';

  @override
  String get recapShareError => 'Das Bild konnte nicht erstellt werden.';

  @override
  String get phrasesChangeLanguage => 'Sprache wechseln';

  @override
  String get phrasesLoadError => 'Die Sätze konnten nicht geladen werden.';

  @override
  String get phrasesCatBasics => 'Grundlagen';

  @override
  String get phrasesCatFood => 'Restaurant';

  @override
  String get phrasesCatShopping => 'Einkaufen';

  @override
  String get phrasesCatDirections => 'Unterwegs';

  @override
  String get phrasesCatEmergency => 'Notfall';

  @override
  String get phrasesPractice => 'Üben';

  @override
  String phrasesProgress(int known, int total) {
    return '$known von $total gelernt';
  }

  @override
  String phrasesNoVoice(String language) {
    return 'Auf diesem Gerät gibt es keine Stimme für $language. Du kannst sie in den Systemeinstellungen laden.';
  }

  @override
  String get phrasesListen => 'Anhören';

  @override
  String get phrasesYourName => 'dein Name';

  @override
  String get phrasesMarkKnown => 'Als gelernt markieren';

  @override
  String phrasesHowToSay(String language) {
    return 'Wie sagt man das auf $language?';
  }

  @override
  String get phrasesShowAnswer => 'Lösung zeigen';

  @override
  String get phrasesAgain => 'Nochmal';

  @override
  String get phrasesKnowIt => 'Kann ich';

  @override
  String get phrasesDoneTitle => 'Geschafft!';

  @override
  String phrasesDoneBody(int count) {
    return 'Du hast $count Sätze durchgearbeitet.';
  }

  @override
  String get phrasesRestart => 'Von vorn';

  @override
  String get photoTranslateTitle => 'Foto übersetzen';

  @override
  String get photoTranslateSubtitle =>
      'Speisekarten, Etiketten, Schilder. Öffnet Google Übersetzer.';

  @override
  String get photoTranslateError => 'Google Übersetzer ließ sich nicht öffnen.';

  @override
  String get quickSwipe => 'Swipen';

  @override
  String get quickPhrases => 'Sätze';

  @override
  String wishlistShowAll(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get wishlistShowLess => 'Weniger anzeigen';

  @override
  String get receiptScan => 'Beleg scannen';

  @override
  String get receiptScanSubtitle => 'Jeder nimmt, was er hatte';

  @override
  String get receiptScanSubtitleSolo => 'Beleg fotografieren statt abtippen';

  @override
  String get receiptTakePhoto => 'Foto aufnehmen';

  @override
  String get receiptFromLibrary => 'Aus Fotos wählen';

  @override
  String get receiptReading => 'Beleg wird gelesen …';

  @override
  String get receiptNotReadable =>
      'Auf dem Foto wurde kein Beleg erkannt. Versuch es mit einem schärferen Foto vom ganzen Beleg.';

  @override
  String get receiptScanError =>
      'Der Beleg konnte nicht gelesen werden. Versuch es mit einem schärferen, geraden Foto vom ganzen Beleg.';

  @override
  String get receiptCheckTitle => 'Beleg prüfen';

  @override
  String get receiptForAll => 'Für alle';

  @override
  String get receiptForAllHint =>
      'Markiere, was alle teilen, z. B. Brot oder Steuer. Den Rest nimmt sich jeder selbst.';

  @override
  String get receiptAddLine => 'Position hinzufügen';

  @override
  String get receiptLineNameHint => 'Was?';

  @override
  String get receiptTax => 'Steuer';

  @override
  String get receiptTip => 'Trinkgeld';

  @override
  String get receiptTotal => 'Summe';

  @override
  String receiptMismatch(String lines, String receipt) {
    return 'Die Positionen ergeben $lines, auf dem Beleg stehen $receipt.';
  }

  @override
  String receiptForeignTitle(String currency, String total) {
    return 'Der Beleg ist in $currency ($total). Wie viel hast du in Euro bezahlt?';
  }

  @override
  String get receiptEuroHint => 'Bezahlt in Euro';

  @override
  String get receiptEuroMissing => 'Gib ein, was du in Euro bezahlt hast.';

  @override
  String get receiptNoLines => 'Füge mindestens eine Position hinzu.';

  @override
  String get receiptYourShare => 'Dein Anteil';

  @override
  String receiptPaidByName(String name) {
    return 'Bezahlt von $name';
  }

  @override
  String get receiptToClaim => 'Nimm, was du hattest';

  @override
  String get receiptSharedByAll => 'Teilen alle';

  @override
  String get receiptUnclaimedNote =>
      'Positionen, die keiner nimmt, werden durch alle geteilt.';

  @override
  String receiptOpenLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Positionen offen',
      one: '1 Position offen',
      zero: 'Alle Positionen vergeben',
    );
    return '$_temp0';
  }

  @override
  String receiptTakenBy(String names) {
    return 'Genommen von $names';
  }

  @override
  String get receiptNotParticipant => 'Du bist bei diesem Beleg nicht dabei.';

  @override
  String get overtureAttribution => 'Ortsdaten: Overture Maps Foundation';

  @override
  String get homeCityTitle => 'Heimatstadt';

  @override
  String get homeCityPickerTitle => 'Wo wohnst du?';

  @override
  String get homeCityNotSet =>
      'Nicht festgelegt: Verrate uns, wo du wohnst, um Tipps zu teilen';

  @override
  String get homeCityClear => 'Heimatstadt entfernen';

  @override
  String cityTipBannerTitle(String city) {
    return 'Kennst du einen echten Geheimtipp in $city?';
  }

  @override
  String get cityTipBannerTitleNoCity =>
      'Kennst du einen echten Geheimtipp in deiner Stadt?';

  @override
  String get cityTipBannerBody =>
      'Verrate uns einen Ort, den Reisende lieben würden, aber selten finden.';

  @override
  String get cityTipStamp => 'Insidertipp';

  @override
  String get cityTipBannerAction => 'Tipp verraten';

  @override
  String get cityTipBannerNotNow => 'Nicht jetzt';

  @override
  String cityTipSheetTitle(String city) {
    return 'Dein Geheimtipp in $city';
  }

  @override
  String get cityTipSheetHint =>
      'Wir prüfen jeden Tipp, bevor er in Out We Go erscheint.';

  @override
  String get cityTipPlaceLabel => 'Ort (Name oder Straße)';

  @override
  String get cityTipNoteLabel => 'Was macht ihn besonders? (optional)';

  @override
  String get cityTipSubmit => 'Tipp senden';

  @override
  String get cityTipThanks => 'Danke! Wir schauen uns deinen Tipp an.';

  @override
  String get cityTipSaveError =>
      'Dein Tipp konnte nicht gesendet werden. Bitte versuch es noch einmal.';

  @override
  String get tripCreatedTitle => 'Die Reise steht!';

  @override
  String tripCreatedBody(String city) {
    return '$city ist dein nächstes Ziel. Swipe als Erstes Orte und lade dann deine Leute ein, damit ihr gemeinsam plant.';
  }

  @override
  String get tripCreatedOpen => 'Zur Reise';

  @override
  String get tripJoinedTitle => 'Du bist dabei!';

  @override
  String get tripJoinedBody =>
      'Deine Leute warten schon. Swipt zusammen und plant eure Reise.';

  @override
  String get suitcaseTitle => 'Deine Ente';

  @override
  String suitcaseLevel(int level) {
    return 'Stufe $level';
  }

  @override
  String get suitcaseLevel0 => 'Küken';

  @override
  String get suitcaseLevel1 => 'Jungente';

  @override
  String get suitcaseLevel2 => 'Wanderente';

  @override
  String get suitcaseLevel3 => 'Weltenbummlerin';

  @override
  String get suitcaseLevel4 => 'Zugvogel';

  @override
  String suitcaseMiles(int miles, int next) {
    return '$miles / $next Meilen';
  }

  @override
  String suitcaseMilesTotal(int miles) {
    return '$miles Meilen';
  }

  @override
  String suitcaseNextExtra(String extra, String missing) {
    return 'Nächstes Extra: $extra, noch $missing';
  }

  @override
  String get suitcaseAllExtras => 'Alle Extras gesammelt';

  @override
  String get suitcaseExtraTag => 'Gepäckanhänger';

  @override
  String get suitcaseExtraStrap => 'Schal';

  @override
  String get suitcaseExtraGoldWheels => 'Goldene Füße';

  @override
  String get suitcaseExtraGoldHandle => 'Sonnenbrille';

  @override
  String suitcaseTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reisen',
      one: '1 Reise',
    );
    return '$_temp0';
  }

  @override
  String suitcaseCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Städte',
      one: '1 Stadt',
    );
    return '$_temp0';
  }

  @override
  String suitcaseCountries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Länder',
      one: '1 Land',
    );
    return '$_temp0';
  }

  @override
  String get suitcaseHowTitle => 'So wächst deine Ente';

  @override
  String get suitcaseEarnHeader => 'Meilen sammeln';

  @override
  String get suitcaseEarnTrip => 'Reise geplant oder beigetreten';

  @override
  String get suitcaseEarnCity => 'Neue Stadt im Stempelheft';

  @override
  String get suitcaseEarnCheckIn => 'Check-in vor Ort';

  @override
  String get suitcaseEarnCountry => 'Neues Land';

  @override
  String get suitcaseExtrasHeader => 'Extras';

  @override
  String get packingTitle => 'Packliste';

  @override
  String get packingMine => 'Meine Sachen';

  @override
  String get packingShared => 'Gemeinsam';

  @override
  String get packingAllReady => 'Alle sind startklar!';

  @override
  String get packingCategoryDocuments => 'Dokumente';

  @override
  String get packingCategoryTech => 'Technik';

  @override
  String get packingCategoryClothes => 'Kleidung';

  @override
  String get packingCategoryToiletries => 'Hygiene';

  @override
  String get packingCategoryWeather => 'Wetter';

  @override
  String get packingCategoryOther => 'Sonstiges';

  @override
  String get packingCategoryOwn => 'Eigene Sachen';

  @override
  String get packingAddOwn => 'Eigenes hinzufügen';

  @override
  String get packingAddOwnHint => 'z. B. Kamera';

  @override
  String get packingAdd => 'Hinzufügen';

  @override
  String get packingPrivateNote =>
      'Deine Liste siehst nur du. Die anderen sehen nur, wie weit du bist.';

  @override
  String get packingSharedNote =>
      'Sachen, die nur einer mitbringen muss. Tippe auf „Ich bring’s mit“, damit es keiner doppelt einpackt.';

  @override
  String get packingSharedEmpty => 'Noch nichts auf der gemeinsamen Liste.';

  @override
  String get packingBring => 'Ich bring’s mit';

  @override
  String get packingYouBring => 'Du bringst es mit';

  @override
  String get packingNobody => 'Noch niemand';

  @override
  String get packingHandBack => 'Doch nicht mitbringen';

  @override
  String get packingSuggestions => 'Vorschläge';

  @override
  String get packingAddShared => 'Etwas für alle hinzufügen';

  @override
  String get packingAddSharedHint => 'z. B. Musikbox';

  @override
  String get packingDoneTitle => 'Fertig gepackt!';

  @override
  String get packingDoneClose => 'Super';

  @override
  String get packingReminderBody =>
      'Dein Koffer ist noch nicht fertig gepackt. Zur Packliste.';

  @override
  String get packingGroup => 'Gruppe';

  @override
  String get suitcaseEarnPacked => 'Für eine Reise fertig gepackt';

  @override
  String packingYouProgress(int percent) {
    return 'Du bist zu $percent % gepackt';
  }

  @override
  String packingRowSubtitle(int percent, int ready, int total) {
    return 'Du: $percent % · $ready von $total startklar';
  }

  @override
  String packingQty(String item, int qty) {
    return '$item ×$qty';
  }

  @override
  String packingBringer(String name) {
    return '$name bringt es mit';
  }

  @override
  String packingDoneBody(String city) {
    return 'Dein Koffer für $city ist zu. Gute Reise!';
  }

  @override
  String packingDoneMiles(int miles) {
    return '+$miles Meilen für deinen Koffer';
  }

  @override
  String packingReminderTitle(String city) {
    return 'Morgen geht’s nach $city!';
  }

  @override
  String packingPercent(int percent) {
    return '$percent %';
  }

  @override
  String get packingItemIdCard => 'Ausweis / Reisepass';

  @override
  String get packingItemHealthCard => 'Krankenversicherungskarte';

  @override
  String get packingItemTickets => 'Tickets & Buchungen';

  @override
  String get packingItemWallet => 'Geldbeutel & Karten';

  @override
  String get packingItemPhoneCharger => 'Handy-Ladekabel';

  @override
  String get packingItemPowerBank => 'Powerbank';

  @override
  String get packingItemHeadphones => 'Kopfhörer';

  @override
  String get packingItemPlugAdapter => 'Reiseadapter';

  @override
  String get packingItemUnderwear => 'Unterwäsche';

  @override
  String get packingItemSocks => 'Socken';

  @override
  String get packingItemTshirts => 'T-Shirts';

  @override
  String get packingItemTrousers => 'Hosen';

  @override
  String get packingItemPajamas => 'Schlafsachen';

  @override
  String get packingItemShoes => 'Bequeme Schuhe';

  @override
  String get packingItemToothbrush => 'Zahnbürste';

  @override
  String get packingItemToothpaste => 'Zahnpasta';

  @override
  String get packingItemDeodorant => 'Deo';

  @override
  String get packingItemMedication => 'Medikamente';

  @override
  String get packingItemSunscreen => 'Sonnencreme';

  @override
  String get packingItemSunglasses => 'Sonnenbrille';

  @override
  String get packingItemSwimwear => 'Badesachen';

  @override
  String get packingItemWarmJacket => 'Warme Jacke';

  @override
  String get packingItemGloves => 'Handschuhe';

  @override
  String get packingItemBeanie => 'Mütze';

  @override
  String get packingItemRainJacket => 'Regenjacke';

  @override
  String get packingItemKeys => 'Haustürschlüssel';

  @override
  String get packingItemWaterBottle => 'Trinkflasche';

  @override
  String get packingItemSpeaker => 'Musikbox';

  @override
  String get packingItemFirstAid => 'Erste-Hilfe-Set';

  @override
  String get packingItemPowerStrip => 'Mehrfachstecker';

  @override
  String get packingItemCardGame => 'Kartenspiel';

  @override
  String get packingItemHairDryer => 'Föhn';

  @override
  String get packingItemShampoo => 'Shampoo & Duschgel';

  @override
  String get tripsPlanTrip => 'Reise planen';

  @override
  String get tripsJoin => 'Beitreten';

  @override
  String get tripNextSteps => 'Nächste Schritte';

  @override
  String get tripStepDates => 'Reisedaten festlegen';

  @override
  String get tripStepDatesBody => 'Für Countdown und Tagespläne';

  @override
  String get tripStepInviteBody => 'Zusammen planen und swipen';

  @override
  String get tripStepSwipe => 'Orte swipen';

  @override
  String get tripStepSwipeBody => 'Matches landen auf der Wunschliste';

  @override
  String get tripStepPacking => 'Packliste starten';

  @override
  String get tripStepPackingBody => 'Deine eigene Liste, nur du siehst sie';

  @override
  String get errorSaveDates =>
      'Die Reisedaten konnten nicht gespeichert werden.';

  @override
  String get tripsDestinations => 'Beliebte Ziele';

  @override
  String get tripsHowTitle => 'So plant ihr zusammen';

  @override
  String get tripsHowSwipe => 'Orte swipen';

  @override
  String get tripsHowSwipeBody =>
      'Alle stimmen ab, Matches landen auf der Wunschliste.';

  @override
  String get tripsHowDays => 'Tage planen';

  @override
  String get tripsHowDaysBody => 'Jeder Tag als Route auf der Karte.';

  @override
  String get tripsHowCosts => 'Kosten teilen';

  @override
  String get tripsHowCostsBody => 'Kassenzettel scannen und fair aufteilen.';

  @override
  String suitcaseNextLevelAt(int level, int miles) {
    return 'Stufe $level bei $miles';
  }

  @override
  String suitcaseStillNeeded(String missing) {
    return 'noch $missing';
  }

  @override
  String get profileMapTab => 'Karte';

  @override
  String get travelMapEmpty =>
      'Städte, in denen du warst, leuchten hier orange.';

  @override
  String get placeSearchTooltip => 'Orte suchen';

  @override
  String get placeSearchHint => 'Orte suchen';

  @override
  String placeSearchHintCity(String city) {
    return 'In $city suchen';
  }

  @override
  String placeSearchPrompt(String city) {
    return 'Finde Sehenswürdigkeiten, Restaurants und Cafés in $city nach Namen.';
  }

  @override
  String placeSearchEmpty(String query) {
    return 'Nichts gefunden für „$query“.';
  }

  @override
  String placeSearchTop(String city) {
    return 'Top in $city';
  }

  @override
  String get placeSearchNoCity =>
      'Wähle auf Entdecken eine Stadt, um dort zu suchen.';

  @override
  String get quickSearch => 'Suchen';

  @override
  String get placeSearchAddTooltip => 'Auf die Wunschliste';

  @override
  String get placeSearchInTrip => 'Schon auf der Wunschliste';

  @override
  String placeSearchAdded(String place) {
    return '$place ist auf der Wunschliste';
  }

  @override
  String get tripNextTrip => 'Nächste Reise';

  @override
  String get tripDatesOpen => 'Datum offen';

  @override
  String get tripStepDone => 'Erledigt';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get termsSubtitle =>
      'Was du posten darfst und was bei Verstößen passiert';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalConsentLead => 'Mit dem Fortfahren stimmst du den';

  @override
  String get legalConsentAnd => 'und der';

  @override
  String get reviewTermsLead =>
      'Bleib fair und freundlich: keine Beleidigungen, kein Hass, keine Werbung. Es gelten die';

  @override
  String get reviewBlock => 'Bewertungen dieser Person ausblenden';

  @override
  String get reviewBlockTitle => 'Bewertungen dieser Person ausblenden?';

  @override
  String get reviewBlockBody =>
      'Du siehst keine Bewertungen mehr von ihr. Rückgängig machen kannst du das unter Einstellungen → Blockierte Personen.';

  @override
  String get reviewBlocked => 'Du siehst keine Bewertungen dieser Person mehr.';

  @override
  String get blockedPeopleTitle => 'Blockierte Personen';

  @override
  String get blockedPeopleSubtitle =>
      'Personen, deren Bewertungen du ausgeblendet hast';

  @override
  String get blockedPeopleBody =>
      'Bewertungen dieser Personen siehst du nicht. Sie erfahren davon nichts.';

  @override
  String get blockedPeopleEmpty => 'Du hast niemanden blockiert.';

  @override
  String get blockedPeopleUnblock => 'Freigeben';

  @override
  String get legalConsentTail => ' zu';

  @override
  String get reviewTermsAnd => 'und die';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get devTitle => 'Entwickler';

  @override
  String get devInfoSection => 'App';

  @override
  String get devBuildMode => 'Build';

  @override
  String get devPlatform => 'Plattform';

  @override
  String get devLanguage => 'Sprache';

  @override
  String get devUserId => 'Nutzer-ID';

  @override
  String get devSignedOut => 'Nicht angemeldet';

  @override
  String get devCopied => 'Kopiert';

  @override
  String get devOnboardingSection => 'Onboarding';

  @override
  String get devOnboardingPreview => 'Onboarding ansehen';

  @override
  String get devOnboardingPreviewSubtitle =>
      'Spielt es ab, ohne etwas zu ändern';

  @override
  String get devOnboardingReset => 'Beim nächsten Start wieder zeigen';

  @override
  String get devHintsReset => 'Hinweise wieder zeigen';

  @override
  String get devHintsResetSubtitle =>
      'Swipe-Hinweis und Gast-Favoriten-Hinweis';

  @override
  String get devDone => 'Erledigt';

  @override
  String get devCelebrationsSection => 'Feiern';

  @override
  String get devTripCreated => 'Reise angelegt';

  @override
  String get devTripJoined => 'Reise beigetreten';

  @override
  String get devPackingDone => 'Packliste fertig';

  @override
  String get devMatch => 'Match';

  @override
  String get devStamp => 'Passstempel';

  @override
  String get devStampSubtitle => 'Tippe auf den Stempel, um ihn neu zu drücken';

  @override
  String get devDuckSection => 'Ente';

  @override
  String get devDuckIdle => 'Ruhig';

  @override
  String get devDuckWave => 'Winken';

  @override
  String get devDuckHop => 'Hüpfen';

  @override
  String get devDuckSleep => 'Schlafen';

  @override
  String get devMessagesSection => 'Meldungen';

  @override
  String get devSnackbar => 'Kurze Meldung';

  @override
  String get devSnackbarText => 'So sieht eine kurze Meldung aus.';

  @override
  String get devErrorMessage => 'Fehlermeldung';

  @override
  String get devDialog => 'Rückfrage';

  @override
  String get devDialogDestructive => 'Rückfrage zum Löschen';

  @override
  String get devDialogTitle => 'Wirklich machen?';

  @override
  String get devDialogBody => 'Nur eine Vorschau, es passiert nichts.';

  @override
  String get devConfirm => 'Bestätigen';

  @override
  String get devHapticsSection => 'Haptik';

  @override
  String get devHapticLight => 'Leicht';

  @override
  String get devHapticMedium => 'Mittel';

  @override
  String get devHapticHeavy => 'Stark';

  @override
  String get devHapticSelection => 'Auswahl';

  @override
  String get devSampleCity => 'Lissabon';

  @override
  String get devSamplePlace => 'Torre de Belém';

  @override
  String get devVersion => 'Version';

  @override
  String get appBrandName => 'Out We Go';

  @override
  String get launchTagline => 'Gemeinsam Reisen planen.';

  @override
  String get devCitySceneSection => 'Animiertes Stadtbild';

  @override
  String get devCitySceneDay => 'Tag';

  @override
  String get devCitySceneSunset => 'Abend';

  @override
  String get devCitySceneNight => 'Nacht';

  @override
  String get devCitySceneNow => 'Jetzt';

  @override
  String get devCitySceneHint =>
      'Test für Reise-Titelbilder: gezeichnet statt Foto. Oben die große Karte (animiert), hier das kleine Listenbild (still). „Jetzt“ nimmt die Uhrzeit in der Stadt.';

  @override
  String get travelFriendsTitle => 'Reisefreunde unterwegs';

  @override
  String travelFriendWhere(String place, String date) {
    return '$place · bis $date';
  }

  @override
  String get travelShareTitle => 'Deinen Reisefreunden zeigen, wo du bist?';

  @override
  String travelShareBody(String city) {
    return 'Leute, mit denen du gereist bist, sehen $city und wann deine Reise endet, nie deinen genauen Standort. Ändern kannst du das in den Einstellungen.';
  }

  @override
  String get travelShareYes => 'Zeigen';

  @override
  String get travelShareNo => 'Lieber nicht';

  @override
  String get settingsShareTravel => 'Reisefreunden zeigen, wo ich reise';

  @override
  String get settingsShareTravelSubtitle =>
      'Ziel und Ende deiner laufenden Reise, für Leute, mit denen du gereist bist';

  @override
  String get travelMapFriends => 'Reisefreunde gerade';

  @override
  String get groupLocationShare => 'Standort teilen';

  @override
  String get groupLocationSharing => 'Standort geteilt';

  @override
  String get groupLocationTitle => 'Der Gruppe zeigen, wo du bist?';

  @override
  String get groupLocationBody =>
      'Solange die App offen ist, sehen die anderen dieser Reise deine Position auf der Reise-Karte, damit ihr euch wiederfindet. Gespeichert wird nur dein letzter Punkt, und das Teilen endet mit der Reise.';

  @override
  String get groupLocationYes => 'Teilen';

  @override
  String get groupLocationDenied =>
      'Erlaube den Standortzugriff, damit die Gruppe dich sieht.';

  @override
  String get groupLocationNow => 'gerade eben';

  @override
  String groupLocationMinutes(int minutes) {
    return 'vor $minutes Min.';
  }

  @override
  String groupLocationHours(int hours) {
    return 'vor $hours Std.';
  }

  @override
  String groupLocationOpen(String name) {
    return 'Weg zu $name';
  }

  @override
  String get tripDashToday => 'Heute';

  @override
  String tripDashDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String tripDashStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stopps',
      one: '1 Stopp',
    );
    return '$_temp0';
  }

  @override
  String get tripDashPacked => 'gepackt';

  @override
  String tripDashReady(int ready, int total) {
    return '$ready/$total startklar';
  }

  @override
  String get tripDashPhrasesPick => 'Sprache wählen';

  @override
  String get albumAddNote => 'Notiz';

  @override
  String get albumSaveAll => 'Alle Fotos sichern';

  @override
  String get albumSave => 'Foto sichern';

  @override
  String get albumPreparing => 'Fotos werden vorbereitet …';

  @override
  String albumUploadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos konnten nicht hochgeladen werden.',
      one: '1 Foto konnte nicht hochgeladen werden.',
    );
    return '$_temp0';
  }

  @override
  String get albumDeletePhoto => 'Foto löschen?';

  @override
  String get albumDeletePhotoBody => 'Es verschwindet für alle in der Reise.';

  @override
  String get albumWhichDay => 'Von welchem Tag sind die Fotos?';

  @override
  String get albumNoPhotos => 'Keine Fotos';

  @override
  String get tripStepsDoneSub => 'Alle Schritte erledigt';

  @override
  String planAssistantStep(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get planAssistantNext => 'Weiter';

  @override
  String get planAssistantBack => 'Zurück';

  @override
  String get planAssistantBuild => 'Plan erstellen';

  @override
  String get planAssistantSkip => 'Mit Vorschlag planen';

  @override
  String get planQPace => 'Wie viel soll pro Tag drin sein?';

  @override
  String get planPaceRelaxed => 'Entspannt';

  @override
  String get planPaceRelaxedBody => '2–3 Orte, viel Zeit pro Ort';

  @override
  String get planPaceBalanced => 'Ausgewogen';

  @override
  String get planPaceBalancedBody => '3–4 Orte am Tag';

  @override
  String get planPacePacked => 'Viel sehen';

  @override
  String get planPacePackedBody => '5–6 Orte, kürzer pro Ort';

  @override
  String get planQStart => 'Wann geht es morgens los?';

  @override
  String get planStartEarly => 'Früh';

  @override
  String get planStartEarlyBody => 'Ab 9:00';

  @override
  String get planStartNormal => 'Normal';

  @override
  String get planStartNormalBody => 'Ab 10:00';

  @override
  String get planStartLate => 'Ausschlafen';

  @override
  String get planStartLateBody => 'Ab 11:30';

  @override
  String get planQEdgeDays => 'Anreise- und Abreisetag?';

  @override
  String get planEdgeFull => 'Ganze Tage';

  @override
  String get planEdgeFullBody =>
      'Volles Programm vom ersten bis zum letzten Tag';

  @override
  String get planEdgeHalf => 'Halbe Tage';

  @override
  String get planEdgeHalfBody => 'Weniger Orte am ersten und letzten Tag';

  @override
  String get planQLunch => 'Mittagessen einplanen?';

  @override
  String get planLunchYes => 'Ja';

  @override
  String get planLunchYesBody =>
      'Ein Restaurant oder Café von der Wunschliste mittags auf dem Weg';

  @override
  String get planLunchNo => 'Nein';

  @override
  String get planLunchNoBody => 'Essen bleibt spontan';

  @override
  String get planTipTitle => 'Tipp';

  @override
  String get planTipDismiss => 'Tipp ausblenden';

  @override
  String get planTipApplied => 'Plan angepasst';

  @override
  String get planTipUndo => 'Rückgängig';

  @override
  String planTipClosed(String place, String weekday) {
    return '$place hat am $weekday geschlossen.';
  }

  @override
  String planTipMoveTo(String day) {
    return 'Auf $day verschieben';
  }

  @override
  String planTipFull(int count, String distance) {
    return 'Ganz schön voll: $count Orte, $distance zu Fuß.';
  }

  @override
  String planTipMoveOne(String place, String day) {
    return '$place auf $day legen';
  }

  @override
  String planTipUnbalanced(int count, String day, int otherCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hier sind nur $count Orte',
      one: 'Hier ist nur 1 Ort',
      zero: 'Hier ist nichts geplant',
    );
    return '$_temp0, $day hat $otherCount.';
  }

  @override
  String planTipBalance(String place) {
    return '$place übernehmen';
  }

  @override
  String planTipLongWalk(String from, String to, int minutes) {
    return 'Von $from nach $to sind es $minutes Min. zu Fuß.';
  }

  @override
  String get planTipReorder => 'Kürzere Reihenfolge';

  @override
  String planTipQuiet(String place, int minutes) {
    return 'Ein ruhiger Tag. $place ist $minutes Min. entfernt und noch nicht eingeplant.';
  }

  @override
  String planTipQuietEmpty(String place) {
    return 'Noch nichts geplant. $place von der Wunschliste würde passen.';
  }

  @override
  String get planTipAdd => 'Hinzufügen';

  @override
  String get planTipQuietSearch =>
      'Ein ruhiger Tag mit einem Ort. Da ist noch Platz für mehr in der Nähe.';

  @override
  String get planTipSearch => 'Orte suchen';

  @override
  String planTipUnplanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ideen von der Wunschliste sind',
      one: '1 Idee von der Wunschliste ist',
    );
    return '$_temp0 noch nicht im Plan.';
  }

  @override
  String get planTipPlanIn => 'Einplanen';

  @override
  String get planAssistantEdit => 'Plan-Einstellungen';

  @override
  String tripDayStops(int stops) {
    String _temp0 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops Stopps',
      one: '1 Stopp',
      zero: 'Keine Stopps',
    );
    return '$_temp0';
  }

  @override
  String get onb2WelcomeTitle => 'Plant die Reise. Nicht den Gruppenchat.';

  @override
  String get onb2WelcomeLine1 => 'Orte gemeinsam swipen.';

  @override
  String get onb2WelcomeLine2 => 'Lieblingsorte werden zum Tagesplan.';

  @override
  String get onb2WelcomeLine3 => 'Kosten teilen, ohne Rechnen.';

  @override
  String get onb2LetsGo => 'Los geht\'s';

  @override
  String get onb2HaveInvite => 'Ich habe einen Einladungscode oder Account';

  @override
  String get onb2Skip => 'Überspringen';

  @override
  String onb2StepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onb2CityTitle => 'Wohin soll es zuerst gehen?';

  @override
  String get onb2CitySubtitle => 'Dort öffnen wir die App. Jederzeit änderbar.';

  @override
  String get onb2CitySearchHint => 'Stadt suchen';

  @override
  String get onb2CityNotSure => 'Noch keine Ahnung';

  @override
  String get onb2CityNotSureSub => 'In der Nähe starten oder später wählen';

  @override
  String get onb2CityNoMatches => 'Keine passende Stadt in der Startliste';

  @override
  String get onb2CardHeader => 'ERSTE SEITE';

  @override
  String get onb2CardFallbackCity => 'Dein erster Halt';

  @override
  String get onb2CardStampCaption => 'Deins, sobald du da bist.';

  @override
  String onb2CommitTitleCity(String city) {
    return 'Bereit für $city?';
  }

  @override
  String get onb2CommitTitleGeneric => 'Bereit zum Entdecken?';

  @override
  String get onb2HoldHintIdle => 'Gedrückt halten';

  @override
  String get onb2HoldHintActive => 'Weiter halten';

  @override
  String get onb2HoldHintRetry => 'Etwas länger halten, oder unten tippen';

  @override
  String onb2TapFallbackCity(String city) {
    return 'Oder tippen, um $city zu entdecken';
  }

  @override
  String get onb2TapFallbackGeneric => 'Oder tippen zum Starten';

  @override
  String onb2HoldSemanticsCity(String city) {
    return '$city entdecken';
  }

  @override
  String get onb2HoldSemanticsGeneric => 'Entdecken starten';

  @override
  String onb2StampPageTitleCity(String city) {
    return 'Dein $city-Stempel wartet';
  }

  @override
  String get onb2StampPageTitleGeneric => 'Dein erster Stempel wartet';

  @override
  String onb2StampPageBodyCity(String city) {
    return 'Plane eine Reise nach $city und checke vor Ort ein: Dann landet der Stempel in deinem Stempelheft.';
  }

  @override
  String get onb2StampPageBodyGeneric =>
      'Plane eine Reise und checke vor Ort ein: Jede Stadt bringt einen Stempel in dein Stempelheft.';

  @override
  String get onb2StampLabelFallback => 'ERSTER HALT';

  @override
  String get onb2InviteSheetTitle => 'Reise beitreten oder anmelden';

  @override
  String get onb2InviteSheetSubtitle =>
      'Du hast einen Code von Freunden? Gib ihn ein, nach der Anmeldung bringen wir dich zur Reise.';

  @override
  String get onb2InviteContinue => 'Weiter mit Code';

  @override
  String get onb2InviteOr => 'oder';

  @override
  String get onb2InviteCodeInvalid =>
      'Einladungscodes haben 6 Buchstaben oder Zahlen.';

  @override
  String get onb2InvitePreviewNote =>
      'Vorschau: Nichts gespeichert, keiner Reise beigetreten.';

  @override
  String profileSince(String date) {
    return 'Reist seit $date';
  }

  @override
  String get profileCollection => 'Deine Sammlung';

  @override
  String profileFavoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Orte gespeichert',
      one: '1 Ort gespeichert',
      zero: 'Noch keine Orte gespeichert',
    );
    return '$_temp0';
  }

  @override
  String get profileMapSubtitle => 'Wo du schon warst';
}
