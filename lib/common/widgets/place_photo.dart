import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/sizes.dart';
import '../../core/services/image_cache.dart';
import '../models/place_model.dart';
import 'skeleton.dart';
import 'ticket.dart';
import 'app_icon.dart';

/// Hero tag shared by the swipe card photo and the place detail header, so
/// the photo grows from the card into the detail page.
String placePhotoHeroTag(String placeId) => 'place-photo-$placeId';

/// A place's first photo filling its box, with a warm gradient while it
/// loads or when there is no photo. Venues without a photo (most of them,
/// OpenStreetMap has none) get a pastel illustration with their type icon.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto(
      {super.key,
      required this.place,
      this.placeholder,
      this.fullSize = false,
      this.decodeWidth});

  final PlaceModel place;

  /// Shown while the photo downloads; the shimmer when null.
  final Widget? placeholder;

  /// Decodes the photo at its own size instead of the box's. For boxes that
  /// resize every frame (a stretching header): a new decode width is a new
  /// cache key, so the photo would reload and flicker.
  final bool fullSize;

  /// Decode width in pixels instead of the box's (the hero flight: the box
  /// changes every frame, the photo must not reload).
  final int? decodeWidth;

  /// The detail header right after a hero flight: the card's photo (in
  /// memory) until the large one is decoded, instead of a shimmer.
  Widget? _flownPhoto() {
    final width = fullSize ? _flightDecodeWidths[place.id] : null;
    return width == null ? null : PlacePhoto(place: place, decodeWidth: width);
  }

  @override
  Widget build(BuildContext context) {
    final urls = place.imageUrls;
    final venueIcon = venueTypeIcon(place.types);
    final Widget fallback = place.isVenue || venueIcon != null
        ? _VenueIllustration(
            icon: venueIcon ?? AppIcons.store, tone: _venueTone(place.types))
        : const _PhotoFallback();
    if (urls.isEmpty) return fallback;
    return LayoutBuilder(
      builder: (context, box) => CachedNetworkImage(
        imageUrl: urls.first,
        cacheManager: imageCacheManager,
        memCacheWidth:
            fullSize ? null : decodeWidth ?? coverCacheWidth(context, box),
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 180),
        placeholder: (_, __) =>
            placeholder ?? _flownPhoto() ?? const SkeletonImage(),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}

/// Decode width of each place's card photo that last flew into its detail
/// page (a few ints per session).
final _flightDecodeWidths = <String, int>{};

/// Hero flight between a card photo and the place detail header. The
/// default flight shows the detail photo at the flying size: a new decode
/// width every frame, so the photo reloads (shimmer, fade) while it moves.
/// This one keeps the card's photo, already in memory, rounds its top
/// corners like the card's, and starts decoding the large photo.
Widget placePhotoFlight(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) {
  PlacePhoto? photoOf(BuildContext c) {
    final child = (c.widget as Hero).child;
    return child is PlacePhoto ? child : null;
  }

  final fromPhoto = photoOf(fromContext);
  final toPhoto = photoOf(toContext);
  if (fromPhoto == null || toPhoto == null) {
    return (toContext.widget as Hero).child;
  }
  // The card side: its photo is decoded at its own box size.
  final cardSide = fromPhoto.fullSize ? toContext : fromContext;
  final size = (cardSide.findRenderObject() as RenderBox?)?.size;
  final width = size == null
      ? null
      : coverCacheWidth(flightContext, BoxConstraints.tight(size));
  final place = fromPhoto.place;
  if (width != null) _flightDecodeWidths[place.id] = width;
  if (direction == HeroFlightDirection.push && place.imageUrls.isNotEmpty) {
    // Same provider the detail header uses (no resize), so it lands ready.
    precacheImage(
      CachedNetworkImageProvider(place.imageUrls.first,
          cacheManager: imageCacheManager),
      flightContext,
      onError: (_, __) {},
    );
  }
  final cardIsFrom = identical(cardSide, fromContext);
  return AnimatedBuilder(
    animation: animation,
    builder: (_, child) => ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusTicket *
            (cardIsFrom == (direction == HeroFlightDirection.push)
                ? 1 - animation.value
                : animation.value)),
      ),
      child: child,
    ),
    child: PlacePhoto(place: place, decodeWidth: width),
  );
}

/// Downloads a place's first photo into the disk cache without showing it,
/// so a card further down a deck is ready when it comes up. Best effort.
void prefetchPlacePhoto(PlaceModel place) {
  final urls = place.imageUrls;
  if (urls.isEmpty) return;
  imageCacheManager.getSingleFile(urls.first).then<void>((_) {},
      onError: (Object e) => debugPrint('Prefetch failed: $e'));
}

/// Width in pixels to decode a photo at so it still covers [box]
/// (BoxFit.cover), or null when the box is unbounded. Decoding a 1080 px
/// photo for a 56 px thumbnail costs time and image-cache memory.
/// shortcut: assumes photos at most 16:9 wide (wider ones get slightly soft
/// in tall boxes); store the aspect ratio with the photo if that shows.
int? coverCacheWidth(BuildContext context, BoxConstraints box) {
  if (!box.hasBoundedWidth || !box.hasBoundedHeight) return null;
  final logical = math.max(box.maxWidth, box.maxHeight * 16 / 9);
  return (logical * MediaQuery.devicePixelRatioOf(context)).ceil();
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.swipeColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.peach, scheme.primaryContainer, colors.sky],
        ),
      ),
      child: Center(
        child: AppIcon(
          AppIcons.nature,
          size: 64,
          color: scheme.onSurface.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

/// Icon for a venue's type, or null when [types] holds no venue type.
AppIconData? venueTypeIcon(List<String> types) {
  for (final type in types) {
    final icon = switch (type) {
      'restaurant' => AppIcons.food,
      'cafe' => AppIcons.cafe,
      'bar' => AppIcons.bar,
      'pub' => AppIcons.beer,
      'biergarten' => AppIcons.outdoor,
      'night_club' => AppIcons.nightlife,
      _ => null,
    };
    if (icon != null) return icon;
  }
  return null;
}

enum _Tone { peach, gold, sky, mint }

_Tone _venueTone(List<String> types) {
  for (final type in types) {
    switch (type) {
      case 'restaurant':
        return _Tone.peach;
      case 'cafe':
        return _Tone.gold;
      case 'bar' || 'night_club':
        return _Tone.sky;
      case 'pub' || 'biergarten':
        return _Tone.mint;
    }
  }
  return _Tone.peach;
}

/// Pastel paper with a dotted print pattern and the type icon on an
/// ink-rimmed disc: a deliberate illustration rather than a missing photo.
class _VenueIllustration extends StatelessWidget {
  const _VenueIllustration({required this.icon, required this.tone});

  final AppIconData icon;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.swipeColors;
    final scheme = Theme.of(context).colorScheme;
    final fill = switch (tone) {
      _Tone.peach => c.peach,
      _Tone.gold =>
        Color.alphaBlend(c.gold.withValues(alpha: 0.35), scheme.surface),
      _Tone.sky => c.sky,
      _Tone.mint => c.mint,
    };
    return ColoredBox(
      color: fill,
      child: CustomPaint(
        painter: _DotsPainter(scheme.onSurface.withValues(alpha: 0.09)),
        child: LayoutBuilder(builder: (context, box) {
          final side = box.biggest.shortestSide;
          final disc = (side.isFinite ? side * 0.42 : 72.0).clamp(32.0, 104.0);
          return Center(
            child: Transform.rotate(
              angle: -0.06,
              child: Container(
                width: disc,
                height: disc,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surface,
                  border: Border.all(color: c.edge, width: AppSizes.edge),
                  boxShadow: printShadow(c.edge),
                ),
                child: AppIcon(icon, size: disc * 0.5, color: scheme.onSurface),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 14.0;
    final paint = Paint()..color = color;
    var row = 0;
    for (var y = step / 2; y < size.height; y += step, row++) {
      final shift = row.isOdd ? step / 2 : 0.0;
      for (var x = step / 2 + shift; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// Tag chip that stays readable on any photo: dark glass with a light rim.
class PhotoChip extends StatelessWidget {
  const PhotoChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.space12, vertical: AppSizes.space4),
      decoration: BoxDecoration(
        color: PhotoColors.chip,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: PhotoColors.chipBorder),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
