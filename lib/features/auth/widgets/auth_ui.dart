import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/motion/app_motion_widgets.dart';
import '../../../shared/widgets/drawn_icon.dart';

/// The pieces every sign-in page is made of (Figma "20 · Sign in rework",
/// 411 dp frames): the text styles, the button, the card of fields, the
/// note under it, the tinted picture panel and the page itself.
abstract final class AuthStyle {
  /// Text sits 24 dp from the edges, cards and panels 16.
  static const textSide = 24.0;
  static const cardSide = 16.0;

  /// Nothing grows wider than a phone on a tablet.
  static const maxWidth = 480.0;

  static TextStyle title(BuildContext context) => AppTextStyles.body.copyWith(
    fontSize: 32,
    height: 1.15,
    fontWeight: FontWeight.bold,
    color: context.palette.textPrimary,
  );

  static TextStyle subtitle(BuildContext context) =>
      AppTextStyles.body.copyWith(
        fontSize: 16,
        height: 1.25,
        color: context.palette.textSecondary,
      );

  static TextStyle button(Color color) => AppTextStyles.body.copyWith(
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.bold,
    color: color,
  );

  static TextStyle label(BuildContext context) => AppTextStyles.body.copyWith(
    fontSize: 13,
    height: 1.25,
    color: context.palette.textSecondary,
  );

  static TextStyle caption(BuildContext context) => AppTextStyles.body.copyWith(
    fontSize: 12,
    height: 1.25,
    color: context.palette.textTertiary,
  );

  static TextStyle link(BuildContext context) => AppTextStyles.body.copyWith(
    fontSize: 15,
    height: 1.25,
    color: context.palette.textSecondary,
  );

  /// Figma "Later/Card".
  static List<BoxShadow> cardShadow(BuildContext context) => [
    BoxShadow(
      color: context.palette.shadowCard,
      blurRadius: 9,
      offset: const Offset(0, 4),
    ),
  ];

  /// Figma "Later/Soft card".
  static List<BoxShadow> softShadow(BuildContext context) => [
    BoxShadow(
      color: context.palette.shadowCard,
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}

enum AuthButtonKind { green, white, quiet }

/// The 52 dp button of the sign-in pages: green (the one thing to do),
/// white with a soft shadow (another way), quiet (words only). Busy shows
/// the three dots and takes no taps.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AuthButtonKind.green,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AuthButtonKind kind;

  /// A 20 dp picture before the words (Google's G).
  final String? icon;
  final bool busy;

  static const height = 52.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null && !busy;
    final (fill, ink) = switch (kind) {
      AuthButtonKind.green => (AppColors.brandGreen, AppColors.onAccent),
      AuthButtonKind.white => (palette.surface, palette.textPrimary),
      AuthButtonKind.quiet => (null, palette.textSecondary),
    };
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: AppPressable(
        enabled: enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onPressed : null,
          child: AnimatedOpacity(
            // A button that cannot be pressed yet is paler; a busy one
            // keeps its colour under the dots.
            opacity: onPressed == null && !busy ? 0.45 : 1,
            duration: AppMotion.of(context, AppMotion.fast),
            child: Container(
              height: height,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(height / 2),
                boxShadow: kind == AuthButtonKind.white
                    ? AuthStyle.cardShadow(context)
                    : null,
              ),
              child: ExcludeSemantics(
                child: busy
                    ? LoaderDots(
                        color: kind == AuthButtonKind.green
                            ? AppColors.onAccent
                            : null,
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon case final icon?) ...[
                            Image.asset(icon, width: 20, height: 20),
                            const SizedBox(width: 10),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                maxLines: 1,
                                style: AuthStyle.button(ink),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The white card the fields sit in, a hairline between them; a red edge
/// when what was typed was refused.
class AuthFieldCard extends StatelessWidget {
  const AuthFieldCard({super.key, required this.children, this.error = false});

  final List<Widget> children;
  final bool error;

  static const radius = 20.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.standard),
      margin: const EdgeInsets.symmetric(horizontal: AuthStyle.cardSide),
      // Drawn over the card, so the fields do not move when it shows.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: error ? AppColors.danger : palette.cardBorder,
          width: error ? 1.5 : 1,
        ),
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AuthStyle.cardShadow(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 1,
                  child: ColoredBox(color: palette.divider),
                ),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// One field of an [AuthFieldCard]: a small grey label over the typed
/// words. A password gets the eye that shows and hides it.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.password = false,
    this.prefix,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.focusNode,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;

  /// Shown while nothing is typed; the label when null.
  final String? hint;
  final bool password;

  /// Grey words before the typed ones ("@").
  final String? prefix;

  /// At the right edge (the check of a free username).
  final Widget? trailing;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final int? maxLength;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final words = AppTextStyles.body.copyWith(
      fontSize: 17,
      height: 1.2,
      color: palette.textPrimary,
    );
    final hidden = widget.password && _hidden;
    // The whole row takes the tap, its label and its edges too.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? _focus.requestFocus : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: _row(context, words, hidden),
      ),
    );
  }

  Widget _row(BuildContext context, TextStyle words, bool hidden) {
    final palette = context.palette;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Text(
                    widget.label,
                    style: AuthStyle.caption(
                      context,
                    ).copyWith(color: palette.textSecondary),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    if (widget.prefix case final prefix?)
                      Text(
                        prefix,
                        style: words.copyWith(color: palette.textSecondary),
                      ),
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        obscureText: hidden,
                        // A password is never learnt by the keyboard.
                        enableSuggestions: !widget.password,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: !widget.password,
                        keyboardType: widget.password
                            ? TextInputType.visiblePassword
                            : widget.keyboardType,
                        textInputAction: widget.textInputAction,
                        textCapitalization: widget.textCapitalization,
                        autofillHints: widget.autofillHints,
                        maxLength: widget.maxLength,
                        autofocus: widget.autofocus,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        cursorColor: AppColors.brandGreen,
                        style: words,
                        decoration: InputDecoration(
                          labelText: null,
                          hintText: widget.hint ?? widget.label,
                          hintStyle: words.copyWith(color: palette.textMuted),
                          counterText: '',
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.password)
            Semantics(
              button: true,
              label: _hidden ? l10n.authShowPassword : l10n.authHidePassword,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _hidden = !_hidden),
                child: SizedBox(
                  width: 44,
                  height: 40,
                  child: Center(
                    child: AppSwap(
                      child: Image.asset(
                        _hidden
                            ? AppIcons.authPasswordHidden
                            : AppIcons.authPasswordShown,
                        key: ValueKey(_hidden),
                        width: 22,
                        height: 22,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else if (widget.trailing case final trailing?)
            SizedBox(width: 44, height: 40, child: Center(child: trailing))
          else
            const SizedBox(width: 8, height: 40),
        ],
      ),
    );
  }
}

enum AuthNoteTone { hint, error, good }

/// A line or two under a card: what is wrong (red, read out at once), a
/// hint (grey) or good news (green). Grows in and out with [AppSize]
/// around it.
class AuthNote extends StatelessWidget {
  const AuthNote(this.text, {super.key, this.tone = AuthNoteTone.hint});

  final String text;
  final AuthNoteTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (tone) {
      AuthNoteTone.hint => palette.textSecondary,
      AuthNoteTone.error => AppColors.danger,
      AuthNoteTone.good => palette.accentText,
    };
    return Semantics(
      liveRegion: tone == AuthNoteTone.error,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 10, 32, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (tone == AuthNoteTone.error) ...[
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: DrawnIcon(AppIcons.drawnInfo, size: 15, color: color),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                text,
                style: AuthStyle.label(context).copyWith(
                  color: color,
                  fontWeight: tone == AuthNoteTone.hint
                      ? FontWeight.normal
                      : FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "or" between two hairlines.
class AuthOr extends StatelessWidget {
  const AuthOr({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget line() => Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: palette.divider)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AuthStyle.textSide),
      child: Row(
        children: [
          line(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              context.l10n.authOr,
              style: AuthStyle.label(
                context,
              ).copyWith(color: palette.textTertiary),
            ),
          ),
          line(),
        ],
      ),
    );
  }
}

/// "New to Later?  **Create an account**": grey words and a bold link,
/// one tap target of at least 44 dp.
class AuthLinkLine extends StatelessWidget {
  const AuthLinkLine({
    super.key,
    required this.text,
    required this.link,
    required this.onTap,
  });

  final String text;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = AuthStyle.link(context);
    return Semantics(
      button: true,
      label: '$text $link',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: ExcludeSemantics(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$text  '),
                    TextSpan(
                      text: link,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: context.palette.textPrimary,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dots under a row of pages: the current one a green bar, growing
/// and shrinking as the pages slide ([page] may sit between two).
class AuthDots extends StatelessWidget {
  const AuthDots({super.key, required this.count, required this.page});

  final int count;
  final double page;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Builder(
              builder: (context) {
                // 1 on its page, 0 a whole page away.
                final near = (1 - (page - i).abs()).clamp(0.0, 1.0);
                return Container(
                  width: 8 + 12 * near,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      palette.disabled,
                      AppColors.brandGreen,
                      near,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// The two bars at the top right of the account steps.
class AuthSteps extends StatelessWidget {
  const AuthSteps({super.key, required this.step, this.of = 2});

  final int step;
  final int of;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.authStepOf(step, of),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= of; i++)
          Container(
            width: 28,
            height: 4,
            margin: const EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              color: i <= step
                  ? AppColors.brandGreen
                  : context.palette.disabled,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}

/// The rounded, softly tinted panel a page's picture sits in.
class AuthPanel extends StatelessWidget {
  const AuthPanel({
    super.key,
    required this.tint,
    required this.child,
    this.strength = 0.2,
  });

  /// Mixed into the card colour at [strength].
  final Color tint;
  final double strength;
  final Widget child;

  static const radius = 30.0;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: ColoredBox(
      color: Color.alphaBlend(
        tint.withValues(alpha: strength),
        context.palette.surface,
      ),
      child: child,
    ),
  );
}

/// A page's picture in its panel, between two bits of spare room: as tall
/// as the Figma panel (379 x 372) where the phone is tall enough, shorter
/// on a small one, never taller (the picture would float in it). Goes in
/// a Column, with the page's words under it.
class AuthHero extends StatelessWidget {
  const AuthHero({
    super.key,
    required this.tint,
    required this.strength,
    required this.child,
  });

  final Color tint;
  final double strength;
  final Widget child;

  /// The Figma panel's height for its width.
  static const _shape = 372 / 379;

  @override
  Widget build(BuildContext context) => Flexible(
    flex: 20,
    child: LayoutBuilder(
      builder: (context, box) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: (box.maxWidth - 2 * AuthStyle.cardSide) * _shape,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AuthStyle.cardSide),
          child: AuthPanel(
            tint: tint,
            strength: strength,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
}

/// A sign-in page: the page colour, a row on top (back arrow or a quiet
/// word, the steps), the title and the words under it, then [children]
/// in a scroll that makes room for the keyboard, and [footer] at the
/// bottom when the page is taller than its content.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
    this.leading,
    this.onLeading,
    this.step,
    this.footer,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// The back arrow; none when null.
  final VoidCallback? onBack;

  /// A quiet word in the arrow's place ("Log out").
  final String? leading;
  final VoidCallback? onLeading;

  /// Which of the two account steps this is.
  final int? step;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AuthStyle.maxWidth),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthTopRow(
                          onBack: onBack,
                          leading: leading,
                          onLeading: onLeading,
                          step: step,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AuthStyle.textSide,
                            16,
                            AuthStyle.textSide,
                            0,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(title, style: AuthStyle.title(context)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AuthStyle.textSide,
                            7,
                            AuthStyle.textSide,
                            24,
                          ),
                          child: Text(
                            subtitle,
                            style: AuthStyle.subtitle(context),
                          ),
                        ),
                        ...children,
                        const Spacer(),
                        if (footer case final footer?) footer,
                        const SizedBox(height: 16),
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

/// The 52 dp row over a sign-in page's title.
class AuthTopRow extends StatelessWidget {
  const AuthTopRow({
    super.key,
    this.onBack,
    this.leading,
    this.onLeading,
    this.step,
  });

  final VoidCallback? onBack;
  final String? leading;
  final VoidCallback? onLeading;
  final int? step;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (onBack != null)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Semantics(
                button: true,
                label: context.l10n.commonBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBack,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: Image.asset(
                        AppIcons.goBack,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else if (leading case final leading?)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onLeading,
              child: Container(
                height: 44,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: AuthStyle.textSide,
                ),
                child: Text(
                  leading,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (step case final step?)
            Padding(
              padding: const EdgeInsets.only(right: AuthStyle.textSide),
              child: AuthSteps(step: step),
            ),
        ],
      ),
    );
  }
}
