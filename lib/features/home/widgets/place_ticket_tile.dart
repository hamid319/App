import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/models/place_model.dart';
import '../../../common/utils/place_type_labels.dart';
import '../../../common/widgets/add_to_trip_sheet.dart';
import '../../../common/widgets/place_photo.dart';
import '../../../common/widgets/ticket.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

const double defaultStubHeight = 82;

/// Two lines of body text and a one-line category chip, with fixed padding.
/// iOS can scale the two font sizes differently.
double placeTicketStubHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  final name = (scaler.scale(15) * 20 / 15).ceil();
  final category = (scaler.scale(12) * 16 / 12).ceil();
  return (26.0 + 2 * name + category)
      .clamp(defaultStubHeight, double.infinity)
      .toDouble();
}

SliverGridDelegate placeTicketGrid(BuildContext context) {
  final stub = placeTicketStubHeight(context);
  final width = MediaQuery.sizeOf(context).width;
  final columnWidth = (width - 2 * AppSizes.screenEdge - AppSizes.space12) / 2;
  final single = columnWidth < stub + 48;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: single ? 1 : 2,
    mainAxisSpacing: AppSizes.space16,
    crossAxisSpacing: AppSizes.space12,
    mainAxisExtent: stub > defaultStubHeight || single ? stub + 146 : null,
    childAspectRatio: 0.7,
  );
}

/// Pastel per category, cycled so neighbouring tiles differ.
const placeTicketTones = [ChipTone.mint, ChipTone.sky, ChipTone.peach];

/// First readable type label of [place], for the tile chip.
String? placeCategoryLabel(BuildContext context, PlaceModel place) {
  final labels = placeTypeLabels(context.l10n, place.types);
  return labels.isEmpty ? null : labels.first;
}

/// Paper ticket with the place photo on top, a perforation and a stub with
/// name and category chip. Tapping opens the place detail, a long press
/// adds the place to a trip. Used by the
/// favorites grid, the home sliders and the collection grids.
class PlaceTicketTile extends StatelessWidget {
  const PlaceTicketTile({
    super.key,
    required this.place,
    this.subtitle,
    this.tone = ChipTone.mint,
    this.overlay,
    this.hero = true,
  });

  final PlaceModel place;
  final String? subtitle;
  final ChipTone tone;

  /// Placed in the photo's top right corner (e.g. the favorite button).
  final Widget? overlay;

  /// Fly the photo into the detail page. Turn off where the same place can
  /// appear twice on one screen.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = place.nameFor(Localizations.localeOf(context).languageCode);
    final stub = placeTicketStubHeight(context);
    final photo = PlacePhoto(place: place);
    return Ticket(
      onTap: () => context.push('/place/${place.id}', extra: place),
      onLongPress: () => showAddToTripSheet(context, place),
      notchFromBottom: stub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                hero
                    ? Hero(
                        tag: placePhotoHeroTag(place.id),
                        flightShuttleBuilder: placePhotoFlight,
                        child: photo)
                    : photo,
                if (overlay != null)
                  Positioned(
                    top: AppSizes.space8,
                    right: AppSizes.space8,
                    child: overlay!,
                  ),
              ],
            ),
          ),
          SizedBox(
            height: stub,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.space12,
                AppSizes.space8 + 2,
                AppSizes.space12,
                AppSizes.space8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PlaceName(
                      name: name,
                      style: text.bodyMedium!
                          .copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Flexible(child: TagChip(label: subtitle!, tone: tone)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keep words intact when a small reduction would avoid a mid-word break.
/// Very long names still wrap rather than shrinking below the normal size.
class _PlaceName extends StatelessWidget {
  const _PlaceName({required this.name, required this.style});

  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final size = style.fontSize!;
    final scaled = scaler.scale(size);
    if (scaled <= size && !name.trim().contains(' ')) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(name, maxLines: 1, style: style),
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      var effective = scaler;
      if (scaled > size) {
        final painter = TextPainter(
          text: TextSpan(text: name, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
        )..layout();
        final wordWidth = painter.minIntrinsicWidth.ceilToDouble();
        painter.dispose();
        if (wordWidth > constraints.maxWidth) {
          final factor = scaled / size * constraints.maxWidth / wordWidth;
          effective = TextScaler.linear(factor < 1 ? 1 : factor);
        }
      }
      return Text(name,
          style: style,
          textScaler: effective,
          maxLines: 2,
          overflow: TextOverflow.ellipsis);
    });
  }
}
