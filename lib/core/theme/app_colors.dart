import 'package:flutter/material.dart';

/// Colours that are the same in light and dark: brand and accent colours,
/// and content drawn on them or on photos. Everything that changes with the
/// theme (surfaces, text, greys, dividers, shadows) is in AppPalette
/// (`context.palette`). Values reproduce the original design exactly (see
/// docs/refactor/DESIGN_SPEC.md §2); do not "tidy" them.
abstract final class AppColors {
  // Brand and accents
  static const brandGreen = Color(0xFF56C92E);
  static const placeYellow = Color(0xFFFFD900);
  static const danger = Color(0xFFFD4140);

  // The capsule colours as the pins draw them (assets/icons/map/pin_*.png).
  /// The colours of towns and places in "My capsules": each town its own
  /// (owner, 12 Dec), in the order the towns were first left a capsule in.
  /// The first six are the capsules' own; after them every next one is a
  /// golden-angle step round the colour wheel, in three strengths, so even
  /// a traveller's fortieth town gets a colour no other town has.
  static const _placeShades = [
    Color(0xFFF84038),
    Color(0xFF38A8F8),
    Color(0xFFF8C830),
    Color(0xFF50C028),
    Color(0xFFC038E8),
    Color(0xFFF09038),
  ];

  static Color placeShade(int index) {
    if (index < _placeShades.length) return _placeShades[index];
    final n = index - _placeShades.length;
    const strengths = [(0.78, 0.52), (0.62, 0.70), (0.70, 0.36)];
    final (saturation, lightness) = strengths[n % strengths.length];
    return HSLColor.fromAHSL(
      1,
      (163 + n * 137.508) % 360,
      saturation,
      lightness,
    ).toColor();
  }

  static const capsuleRed = Color(0xFFF84038);
  static const capsuleBlue = Color(0xFF38A8F8);
  static const capsuleGreen = Color(0xFF50C028);
  static const capsuleYellow = Color(0xFFF8C830);
  static const capsuleOrange = Color(0xFFF09038);
  static const capsulePurple = Color(0xFFC038E8);

  // Opening a capsule (Figma page 23, D2/D3): a steel time capsule in the
  // dark, its brass plate, the paper scroll and its string, the light inside.
  static const unsealInk = Color(0xFF1B1E23);
  static const unsealSteelDark = Color(0xFF4A5059);
  static const unsealSteelMid = Color(0xFF6C727C);
  static const unsealSteel = Color(0xFFA4AAB4);
  static const unsealSteelPale = Color(0xFFC9CED6);
  static const unsealSteelLight = Color(0xFFF4F6F9);
  static const unsealBrass = Color(0xFFCBA24B);
  static const unsealBrassLight = Color(0xFFF0D58A);
  static const unsealBrassInk = Color(0xFF4A3A12);
  static const unsealPaper = Color(0xFFFFFDF4);
  static const unsealPaperMid = Color(0xFFEFE8D4);
  static const unsealPaperShade = Color(0xFFC4BAA0);
  static const unsealPaperEdge = Color(0xFF7D755F);
  static const unsealTwine = Color(0xFF8A5A2B);
  static const unsealLight = Color(0xFFFFE27A);
  static const unsealEarth = Color(0xFF6E5A3A);
  static const materialRed = Color(0xFFF44336);
  static const redAccent = Color(0xFFFF5252);
  static const errorPopup = Color(0xFFFF5757);
  static const infoBlue = Color(0xFF2196F3);
  static const viewProfileBlue = Color(0xFF3690FF);
  static const neutralButton = Color(0xFF6C757D);
  static const pendingYellow = Color(0xFFFDDB07);
  static const warningOrange = Color(0xFFFF9800);

  // The passport (Figma Foundations: passport/paper, passport/ink): a
  // printed booklet, the same in light and dark.
  static const passportPaper = Color(0xFFF3EBD6);
  static const passportInk = Color(0xFF5E553F);

  /// The leather of the booklet (Figma passport/cover); also a stamp colour
  /// ("Forest").
  static const passportCover = Color(0xFF1E4A2D);
  static const passportText = Color(0xFF000000);
  static const passportShadow = Color(0x2E000000);

  // The Passport's light paper (Figma page 19, P2, owner 3 Dec): near-white
  // paper, its page edges and hairlines, the print, and the foil.
  static const passportPaperLight = Color(0xFFFBFAF6);
  static const passportEdge = Color(0xFFEEEBE3);
  static const passportHairline = Color(0xFFDAD4C4);
  static const passportPrint = Color(0xFF342E21);
  static const passportFoil = Color(0xFFC9A44C);
  static const passportFoilDark = Color(0xFF96732D);
  static const passportFoilLight = Color(0xFFF0D896);
  static const passportSignature = Color(0xFF203C8C);

  /// The laminate's rainbow sheen.
  static const holoPink = Color(0xFFFFAAD2);
  static const holoBlue = Color(0xFF96E6FF);
  static const holoYellow = Color(0xFFFFF096);
  static const holoViolet = Color(0xFFBEA0FF);

  /// The stamps' inks, one per country: deeper than the capsule colours,
  /// like ink on paper.
  static const stampGreen = Color(0xFF2F8A16);
  static const stampRed = Color(0xFFD0342C);
  static const stampOrange = Color(0xFFDE780A);
  static const stampBlue = Color(0xFF1E68C4);
  static const stampPurple = Color(0xFF8A35B8);

  // The winter snow (lib/features/snow), the same in light and dark: white,
  // shaded with a cold blue so that it shows on white bars and pages too.
  static const snow = Color(0xFFFFFFFF);
  static const snowShade = Color(0xFFCFDDEB);

  /// Its soft edges, nearly see-through: dark enough to vanish on dark pages.
  static const snowShadow = Color(0xFF0B2E5C);

  // The drawn pictures of the sign-in pages (Figma "20 · Sign in rework"):
  // a photo's sky, and a map's water, park and blocks.
  static const artSkyTop = Color(0xFF6FC2FF);
  static const artSkyBottom = Color(0xFFE3F2FD);
  static const artWater = Color(0xFFBBDEFB);
  static const artPark = Color(0xFFCFEEC2);
  static const artBlock = Color(0xFFEAEAEA);
  static const artInk = Color(0xFF141414);

  // Content on colour and on photos: the same in light and dark.
  /// Text and icons on brand green, danger red, info blue.
  static const onAccent = Color(0xFFFFFFFF);

  // The MapLibre map's ground (assets/map/style_*.json, the Google map's
  // palette): shown until the map has drawn, so a cold start has no white.
  static const mapGroundLight = Color(0xFFF3F3F0);
  static const mapGroundDark = Color(0xFF1B1B1B);

  /// Text and icons drawn over photos and the camera preview.
  static const onMedia = Color(0xFFFFFFFF);
  static const onMediaMuted = Color(0xB3FFFFFF);

  /// Dark veils over photos (gradients, captions, the camera).
  static const mediaScrim = Color(0x73000000);
  static const mediaScrimStrong = Color(0xDD000000);
  static const mediaBlack = Color(0xFF000000);

  /// The white of a map pin's clock face, as in its artwork.
  static const pinFace = Color(0xFFFDFDFD);
  static const mediaShade = Color(0x78000000);

  /// Darker shades of [infoBlue] for text on its tinted cards.
  static const infoBlue600 = Color(0xFF1E88E5);
  static const infoBlue700 = Color(0xFF1976D2);
}
