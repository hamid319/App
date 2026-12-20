import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/place_model.dart';
import 'package:outwego/features/home/logic/city_tip_controller.dart';
import 'package:outwego/features/home/logic/home_feed_controller.dart';
import 'package:outwego/features/home/ui/home_screen.dart';
import 'package:outwego/features/home/widgets/place_ticket_tile.dart';
import 'package:outwego/features/swipe/logic/discover_preferences_controller.dart';
import 'package:outwego/features/swipe/logic/swipe_controller.dart';
import 'package:outwego/l10n/l10n.dart';

final _place = PlaceModel(
    id: 's',
    name: 'Brandenburger Tor',
    types: const ['museum'],
    lat: 0,
    lng: 0);

class _Preferences extends DiscoverPreferencesController {
  @override
  Future<DiscoverPreferences> build() async => const DiscoverPreferences();
}

class _Deck extends SwipeController {
  @override
  Future<List<PlaceModel>> build() async => [_place];
}

class _Banner extends CityTipBannerController {
  @override
  bool build() => false;
}

void main() {
  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('Place grid adapts at ${scale}x without losing the category',
        (tester) async {
      tester.view.physicalSize = const Size(375, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
              size: const Size(375, 700), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
              body: Builder(
                  builder: (context) => GridView(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: placeTicketGrid(context),
                        children: [
                          for (var i = 0; i < 2; i++)
                            PlaceTicketTile(
                                place: _place, subtitle: 'Museum', hero: false),
                        ],
                      ))),
        ),
      ));
      final tiles = find.byType(PlaceTicketTile);
      final sameRow =
          tester.getTopLeft(tiles.first).dy == tester.getTopLeft(tiles.last).dy;
      expect(sameRow, scale == 1);
      if (scale > 1) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text('Brandenburger Tor').first,
        );
        final word = paragraph.getBoxesForSelection(
          const TextSelection(
              baseOffset: 0, extentOffset: 'Brandenburger'.length),
        );
        expect(word, hasLength(1));
        expect(paragraph.textScaler.scale(15), greaterThan(15));
      }
      expect(tester.getSize(find.text('Museum').first).height,
          greaterThanOrEqualTo(15 * scale));
    });
  }

  for (final locale in ['de', 'en']) {
    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('Discover fits at 320px in $locale at ${scale}x',
          (tester) async {
        tester.view.physicalSize = const Size(320, 680);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
            overrides: [
              homeFeedProvider.overrideWith((ref) async => HomeFeed(
                  sightCount: 1,
                  mustSees: [_place],
                  tonight: [],
                  hiddenGems: [],
                  hasVenues: true)),
              discoverPreferencesProvider.overrideWith(_Preferences.new),
              swipeControllerProvider.overrideWith(_Deck.new),
              cityTipBannerProvider.overrideWith(_Banner.new),
            ],
            child: MaterialApp(
                theme: AppTheme.light,
                locale: Locale(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery.withClampedTextScaling(
                    minScaleFactor: scale,
                    maxScaleFactor: scale,
                    child: child!),
                home: const HomeScreen())));
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byType(HomeScreen)).l10n;
        if (scale > 1.5) {
          expect(find.byTooltip('${l10n.locationTitle} ${l10n.nearby}'),
              findsOneWidget);
        } else {
          expect(find.text(l10n.nearby), findsOneWidget);
        }
        final action =
            find.text(locale == 'de' ? 'Swipen starten' : 'Start swiping');
        await tester.scrollUntilVisible(action, 200,
            scrollable: find.byType(Scrollable).first);
        expect(action, findsOneWidget);
        expect(MediaQuery.textScalerOf(tester.element(action)).scale(15),
            15 * scale);
        await tester.scrollUntilVisible(find.text('Brandenburger Tor'), 250,
            scrollable: find.byType(Scrollable).first);
      });
    }
  }
}
