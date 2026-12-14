/// Spacing, radii and motion tokens. Spacing follows a 4 px grid.
class AppSizes {
  // Spacing
  /// Only between two stacked lines of text (title and subtitle).
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;

  /// Distance from the screen edge to content.
  static const double screenEdge = 16;

  /// Inset of the swipe card inside its area.
  static const double cardInset = 12;

  /// Gap between unrelated groups of content.
  static const double groupGap = 24;

  // Icons
  /// Line width of the app's icons (Hugeicons are drawn at 1.5 by default).
  static const double iconStroke = 1.6;

  // Empty states
  /// Size of the duck in an empty state on a full page / in a sheet.
  static const double emptyDuck = 120;
  static const double emptyDuckCompact = 88;

  // Radii
  static const double radiusXs = 8;
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusCard = 28;

  /// Corner of tickets: swipe cards, list tickets, sheets' inner cards.
  static const double radiusTicket = 18;

  /// Width of the ink outline around tickets, buttons and stamps.
  static const double edge = 1.5;

  /// Radius of the half-circle notches where a ticket is perforated.
  static const double notch = 9;

  /// Vertical offset of the hard "print" shadow under raised controls.
  static const double printShadow = 3;

  // Motion
  static const Duration snapBack = Duration(milliseconds: 320);
  static const Duration cardOut = Duration(milliseconds: 260);
  static const Duration nextCardUp = Duration(milliseconds: 220);

  /// Height of the like/nope button row under the swipe deck; toasts on
  /// swipe screens sit this far up so they never cover the buttons.
  static const double swipeButtonsHeight = 80;

  /// Scale of the card waiting behind the current one.
  static const double backCardScale = 0.94;
}
