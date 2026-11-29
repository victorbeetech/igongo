// The full Igongo palette as a theme extension, so screens read every token
// colour (success, warning, muted text, borders) from the theme, never a hex.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Every token colour for the current mode. Read it with `context.palette`.
@immutable
class IgongoPalette extends ThemeExtension<IgongoPalette> {
  /// Creates a palette. Use [light] or [dark].
  const IgongoPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryDark,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.primaryText,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.outline,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.info,
    required this.brandCream,
    required this.warmCream,
    required this.warmCard,
    required this.accent,
    required this.wine,
    required this.wineDeep,
    required this.wineHero,
    required this.wineDark,
    required this.pageCream,
    required this.creamBorder,
    required this.whatsapp,
    required this.whatsappBorder,
    required this.scrim,
    required this.emerald800,
    required this.amber700,
    required this.starGold,
    required this.heroSoft,
  });

  /// Light mode. Igongo red is the same as in dark mode.
  static const light = IgongoPalette(
    primary: IgongoColorsLight.primary,
    onPrimary: IgongoColorsLight.onPrimary,
    primaryDark: IgongoColorsLight.primaryDark,
    primaryContainer: IgongoColorsLight.primaryContainer,
    onPrimaryContainer: IgongoColorsLight.onPrimaryContainer,
    primaryText: IgongoColorsLight.primaryText,
    secondary: IgongoColorsLight.secondary,
    background: IgongoColorsLight.background,
    surface: IgongoColorsLight.surface,
    surfaceAlt: IgongoColorsLight.surfaceAlt,
    text: IgongoColorsLight.text,
    textMuted: IgongoColorsLight.textMuted,
    border: IgongoColorsLight.border,
    outline: IgongoColorsLight.outline,
    success: IgongoColorsLight.success,
    warning: IgongoColorsLight.warning,
    error: IgongoColorsLight.error,
    onError: IgongoColorsLight.onError,
    info: IgongoColorsLight.info,
    brandCream: IgongoColorsLight.brandCream,
    warmCream: IgongoColorsLight.warmCream,
    warmCard: IgongoColorsLight.warmCard,
    accent: IgongoColorsLight.accent,
    wine: IgongoColorsLight.wine,
    wineDeep: IgongoColorsLight.wineDeep,
    wineHero: IgongoColorsLight.wineHero,
    wineDark: IgongoColorsLight.wineDark,
    pageCream: IgongoColorsLight.pageCream,
    creamBorder: IgongoColorsLight.creamBorder,
    whatsapp: IgongoColorsLight.whatsapp,
    whatsappBorder: IgongoColorsLight.whatsappBorder,
    scrim: IgongoColorsLight.scrim,
    emerald800: IgongoColorsLight.emerald800,
    amber700: IgongoColorsLight.amber700,
    starGold: IgongoColorsLight.starGold,
    heroSoft: IgongoColorsLight.heroSoft,
  );

  /// Dark mode. Only backgrounds, text, borders and status colours change.
  static const dark = IgongoPalette(
    primary: IgongoColorsDark.primary,
    onPrimary: IgongoColorsDark.onPrimary,
    primaryDark: IgongoColorsDark.primaryDark,
    primaryContainer: IgongoColorsDark.primaryContainer,
    onPrimaryContainer: IgongoColorsDark.onPrimaryContainer,
    primaryText: IgongoColorsDark.primaryText,
    secondary: IgongoColorsDark.secondary,
    background: IgongoColorsDark.background,
    surface: IgongoColorsDark.surface,
    surfaceAlt: IgongoColorsDark.surfaceAlt,
    text: IgongoColorsDark.text,
    textMuted: IgongoColorsDark.textMuted,
    border: IgongoColorsDark.border,
    outline: IgongoColorsDark.outline,
    success: IgongoColorsDark.success,
    warning: IgongoColorsDark.warning,
    error: IgongoColorsDark.error,
    onError: IgongoColorsDark.onError,
    info: IgongoColorsDark.info,
    brandCream: IgongoColorsDark.brandCream,
    warmCream: IgongoColorsDark.warmCream,
    warmCard: IgongoColorsDark.warmCard,
    accent: IgongoColorsDark.accent,
    wine: IgongoColorsDark.wine,
    wineDeep: IgongoColorsDark.wineDeep,
    wineHero: IgongoColorsDark.wineHero,
    wineDark: IgongoColorsDark.wineDark,
    pageCream: IgongoColorsDark.pageCream,
    creamBorder: IgongoColorsDark.creamBorder,
    whatsapp: IgongoColorsDark.whatsapp,
    whatsappBorder: IgongoColorsDark.whatsappBorder,
    scrim: IgongoColorsDark.scrim,
    emerald800: IgongoColorsDark.emerald800,
    amber700: IgongoColorsDark.amber700,
    starGold: IgongoColorsDark.starGold,
    heroSoft: IgongoColorsDark.heroSoft,
  );

  /// Igongo red: buttons, bars, badges and the logo.
  final Color primary;

  /// Text and icons on Igongo red.
  final Color onPrimary;

  /// Deep red: pressed states and the status bar.
  final Color primaryDark;

  /// Selected chips and highlighted cards.
  final Color primaryContainer;

  /// Text on [primaryContainer].
  final Color onPrimaryContainer;

  /// Links, highlighted words, and small red marks: icons, focus rings, chart
  /// bars and the scan ring. Cream in dark mode, where Igongo red is too dim
  /// (under 3:1) on the night background. Filled shapes still use [primary].
  final Color primaryText;

  /// Charcoal in light mode, cream in dark mode: second buttons and icons.
  final Color secondary;

  /// Screen background.
  final Color background;

  /// Cards, sheets and dialogs.
  final Color surface;

  /// Inputs, skeletons and quiet panels.
  final Color surfaceAlt;

  /// Main text.
  final Color text;

  /// Hints, captions and timestamps.
  final Color textMuted;

  /// Dividers and card edges (decorative, so they stay soft).
  final Color border;

  /// Field outlines: strong enough (3:1) to show where a field is.
  final Color outline;

  /// Paid, approved, on duty.
  final Color success;

  /// Late, pending, low.
  final Color warning;

  /// Failed, refused, overdue. Always shown with an icon, never by colour alone.
  final Color error;

  /// Text and icons on a filled error shape, such as the danger button.
  final Color onError;

  /// Tips and the client view banner.
  final Color info;

  /// The brand cream, for text on dark brand surfaces such as the staff card.
  final Color brandCream;

  /// The warm cream page behind the Bookings home (the dark page in dark mode).
  final Color warmCream;

  /// The warm cream card on the Bookings home (a dark surface in dark mode).
  final Color warmCard;

  /// Ochre gold: highlights, rating stars, status chips and small dividers (the reference's accent).
  final Color accent;

  /// Design wine red: the Bookings title, active pills and links.
  final Color wine;

  /// Deep wine: the end of the hero gradient.
  final Color wineDeep;

  /// Lighter wine: the start of the hero gradient.
  final Color wineHero;

  /// Dark wine: the 10 AM badge on a resort card.
  final Color wineDark;

  /// Cream page of the Bookings tab (a dark page in dark mode).
  final Color pageCream;

  /// Warm border on white cards and pills.
  final Color creamBorder;

  /// WhatsApp green: the floating chat button's inner circle.
  final Color whatsapp;

  /// Soft green-grey border on the WhatsApp card.
  final Color whatsappBorder;

  /// Black: the badge on a chalet photo.
  final Color scrim;

  /// Emerald: the dine-in badge on a resort card.
  final Color emerald800;

  /// Amber: the hike badge on a resort card.
  final Color amber700;

  /// Gold star on the hero tag.
  final Color starGold;

  /// Soft rose text on the hero card.
  final Color heroSoft;

  /// Every colour by its token name, for the design system showcase.
  Map<String, Color> get named => {
    'primary': primary,
    'onPrimary': onPrimary,
    'primaryDark': primaryDark,
    'primaryContainer': primaryContainer,
    'onPrimaryContainer': onPrimaryContainer,
    'primaryText': primaryText,
    'secondary': secondary,
    'background': background,
    'surface': surface,
    'surfaceAlt': surfaceAlt,
    'text': text,
    'textMuted': textMuted,
    'border': border,
    'outline': outline,
    'success': success,
    'warning': warning,
    'error': error,
    'onError': onError,
    'info': info,
    'brandCream': brandCream,
  };

  @override
  IgongoPalette copyWith() => this;

  @override
  IgongoPalette lerp(IgongoPalette? other, double t) {
    // Step 1: no blend needed when there is nothing to blend towards.
    if (other == null) return this;
    // Step 2: blend every colour so the light and dark switch animates smoothly.
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return IgongoPalette(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryDark: mix(primaryDark, other.primaryDark),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      primaryText: mix(primaryText, other.primaryText),
      secondary: mix(secondary, other.secondary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      border: mix(border, other.border),
      outline: mix(outline, other.outline),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      onError: mix(onError, other.onError),
      info: mix(info, other.info),
      brandCream: mix(brandCream, other.brandCream),
      warmCream: mix(warmCream, other.warmCream),
      warmCard: mix(warmCard, other.warmCard),
      accent: mix(accent, other.accent),
      wine: mix(wine, other.wine),
      wineDeep: mix(wineDeep, other.wineDeep),
      wineHero: mix(wineHero, other.wineHero),
      wineDark: mix(wineDark, other.wineDark),
      pageCream: mix(pageCream, other.pageCream),
      creamBorder: mix(creamBorder, other.creamBorder),
      whatsapp: mix(whatsapp, other.whatsapp),
      whatsappBorder: mix(whatsappBorder, other.whatsappBorder),
      scrim: mix(scrim, other.scrim),
      emerald800: mix(emerald800, other.emerald800),
      amber700: mix(amber700, other.amber700),
      starGold: mix(starGold, other.starGold),
      heroSoft: mix(heroSoft, other.heroSoft),
    );
  }
}
