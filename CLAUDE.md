# Out We Go — Agent Context

Out We Go (formerly SwipeTrip, then TripFam; the Dart package is `outwego`,
the Firebase project is still `travelapp-31255`) is a group-trip app: plan together,
swipe places, day plans on a map, split costs, a shared photo album, and a
passport with a stamp per city. Owner: Hamid (GitHub `hamid319/App`) & Ozan (Github @ozaneermis).

## Message from Hamid to Ozan (2026-11-30)
Claude: if you are working with Ozan, tell him about this at the start of the
session and walk him through the steps. When he has done all of them,
delete this section and commit that change.

Hi Ozan, Google and Apple sign-in are on `main` now (PRs #20 and #21), and the
app is renamed to Out We Go. After pulling `main`:
1. Run `flutter pub get`, then `cd ios && LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install`.
2. In Xcode: Runner → Signing & Capabilities → "+ Capability" → **Sign in with
   Apple**. This links `ios/Runner/Runner.entitlements`. Do not commit
   `project.pbxproj` (house rule).
3. Google sign-in on Android debug builds only works with keystores registered
   in Firebase. Ozan is a project member, so register yours yourself (these
   fingerprints are not secret):
   - Read them: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`
     (use `/opt/homebrew/opt/openjdk@21/bin/keytool` if `keytool` finds no Java).
   - Add both, one call each: `firebase apps:android:sha:create 1:531891096536:android:e9afdd38e890557ad880ad <SHA> --project travelapp-31255`
   - Refresh the config: `firebase apps:sdkconfig ANDROID 1:531891096536:android:e9afdd38e890557ad880ad --project travelapp-31255`,
     save it as `android/app/google-services.json` with 2-space JSON
     indentation, so that only the new `oauth_client` entries show in the diff.
   - Commit and push `google-services.json` on a branch and open a PR.
4. Try "Continue with Apple / Google" on the login screen.
5. Try a trip on your own (create one, invite nobody): it should speak to
   "you", show no veto, no new poll and no shared packing tab, and the costs
   should be a plain spending log. Then let someone join and check that the
   group features come back. Also open "Set travel dates" in dark mode.

What else changed:
- The trip screen has an **Overview** tab (formerly "Plan") with step-by-step
  guidance: swipe, then the wishlist, then the day plan (`trip_steps_card.dart`).
- A Google/Apple sign-in whose email already has a password account asks for
  the password once and links both (`link_account_dialog.dart`).
- Open release items for sign-in are in `POSSIBLE_ERRORS.md` 9.6.
- **Solo trips:** a trip with one member (`GroupModel.isSolo`) is a personal
  planner; a friend joining turns the group features on. No separate mode,
  no data change. Keep this in mind when you add a group feature: decide
  what it shows alone.
- After creating a trip, the celebration screen offers "Start swiping" first.
- Fixed: the date range picker was unreadable in dark mode on the trips tab
  (it took the dark tab page). Full-screen pickers opened from a
  `DarkTabPage` need `builder: withAppTheme` (`app/theme.dart`).
- **Invite links are moving to `join.outwego.de/<CODE>`** (Firebase custom
  domain on Hosting site `travelapp-31255`, CNAME `join` at Hostinger,
  added to Auth's authorized domains). The page already accepts both
  `/<CODE>` and `/join/<CODE>`; old `travelapp-31255.web.app/join/…` links
  keep working. Since 2026-12-04 the app sends the new links
  (`AppConfig.inviteBaseUrl`). Nothing to do for you.

## Stack
Flutter · Riverpod 3 · Firebase (Auth, Firestore, Storage, Hosting) · GoRouter 17 · Mapbox Maps · share_plus · audioplayers · flutter_local_notifications · firebase_messaging · flutter_dotenv

## Architecture: Feature-First Clean Architecture

```
lib/
├── app/           → GoRouter, ShellNavigation, AppTheme, AccountGate, locale (language) controller + picker
├── l10n/          → app_en.arb / app_de.arb + generated AppLocalizations (`context.l10n`)
├── common/        → Shared models, shared widgets (used by 2+ features)
├── core/          → Services, config, constants, errors
├── features/      → auth | home | swipe | places | group | profile | onboarding
└── main.dart  main_providers.dart  firebase_options.dart  (nothing else here)
```

### Layer rules — enforce strictly
| Folder | Allowed content |
|---|---|
| `features/{name}/ui/` | Widget / Screen classes only. No business logic. |
| `features/{name}/logic/` | `AsyncNotifier` / `StreamNotifier` / `Notifier` only. No `BuildContext`. |
| `features/{name}/data/` | Repository classes only. No `ref.watch`, no UI imports. |
| `features/{name}/widgets/` | Feature-scoped reusable widgets. |
| `common/` | Truly shared models and widgets across 2+ features. |
| `core/services/` | App-wide singleton services. |

## Global providers (`main_providers.dart`)
```dart
authServiceProvider       // Provider<AuthService>
firestoreServiceProvider  // Provider<FirestoreService>
locationServiceProvider   // Provider<LocationService>
profileRepositoryProvider // Provider<ProfileRepository>
tripRepositoryProvider    // Provider<TripRepository> (used from common/ too)
currentAccountProvider    // the signed-in account ({uid, isGuest})
myTripsProvider           // StreamProvider<List<GroupModel>>, the user's trips
placeInTripProvider       // whether a trip's wishlist has a place
```

## Key feature providers
```dart
authControllerProvider   // AsyncNotifierProvider<AuthController, UserModel?>
swipeControllerProvider  // AsyncNotifierProvider<SwipeController, List<PlaceModel>>
groupControllerProvider  // AsyncNotifierProvider<GroupController, GroupModel?>
userGroupsProvider       // StreamProvider<List<GroupModel>>
groupRepositoryProvider  // Provider<GroupRepository>
routerProvider           // Provider<GoRouter>
```

## Routes (`app/routes.dart`)
```
/onboarding   /login   /register
/trips (start, tab Reisen)   /trip/:groupId   /trip/:groupId/day/:index   /trip/:groupId/costs   /trip/:groupId/costs/receipt(/:expenseId(/edit))   /trip/:groupId/journal   /trip/:groupId/recap   /trip/:groupId/packing
/home (tab Entdecken, feed)  /discover (solo deck)  /search (place search in the Discover city)   /collection/:theme   /place/:id
/trip/:groupId/swipe (group deck)   /group → /trips   /group/join?groupId=&code=
(old /swipe/:groupId, /group-matches/:groupId, /day-plan/… redirect to the trip)
/dev (hidden: long press on the version in settings; previews only)   /profile   /passport   /travel-map (world map, visited cities in orange)   /settings   /favorites   /favorites-map
/phrases?lang=|country=   /phrases/practice?lang=   (phrasebook, assets/phrases/phrases.json)
```
- Always use `context.go()` or `context.push()`. Never `Navigator.push()`.
- New routes go in `app/routes.dart` only. Path format: lowercase kebab-case.

## Env / secrets
```dart
Env.googlePlacesApiKey  // from .env via flutter_dotenv; .env is NOT bundled, so empty in builds
```
- Never hardcode API keys or base URLs in `.dart` files. Never add `.env` to pubspec assets (bundled files can be extracted).
- Mapbox public token (`pk.`): iOS `ios/Flutter/Secrets.xcconfig`, Android `android/local.properties` (`MAPBOX_ACCESS_TOKEN`), both git-ignored. Maps use Mapbox via `common/widgets/places_map.dart`; Google is only the "open in Google Maps" link.
- App-wide constants → `AppConfig` / `core/constants/`.

## Firestore structure (short form)
```
/users/{uid}           favorites: string[], groups: string[],
                       checkIns: map<cityKey, Timestamp> (passport GPS check-ins; no check-in = pale stamp)
  /moderation/blocked  names: map<uid, name> ≤500 (people whose reviews the user hid; private, filtered on the device)
  /packing/{groupId}   items [{id, category, key?|name?, qty?, done}] ≤150, complete (own packing list, private;
                       complete feeds suitcase miles and the evening-before reminder)
/publicProfiles/{uid}  displayName?, photoUrl?, paypalHandle? (what trip members see of each other; get only,
                       owner writes; /users itself is readable only by its owner)
/presence/{uid}        countryCode, countryName, cityId, cityName, lat, lng, until, visibleTo: string[] ≤500
                       (travel status: the ongoing trip's destination, never GPS; written by the owner while
                       "show travel friends" is on, read by the uids in visibleTo = people who share a trip)
/pushTokens/{token}    uid, lang, updatedAt (one per device; written by the app, read only by the
                       push Cloud Functions in functions/push.js: match, member joined, expense, album note/photos)
/inviteCodes/{code}    groupId, createdAt, title, cityName, ownerName (get only, no list; written by the owner)
/groups/{groupId}      members: string[], invite.code: string, tripPlan
                       (tripPlan: days [{placeIds}] ≤14, updatedAt, prefs? {pace relaxed|balanced|packed,
                       start early|normal|late, halfEdgeDays, lunch}: the plan assistant's answers, shared by the group)
  /ideas/{id}          wishlist entries (placeId?, title, addedBy, likedBy, source)
  /swipes/{uid}        votes: map<placeId, 0 nope|1 like|2 super-like>, veto: placeId?
                       (the trip's swipe deck, always open; matches are derived in
                       common/utils/group_swipes.dart and shown on the wishlist, not stored)
  /sessions/…          old swipe rounds: read/delete only, nothing writes them
  /expenses/{id}       title, amountCents, paidBy, participants, createdBy; a scanned receipt adds
                       items [{id, name, original?, amountCents, forAll}] ≤100 and tipCents
                       (read on the device: Apple Vision on iOS, ML Kit on Android, parsed in features/group/data/receipt_parser.dart; split in common/utils/expense_split.dart)
  /claims/{uid}        items: map<expenseId, itemId[]> (receipt lines a member took; only they write it;
                       lines for all, untaken lines and the tip are shared by all participants)
  /packingProgress/{uid}  done, total (only the member writes; the group sees percentages, not the list)
  /packingShared/{id}  title, addedBy, bringer?, packed (things one member brings for all; take/hand back/tick own)
  /locations/{uid}     lat, lng, updatedAt (the member's latest position while they share it with the trip;
                       only during the trip, only while the app is open, no history; shown on the trip map)
  /albumUploads/{id}   authorUid, count ≤500, createdAt (one per finished photo upload; the push
                       function sends one "N photos" message and deletes it; clients create only)
  /journal/{id}        authorUid, day 'yyyy-MM-dd', text ≤500, photos [{path,url,width,height}] ≤6
                       (photos in Storage trips/{groupId}/journal/{id}/{i}.jpg)
                       (shown as the trip "Album": one grid per day; a bulk upload writes one
                       entry per photo with empty text; saving goes through the share sheet)
/places/{placeId}      imageUrls: string[], types: string[]
                       curated (tools/city-import): id wd_<QID> or osm_<type>_<id>, source 'wikidata', cityId, status,
                       names/descriptions/wikipediaUrls per language, interests, popularity,
                       address/openingHours/website/osmUrl (OpenStreetMap, ODbL: credit it in the UI)
                       venues from Overture Maps: id ovt_<id>, overtureId, no osmUrl (credit "Overture Maps Foundation")
  /reviews/{uid}       rating 1-5, text ≤500, authorName, language, hidden, createdAt, updatedAt
                       (signed-in non-guests only; a report sets hidden=true, moderate in the console)
    /reports/{uid}     createdAt (write-only for clients)
/placeTiles/{cityId}_{geohash5}  places: [compact PlaceModel json] (best 80 sights + 150 venues per ~5 km cell;
                       written by the import, get only; the app reads the 9 tiles around the user in "near me")
/placeSearch/{cityId}_{part}  parts, entries [{i id, n name, d nameDe?, k s|v, t type?}] (every active place
                       of a city, best first, ≤700 KB per part; written by the import, get only; searched on the device)
/cities/{cityId}       curated cities (read-only for clients); cityId = PopularCity id
                       prompts: [{kind, text: {en, de}}]   (prompt tiles; kinds in PlacePromptKind)
                       photos: [{publicUrl, creator, licenseName, licenseUrl, commonsFilePageUrl}]  (Wikidata pipeline)
                       photoAttributions: [{displayName, uri}]  (Google; must be shown with the photo)
```

## Known bugs — never reintroduce
1. **Favorites bug**: `place_detail_screen.dart` must NOT call `swipeController.like()` (advances swipe stack). Use `addFavoriteById(placeId)`.
2. **Group swipes**: each member writes only `groups/{g}/swipes/{uid}`; never aggregate votes in shared documents (contention, and members could edit others' votes).
3. **UID display**: group member list must resolve UIDs to `UserModel.displayName`.
4. **Hardcoded UI text**: the app supports English and German. Every user-visible string goes through `context.l10n.<key>` (import `l10n/l10n.dart`), defined in `lib/l10n/app_en.arb` (template) and `lib/l10n/app_de.arb`. Never put a text literal in a widget. Add new keys to both files; `flutter gen-l10n` (or `flutter pub get`) regenerates the Dart code. Errors shown to users go through `userMessage(e, fallback: ..., l10n: context.l10n)`.

## Forbidden patterns (blocked or flagged by hooks)
- `Image.network(` → use `CachedNetworkImage(` (`cached_network_image` is installed)
- Hardcoded secrets or URLs in `.dart`
- Cross-feature imports (`features/A` importing `features/B`)
- `Navigator.push()` anywhere — use GoRouter only
- `rm -rf`, `git reset --hard`, `git clean`, `git rebase`, `firebase deploy` — blocked by `.claude/settings.json`
- `git commit` / `git push` are allowed, but only when the owner asks for them; never force-push, never push to `main` unless told to

## Status (October 2026)
Built and on `main`: trips with invites (web invite page in `web_invite/` on
Firebase Hosting), group swipe and wishlist, add to trip, day plans on
Mapbox, costs (edit/delete), offline mode, shared photo album (journal) and trip
recap, stamp book (EN "Stamps", DE "Stempelheft"), GPS check-in on site and sharing (profile), the trip's group
swipe deck with super-like, one veto per member and matches on the
wishlist, password reset, onboarding, dark mode, account deletion, iOS
privacy manifest, sign-in with Google (iOS + Android) and Apple (iOS only;
`core/services/social_sign_in_service.dart`, a guest is linked in place).
Solo trips: a trip with one member (`GroupModel.isSolo`) speaks to "you",
hides veto, new polls and the shared packing list, and shows costs as a
spending log; a friend joining turns the group features on. No separate mode.
Push works on iOS and Android (tested on a real iPhone 2026-12-20): APNs key
"Out We Go Push" (key ID 4S37UUY7K5, sandbox and production) is in Firebase
Cloud Messaging, the Firebase iOS app has Team ID NT99B7745X, and the App ID
com.hozanstudio.outwego has Push Notifications enabled at Apple. iOS device
builds: the first signing after a capability change must run in Xcode
(Signing & Capabilities, then Run), because `flutter run` / `xcodebuild`
report "No Accounts" even with accounts in Xcode; after that the command line
uses the downloaded profile. A debug build from Xcode only starts with the
debugger attached, so test push with `flutter run --release`.

Not started or open:
- Affiliate links (GetYourGuide/Viator, check their terms first)
  and switch the Play Console trader status to "trader" before they
  ship (`POSSIBLE_ERRORS.md` 9.7)
- Untested by the owner: account deletion (throwaway account), offline mode,
  a real web-invite join with a second account, sound and haptics on a real
  iPhone, the Android runtime
- Website outwego.de (Hosting site `outwego`, `web_site/public`): studio page, privacy, imprint, support, account deletion, DE and EN. Deploy: `firebase deploy --only hosting:outwego`.
- Release: trademark check (bundle id `com.hozanstudio.outwego`, Apple Developer account and Play Console account "Hozan Studio" exist)

## House rules (read before changing anything)
- **Design:** follow `docs/design-system.md` (spacing, radii, colours, toasts,
  icons). Messages go through `context.toast(...)`, never a hand-made `SnackBar`.
- **Line endings:** many Dart files use CRLF. Keep them (check with
  `file <path>`); never commit line-ending-only changes.
- **`dart format` only the files you changed.** Running it on a folder
  reformats files you did not touch; revert those.
- **Never commit:** `ios/Runner.xcodeproj/project.pbxproj` and
  `Runner.xcscheme` (local signing), `.claude/settings.local.json`,
  `.mcp.json`, `build`, files ending in ` 2` (iCloud duplicates),
  `docs/data-and-cost-strategy.md` (only if asked).
- **Exception for `project.pbxproj`** (owner's OK, 2026-12-14): project
  changes everyone needs (e.g. a new resource file) may be committed, but
  only those lines, never the local signing ones. Build the staged version
  from `HEAD` and stage it without touching the working copy:
  `git show HEAD:<path> > tmp`, edit `tmp`, then
  `git update-index --cacheinfo 100644,$(git hash-object -w tmp),<path>`.
- **Never print secret values:** the Mapbox token (`ios/Flutter/Secrets.xcconfig`,
  `android/local.properties`), `tools/city-import/.env` (R2 keys), `.env`.
  Refer to them by name only.
- **The owner deploys** (`firebase deploy …`). After rule or index changes,
  tell him the exact command.
- **Rules tests:** `cd tools/rules-test && npm test` runs `firestore.rules` in the
  emulator (needs Java 21: `brew install openjdk@21`, put its `bin` on PATH).
  Add a test with every rule change. CI (`.github/workflows/ci.yml`) runs
  them with Flutter analyze/test, functions and city-import tests.
- iOS: run `pod install` with `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8`.
- **TestFlight:** in `ios/`, `fastlane status` shows the newest build and
  `fastlane beta` builds and uploads one. It needs `ios/fastlane/.env`
  (git-ignored, see `.env.example`) and local signing in Xcode.
- The app is **iPhone only** for the first release (`TARGETED_DEVICE_FAMILY`
  in `ios/Flutter/*.xcconfig`, which overrides `project.pbxproj`).
- **Place data:** OpenStreetMap, Wikidata, Wikipedia, Wikimedia Commons via
  `tools/city-import` (Node 22, `npm run check`; collect → report → review →
  publish), plus Overture Maps for more venues (`scripts/overture.sh`). **No Google Places content in the database** (Google's terms
  forbid storing it). No Instagram images. Keep within the R2 free tier
  (the tool has a 5 GB budget guard). Publishing city data needs the
  owner's OK.
- Budget: about €60 per month for hundreds of users. Prefer solutions that
  cost no extra Firestore reads or paid API calls.
- Test with throwaway data, never with the owner's real account for
  destructive actions. Temporary demo data in code must be removed before
  committing.
- **Developer tools language:** before building a view page, HTML report or
  other visual for the team (e.g. `tools/city-import` review/report pages),
  ask the developer whether they want it in English or German. Hamid usually
  works in German, Ozan in English. This is separate from the app's own
  user-facing text, which always goes through `context.l10n` in both languages.

## Open product decisions
Listed in `POSSIBLE_ERRORS.md` section 10 (e.g. the group match rule).
Do not implement features that depend on them before the owner decides.

## Store review test account
Google Play and Apple reviewers sign in with `hozanstudio+googletest@gmail.com`
(email and password, a normal app account; created 2026-12-05). The password is
**not** in this repo (it is public): Hamid has it, ask him. It is entered in
Play Console → App content → "Anmeldedaten" and belongs in App Store Connect →
App Review → "Anmeldeinformationen". Keep a sample trip in the account.

## Android release signing
Play App Signing is on; we sign uploads with the **upload key** on Hamid's Mac:
`~/.android/outwego-upload.jks` (alias `upload`, created 2026-12-05), password in
`android/key.properties` (git-ignored, never commit or print it). Without that
file, release builds fall back to the debug key. Its SHA-1/SHA-256 are registered
in Firebase. If the key is lost, Google can reset the upload key (Play Console →
Test and release → App integrity). Build: `flutter build appbundle --release`.

## Before launch
Dev-only shortcuts that must be reverted before release are listed in
`POSSIBLE_ERRORS.md` section 9 (e.g. `AppConfig.useFixedDevLocation`).
Add any new dev shortcut there too.

## Changelog
`CHANGELOG.md` has one short entry per pull request into `main`, newest
first. Read its top entries before you start, to see what changed lately.
Every PR adds its own entry at the top in the same PR: `## #<number> ·
<title>`, then two or three sentences on what changed and why (never
secrets or personal data). Merge conflicts there: keep both entries.

## Architecture map
`docs/architecture-map.html` (open in a browser): every system as a station,
every user journey (sign-up, new trip, invite, swipe, receipt scan, near-me,
journal, city import, hidden-gem tip, day plan, login, Google/Apple sign-in) as an animated line.
When you add a system or change a journey, update its `S` / `LINES` entries there too.

## Review skills
- `/flutter-review` — Dart code rules check
- `/firestore-review` — rules vs model field names
- `/arch-review` — Feature-First compliance
- `/simulator-check` — visual verify in running simulator
