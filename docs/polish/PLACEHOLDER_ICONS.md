# PLACEHOLDER_ICONS.md: Material icons standing in for hand-drawn art

None left (13 Dec 2026). The owner drew all 33 on one sheet; they are in `assets/drawn/` (black, 400 × 400),
named in `AppIcons.drawn…` and shown through `DrawnIcon` (`lib/shared/widgets/drawn_icon.dart`), which colours
them like `Icon` does. `tool/check_design_tokens.dart` no longer allows any Material icon.

A new icon the same way:
1. Add it to the list in `tool/dev/icon_sheet_test.dart` and run it: `build/icon-sheet/later_icons_to_draw.png`
   has a square per icon with the stand-in inside, pale.
2. The owner draws over it on a layer of their own, switches the sheet's layer off and exports a PNG of the same
   size.
3. `dart run tool/dev/cut_icons.dart <that png> assets/drawn` cuts each drawing out and says where it lies.
