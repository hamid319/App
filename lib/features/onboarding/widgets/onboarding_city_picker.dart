import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// Onboarding step "Where to first?": a search field over the bundled
/// [popularCities] (no network), a first-class "Not sure yet" card and one
/// card per city. Scrolls on its own, so give it a bounded height
/// (e.g. inside an `Expanded`).
class OnboardingCityPicker extends StatefulWidget {
  const OnboardingCityPicker({
    super.key,
    required this.selectedCity,
    required this.notSureSelected,
    required this.onSelectCity,
    required this.onSelectNotSure,
  });

  final PopularCity? selectedCity;
  final bool notSureSelected;
  final ValueChanged<PopularCity> onSelectCity;
  final VoidCallback onSelectNotSure;

  @override
  State<OnboardingCityPicker> createState() => _OnboardingCityPickerState();
}

class _OnboardingCityPickerState extends State<OnboardingCityPicker> {
  final TextEditingController _search = TextEditingController();
  final GlobalKey _searchKey = GlobalKey();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<PopularCity> get _filtered {
    final q = foldCityQuery(_query.trim());
    if (q.isEmpty) return popularCities;
    return [
      for (final city in popularCities)
        if (cityNameMatches(city.nameEn, q) || cityNameMatches(city.nameDe, q))
          city,
    ];
  }

  void _onQueryChanged(String value) {
    final startedTyping = _query.trim().isEmpty && value.trim().isNotEmpty;
    setState(() => _query = value);
    if (!startedTyping) return;
    // With the keyboard open (and large text) little room is left: move the
    // field to the top so the matches show below it.
    final field = _searchKey.currentContext;
    if (field == null) return;
    Scrollable.ensureVisible(
      field,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final cities = _filtered;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.screenEdge,
        vertical: AppSizes.space16,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(l10n.onb2CityTitle, style: text.headlineSmall),
        ),
        const SizedBox(height: AppSizes.space8),
        Text(
          l10n.onb2CitySubtitle,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.space16),
        TextField(
          key: _searchKey,
          controller: _search,
          onChanged: _onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.onb2CitySearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppSizes.space16),
        _OptionCard(
          leading: const Icon(Icons.explore_outlined),
          title: l10n.onb2CityNotSure,
          subtitle: l10n.onb2CityNotSureSub,
          selected: widget.notSureSelected,
          onTap: widget.onSelectNotSure,
        ),
        const SizedBox(height: AppSizes.space8),
        if (cities.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.space16),
            child: Text(
              l10n.onb2CityNoMatches,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        for (final city in cities)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.space8),
            child: _OptionCard(
              leading: Text(
                _flagEmoji(city.countryCode),
                style: const TextStyle(fontSize: 24),
              ),
              title: city.nameFor(lang),
              selected:
                  !widget.notSureSelected && widget.selectedCity?.id == city.id,
              onTap: () => widget.onSelectCity(city),
            ),
          ),
      ],
    );
  }
}

/// Lower case without accents, so "Munchen" or "Koln" find München and
/// Köln.
@visibleForTesting
String foldCityQuery(String text) {
  const map = {
    'ä': 'a',
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'å': 'a',
    'ã': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ö': 'o',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ø': 'o',
    'õ': 'o',
    'ü': 'u',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ç': 'c',
    'ñ': 'n',
    'ß': 'ss',
  };
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    buffer.write(map[char] ?? char);
  }
  return buffer.toString();
}

/// Whether [name] contains the folded [query]; German "ae/oe/ue" spellings
/// ("Muenchen") match the umlaut too.
@visibleForTesting
bool cityNameMatches(String name, String query) {
  final lower = name.toLowerCase();
  if (foldCityQuery(lower).contains(query)) return true;
  final spelled = lower
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss');
  return foldCityQuery(spelled).contains(query);
}

/// Regional-indicator flag for a two-letter country code ("DE" -> 🇩🇪).
String _flagEmoji(String countryCode) {
  if (countryCode.length != 2) return '';
  final upper = countryCode.toUpperCase();
  return String.fromCharCodes([
    0x1F1E6 + upper.codeUnitAt(0) - 0x41,
    0x1F1E6 + upper.codeUnitAt(1) - 0x41,
  ]);
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.leading,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppSizes.radiusMd);

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle == null ? title : '$title, $subtitle',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? const BorderSide(color: BrandColors.forest, width: 2)
              : BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.cardInset,
                vertical: AppSizes.space8,
              ),
              child: Row(
                children: [
                  SizedBox(width: 32, child: Center(child: leading)),
                  const SizedBox(width: AppSizes.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: text.titleMedium),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppSizes.space8),
                    const Icon(Icons.check_circle, color: BrandColors.forest),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
