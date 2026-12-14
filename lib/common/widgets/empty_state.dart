import 'package:flutter/material.dart';

import '../../core/constants/sizes.dart';
import 'duck_moment.dart';

/// The one empty state of the app: the duck, a title, one line, and the way
/// out. Use it wherever a list, a deck or a page has nothing to show yet.
///
/// The duck's [mood] says what kind of empty it is:
/// - [DuckMood.idle]: nothing here yet, start now (no favourites, no photos)
/// - [DuckMood.sleep]: nothing found or nothing left (no results, filtered out)
/// - [DuckMood.wave]: all done (every place seen)
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.title,
    required this.body,
    this.mood = DuckMood.idle,
    this.action,
    this.secondary,
    this.compact = false,
  });

  final String? title;
  final String body;
  final DuckMood mood;

  /// The main way out, usually a filled button.
  final Widget? action;

  /// A quieter second way out, usually a text button.
  final Widget? secondary;

  /// Smaller duck for sheets and for empty parts inside a page.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DuckMoment(
          mood: mood,
          size: compact ? AppSizes.emptyDuckCompact : AppSizes.emptyDuck,
        ),
        const SizedBox(height: AppSizes.space16),
        if (title != null) ...[
          Text(title!, textAlign: TextAlign.center, style: text.titleLarge),
          const SizedBox(height: AppSizes.space8),
        ],
        Text(
          body,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (action != null) ...[
          const SizedBox(height: AppSizes.space24),
          action!,
        ],
        if (secondary != null) ...[
          const SizedBox(height: AppSizes.space8),
          secondary!,
        ],
      ],
    );
  }
}

/// [EmptyState] centred on a full page, scrollable on small screens.
class EmptyPage extends StatelessWidget {
  const EmptyPage({super.key, required this.child});

  final EmptyState child;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.space32),
          child: child,
        ),
      );
}
