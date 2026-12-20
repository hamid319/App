import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../common/models/group_model.dart';
import '../../../common/utils/trip_dates.dart';
import '../../../common/widgets/city_scene.dart';
import '../../../common/widgets/member_avatar.dart';
import '../../../common/widgets/place_photo.dart';
import '../../../core/constants/colors.dart';
import '../../../core/errors/user_message.dart';
import '../logic/group_controller.dart';
import '../../../l10n/l10n.dart';
import '../logic/trip_controller.dart';
import '../../../common/widgets/confirm_dialog.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// iOS-style building blocks of the trip screens: inset groups, section
/// headers, the floating primary pill, glass buttons over photos.

/// White rounded group with hairline separators between [children].
class InsetGroup extends StatelessWidget {
  const InsetGroup({
    super.key,
    required this.children,
    this.separatorIndent = 14,
    this.radius = 16,
  });

  final List<Widget> children;
  final double separatorIndent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The hairline tells the white group from the white page.
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
      // In front, or the square Material would cover the rounded corners.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Material(
        color: scheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsets.only(left: separatorIndent),
                  child: Divider(
                    height: 0.5,
                    thickness: 0.5,
                    color: scheme.outlineVariant,
                  ),
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// Plain white rounded card.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
        AppSizes.space16, AppSizes.space16, AppSizes.space16, AppSizes.space16),
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Small status label in capitals: "DATES OPEN", "DONE".
class TripTag extends StatelessWidget {
  const TripTag(this.label, {super.key, this.tone = TagTone.open});

  final String label;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkTabPage;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.space12, vertical: AppSizes.space4),
      decoration: BoxDecoration(
        color: dark ? tone.darkFill : tone.fill,
        borderRadius: BorderRadius.circular(AppSizes.radiusXs),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: dark ? tone.darkInk : tone.ink,
        ),
      ),
    );
  }
}

/// Bold group title with an optional tinted action on the right.
class TripSectionHeader extends StatelessWidget {
  const TripSectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Sits on the page, not on a card; starts on the same edge as the
    // content below it.
    return Row(
      children: [
        Expanded(
            child: Text(title,
                style: text.titleLarge?.copyWith(color: context.onBg))),
        if (action != null)
          InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusXs),
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.space4, vertical: AppSizes.space8),
              child: Text(
                action!,
                style: text.labelLarge?.copyWith(color: context.pageTint),
              ),
            ),
          ),
      ],
    );
  }
}

/// The screen's one primary action: a tinted 54 pt pill with a soft shadow,
/// meant to float above the content at the bottom.
class FloatingPrimaryButton extends StatelessWidget {
  const FloatingPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !loading;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          child: loading
              ? SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator.adaptive(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation(scheme.onSurface),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      AppIcon(icon!, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Places [button] at the bottom of a Stack, above the home indicator.
class BottomFloat extends StatelessWidget {
  const BottomFloat({super.key, required this.button});

  final Widget button;

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Content scrolling under the button fades into the page instead
          // of showing through beside and below it.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [page.withValues(alpha: 0), page],
                    stops: const [0, 0.45],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(AppSizes.space16,
                AppSizes.space24, AppSizes.space16, AppSizes.space16),
            child: button,
          ),
        ],
      ),
    );
  }
}

/// Round translucent button over a photo or map (back, invite).
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.label,
    this.opacity = 0.75,
  });

  final AppIconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final String? label;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: tooltip,
      // A soft shadow keeps it visible on a light map or photo.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.18),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Material(
              color: scheme.surface.withValues(alpha: opacity),
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  height: 44,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: label == null ? 0 : 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: label == null ? 44 : null,
                          child:
                              AppIcon(icon, size: 20, color: scheme.onSurface),
                        ),
                        if (label != null) ...[
                          const SizedBox(width: 6),
                          Text(label!, style: text.labelLarge),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One segment of [TripSegmentedControl].
class TripSegment {
  const TripSegment(this.label, {this.badge, this.enabled = true});

  final String label;

  /// Small note after the label, e.g. "soon" on a disabled segment.
  final String? badge;
  final bool enabled;
}

/// iOS segmented control: grey track, the selected segment as a white
/// raised pill. Disabled segments are dimmed but still tappable, so they
/// can explain themselves.
class TripSegmentedControl extends StatelessWidget {
  const TripSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
  });

  final List<TripSegment> segments;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.space2),
      decoration: BoxDecoration(
        // A tint, not a fixed colour: the track shows on the sheet and on
        // the page background alike.
        color: scheme.onSurface.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        children: [
          for (final (i, segment) in segments.indexed)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                enabled: segment.enabled,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSizes.space8),
                    decoration: i == selected
                        ? BoxDecoration(
                            color: scheme.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusXs),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A000000),
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          )
                        : null,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            segment.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: i == selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: segment.enabled
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant
                                      .withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        if (segment.badge != null) ...[
                          const SizedBox(width: AppSizes.space4),
                          Text(
                            segment.badge!,
                            style: text.labelSmall?.copyWith(
                              fontSize: 10,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The trip's city: its drawn picture for curated cities (animated, or
/// still with [animate] false for small pictures), otherwise the photo of
/// its best-known curated place, or a tinted gradient without photos.
class TripCover extends ConsumerWidget {
  const TripCover({super.key, required this.group, this.animate = true});

  final GroupModel group;
  final bool animate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = tripCityKey(group);
    if (CityScene.supports(key)) {
      return CityScene(cityId: key, animate: animate);
    }
    // Three reads (cityCoverProvider) instead of the city's 60 places.
    final cover = key.isEmpty ? null : ref.watch(cityCoverProvider(key)).value;
    final scheme = Theme.of(context).colorScheme;
    // Also shown while the photo loads, so the cover is never a blank box.
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // Navy into coral, like a sky at dusk.
          colors: [
            scheme.primary.withValues(alpha: 0.85),
            context.swipeColors.like.withValues(alpha: 0.75),
          ],
        ),
      ),
      child: Center(
        child: AppIcon(AppIcons.trips,
            size: 48, color: scheme.onPrimary.withValues(alpha: 0.9)),
      ),
    );
    return cover == null
        ? fallback
        : PlacePhoto(place: cover, placeholder: fallback);
  }
}

/// A member's name for display, never an email; [fallback] while unknown.
String memberName(WidgetRef ref, String uid, String fallback) =>
    friendlyMemberName(ref.watch(groupMemberNameProvider(uid)).value) ??
    fallback;

/// Member avatars in a row, overlapping slightly, each with a white ring.
class AvatarRow extends ConsumerWidget {
  const AvatarRow({
    super.key,
    required this.memberIds,
    this.size = 30,
    this.max = 5,
  });

  final List<String> memberIds;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ring = Theme.of(context).colorScheme.surface;
    final shown = memberIds.take(max).toList();
    const overlap = 6.0;
    return SizedBox(
      height: size,
      width: shown.isEmpty ? 0 : size + (shown.length - 1) * (size - overlap),
      child: Stack(
        children: [
          for (final (i, id) in shown.indexed)
            Positioned(
              left: i * (size - overlap),
              child: MemberAvatar(
                id: id,
                name: memberName(ref, id, ''),
                size: size,
                borderColor: ring,
              ),
            ),
        ],
      ),
    );
  }
}

/// Grabber at the top of modal sheets.
class SheetGrabber extends StatelessWidget {
  const SheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(
            top: AppSizes.space8, bottom: AppSizes.space8),
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// Shows a toast with [message].
void showTripSnack(BuildContext context, String message, {bool error = false}) {
  context.toast(message, tone: error ? ToastTone.error : ToastTone.info);
}

/// Starts a trip write without waiting for the server. Firestore applies
/// it locally at once (the lists update) and queues it while offline, so
/// sheets close right away instead of spinning until the device is back
/// online. A failure, e.g. rejected by the rules, shows as a snackbar.
void runTripWrite(
  BuildContext context,
  Future<Object?> Function() write, {
  VoidCallback? onError,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  Future.sync(write).then<void>((_) {}, onError: (Object e) {
    onError?.call();
    messenger?.toast(userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
        tone: ToastTone.error);
  });
}

/// Dates of a trip in the app's locale, null without dates.
String? tripDatesLabel(BuildContext context, GroupModel group) {
  if (group.tripStart == null) return null;
  return formatTripDates(group.tripStart!, group.tripEnd,
      Localizations.localeOf(context).toLanguageTag());
}

/// Loading and error states of the full-screen trip pages: [child] with a
/// back button on top, so nobody gets stuck on a spinner without a way out.
class WithBackButton extends StatelessWidget {
  const WithBackButton({
    super.key,
    required this.child,
    required this.fallbackRoute,
  });

  final Widget child;

  /// Where back goes when there is nothing to pop (deep link).
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: 16,
          child: GlassButton(
            icon: appBackIcon,
            tooltip: context.l10n.back,
            opacity: 1,
            onTap: () =>
                context.canPop() ? context.pop() : context.go(fallbackRoute),
          ),
        ),
      ],
    );
  }
}

/// Before building the day plan again over an existing one: manual changes
/// to the days would be lost.
Future<bool> confirmReplan(BuildContext context) async {
  final l10n = context.l10n;
  return confirmDialog(context,
      title: l10n.dayPlanReplanTitle,
      body: l10n.dayPlanReplanBody,
      confirm: l10n.dayPlanReplan);
}
