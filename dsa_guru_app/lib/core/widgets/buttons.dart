import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The universal yellow CTA. Use AT MOST ONE per fold (DESIGN.md rule).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      onPressed: onPressed,
      background: AppColors.primary,
      pressedBackground: AppColors.primaryPressed,
      disabledBackground: AppColors.surfaceSoft,
      foreground: AppColors.onPrimary,
      disabledForeground: AppColors.ash,
      label: label,
      icon: icon,
      expand: expand,
    );
  }
}

/// Soft second-tier action on the cream canvas.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      onPressed: onPressed,
      background: AppColors.surfaceSoft,
      pressedBackground: AppColors.hairlineSoft,
      disabledBackground: AppColors.surfaceSoft,
      foreground: AppColors.ink,
      disabledForeground: AppColors.ash,
      label: label,
      icon: icon,
      expand: expand,
    );
  }
}

class _PillButton extends StatefulWidget {
  const _PillButton({
    required this.onPressed,
    required this.background,
    required this.pressedBackground,
    required this.disabledBackground,
    required this.foreground,
    required this.disabledForeground,
    required this.label,
    required this.icon,
    required this.expand,
  });

  final VoidCallback? onPressed;
  final Color background;
  final Color pressedBackground;
  final Color disabledBackground;
  final Color foreground;
  final Color disabledForeground;
  final String label;
  final IconData? icon;
  final bool expand;

  @override
  State<_PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<_PillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final bg = !enabled
        ? widget.disabledBackground
        : _pressed
            ? widget.pressedBackground
            : widget.background;
    final fg = enabled ? widget.foreground : widget.disabledForeground;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: 44,
        width: widget.expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 18, color: fg),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(widget.label, style: AppType.buttonMd.copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}
