# Changelog

One entry per pull request into `main`, newest first: what changed and why,
in two or three sentences. Every PR adds its own entry at the top of the
list in the same PR (the number is known once the PR is open). Details
are in the PR on GitHub (`hamid319/App`).

## #42 · chore(ios): prepare build 4 and TestFlight uploads with fastlane

The first App Store release is iPhone only: the xcconfig files set the
device family, so nobody's local signing in `project.pbxproj` is touched.
The camera prompt now also names receipt scanning, and the build number is 4.
`fastlane beta` (in `ios/`) builds and uploads to TestFlight with an App Store
Connect API key that stays outside the repo.

## #41 · feat(auth): animated green head for login and register

Login and registration share an animated green header with the travel duck,
side-by-side provider buttons on iOS and the app’s standard controls.
Switching forms keeps the email address and clears the password. The guest
profile explains what stays with the account, and password reset uses the same header style.

## #40 · fix(home): make the Discover interest chips act like tabs

The category chips under the Discover headline now pick one category at a
time, like tabs, instead of adding categories on top of each other. Tapping
the active chip or "All" clears the filter; several at once stay in the
filter sheet.

## #37 · fix(profile): hold up at the largest text size
At the largest iOS text size the duck card's rows ran off the card and
the avatar initial was clipped. The profile now clamps text to 1.5x like
the onboarding, those rows wrap, and avatar initials no longer scale.

## #36 · feat(profile): calmer profile that matches the trips tab
The profile's dark travel ID and three loud wallet cards did not fit the
rest of the app. Now the name sits straight on the page, the duck card is
the one big element with trips, cities and countries at its foot, and the
stamps, favourites and map are rows like the trips tab's next steps.

## #35 · docs: Apple token revoke tested (9.6 done)
Deleting an account that signed in with Apple must revoke the Apple token
(App Store 5.1.1(v)). The code and the Firebase code flow were already in
place; a test on a real iPhone removed Out We Go from "Sign in with
Apple", so `POSSIBLE_ERRORS.md` 9.6 is done. Docs only.

## #34 · docs: location declared in both stores
The group location feature stores a member's exact position under their
user id, so App Store Connect now marks precise location as linked to the
user; Play's Data safety already declared it. `POSSIBLE_ERRORS.md` 9.9 is
done. Docs only.

## #33 · docs: iOS push tested on a real iPhone
A test push from the Firebase console reached a real iPhone. It also
needed Push Notifications on the App ID at Apple and a first signing in
Xcode (the command line reports "No Accounts"); `CLAUDE.md` now says so
and moves iOS push from the open items to the status. Docs only.

## #32 · iOS push: APNs entitlement, background mode, token wait (2026-12-20)
iOS gets pushes now: an APNs key is in Firebase (development and
production), and the repo has the `aps-environment` entitlement and the
remote-notification background mode. `PushService.register` waits up to
10 s for the APNs token instead of giving up at once. Not yet tested on a
real iPhone (2026-12-20).

## #31 · Design fixes: day map, push prompt, picker, VoiceOver (2026-12-20)
The day map keeps its pins clear of the Mapbox logo (the sheet opens at
52 %), the walking route touches the pins, the sheet is nearly opaque and
the glass back button has a shadow. The push permission prompt waits until
the new-trip celebration is closed, the date range picker has a readable
status bar, one-word place names stay on one line, and the swipe buttons
are proper VoiceOver buttons. This PR also starts this changelog.

## #30 · city-import: readable English and German place names (open)
Places from OpenStreetMap without an English or German name showed their
local script (23 cities, most of all Tokyo, Bangkok and Athens);
`tools/city-import/src/names.ts` now picks the first Latin name (OSM
tags, Wikidata label, romanized tags, else a transliteration), and
Overpass falls back to mirror servers. Athens, Dubai and Singapore are
re-published; the other 20 cities still need a re-collect and publish.
Not merged when this entry was written: fix it here if that changes.

## #29 · Design system: one toast, Hugeicons, design rules (2026-12-14)
Every message is one `AppToast` (41 SnackBars replaced), Hugeicons is the
one icon set through `AppIcon`, and spacing and radii follow the 4-pt grid
(radii 8/12/16/24). The rules are written down in `docs/design-system.md`.

## #28 · Discover follows the ongoing trip, pinned trip bar (2026-12-12)
During a trip, Discover switches once to the trip's city; a city picked
afterwards stays. The trip screen keeps back, name and tabs pinned at the
top once the cover scrolls away, and "Add to trip" is the main button on a
place.

## #27 · Drawn, animated city pictures as trip covers (2026-12-12)
Each of the 25 curated cities has an animated flat illustration
(`common/widgets/city_scene*.dart`) used as the trip cover, with the sky
following the local time. It costs no reads or downloads; other cities
keep their photo.

## #26 · Sticker logo, 3D duck moments, launch intro (2026-12-10)
New flat duck "sticker" logo for the app icon, splash, website and invite
page, generated by `tool/brand_assets_test.dart`. The 3D duck stays the
mascot, and an animated launch intro (`app/launch_intro.dart`) plays for
about 3 s.

## #25 · Onboarding animations, app version, hidden dev page (2026-12-08)
The onboarding pages got animated scenes without people (swipe deck, day
plan map, receipt split). Settings shows the app version; a long press on
it opens the hidden `/dev` preview page.

## #24 · Terms of use, consent, block people in reviews (2026-12-08)
For App Store guideline 1.2: terms of use on outwego.de, consent text at
sign-in, and "Hide this person's reviews" next to Report. Blocked people
live in `users/{uid}/moderation/blocked` and are filtered on the device.

## #23 · HIG polish on iOS, Material touches on Android (2026-12-06)
Costs show money owed to you in green, Discover shelf headers look like
the App Store, disabled swipe buttons are grey, and 9 confirmations use
the adaptive `confirm_dialog.dart`.

## #22 · Android release signing with the Play upload key (2026-12-05)
Release builds are signed with the upload key from `android/key.properties`
(falls back to the debug key without it). The Google services plugin was
updated and `google-services.json` got the OAuth clients for Play builds.

## #21 · Guided trip overview and onboarding fixes (2026-11-29)
The trip's Overview tab shows the steps in order (swipe, wishlist, day
plan) with one button for the step that is due, and the empty map explains
what will appear. The icon row was removed to reduce clutter.

## #20 · Sign in with Google and Apple, rename to Out We Go (2026-11-29)
The app, Dart package and platform names became Out We Go (`outwego`).
Google (iOS + Android) and Apple (iOS) sign-in were added; a guest is
linked in place and keeps their data, and account deletion re-confirms
with the provider.

## #19 · App ID com.hozanstudio.outwego (2026-11-27)
The Android application ID and the Firebase apps moved to
`com.hozanstudio.outwego`. Each developer sets the iOS bundle ID and team
locally in Xcode (`project.pbxproj` stays uncommitted).

## #18 · Read receipts on the device instead of Gemini (2026-11-21)
Receipt scanning uses Apple Vision on iOS and ML Kit on Android, parsed in
`receipt_parser.dart`, because the Gemini terms exclude apps used by
under-18s. Nothing is uploaded or billed.

## #17 · Accurate privacy info and a full GDPR policy page (2026-11-21)
The in-app privacy text now matches what the app does (OSM, Wikidata and
Commons, not Google). A full GDPR policy is on the web at `/datenschutz`
and `/privacy`.

## #16 · Re-check POSSIBLE_ERRORS against the code (2026-11-22)
Docs only: every open entry in `POSSIBLE_ERRORS.md` was checked against the
code and marked fixed, obsolete, partial or still open.

## #15 · Clean white look, travel map, reworked suitcase (2026-11-22)
A clean white look with a rebuilt trips tab, a world travel map of visited
cities (`/travel-map`) and a reworked 3D suitcase. A city's places are kept
on the device for 24 h, so the app starts without Firestore reads.

## #14 · Remove PlacePhotoUrlBuilder (2026-11-15)
The old Google test places were deleted from Firestore, so the Google photo
URL builder went too; photos come only from `place.imageUrls`.

## #13 · Next steps under the upcoming trip (2026-11-15)
Under the next trip the trips tab lists next steps: set the dates, invite
friends, swipe places, start the packing list. No extra reads: swipe and
packing are plain links.

## #12 · Tidier settings page (2026-11-15)
Settings got consistent chevrons, the sections General, Legal and Account,
and the home city removal moved into the city picker.

## #11 · Performance, privacy fix, Crashlytics and CI (2026-11-15)
Faster start and fewer reads (trip covers, image cache, prefetching).
`/users` became owner-only, with members reading `publicProfiles/{uid}`;
Crashlytics reports release errors, and CI runs analyze, tests and the
rules tests.

## #10 · Scan receipts and split them line by line (2026-11-08)
Receipts are scanned on the costs screen, each member claims their lines
in `groups/{g}/claims/{uid}`, and the rest is shared
(`common/utils/expense_split.dart`). The scan first used Gemini; #18
replaced it.

## #9 · Phrasebook, photo translation, trip shortcuts (2026-11-08)
A phrasebook with 25 phrases in 20 languages (`assets/phrases/phrases.json`,
no reads), spoken by the device voices, with flashcard practice. "Translate
a photo" opens Google Translate.

## #2, #3, #5, #6, #7, #8 · Closed, merged directly (2026-10-27)
These PRs were closed; their work reached `main` through the
`release/stabilize` branch: guest mode and English/German (#2), the design
refresh with tokens and dark mode (#3), the curated city import
`tools/city-import` (#5), password reset (#6), the ticket-and-stamp design
with the home feed (#7), and shared trips with the Apple HIG look (#8).
#4 (review fixes for the old city pipeline) was closed without merging;
the batch import of #5 replaced that pipeline.

## #1 · Mock data, remove from favorites, swipe fixes (2026-05-04)
The early prototype: more mock places, removing favorites, and fixes for
swipe auto-advance and a Riverpod build error.
