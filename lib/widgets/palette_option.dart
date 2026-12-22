// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/palette.dart';
import '../theme.dart';

/// One tappable row in the palette selector: a name, the palette's three
/// colours and a check mark when it is the current one.
class PaletteOption extends StatelessWidget {
  const PaletteOption({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final Palette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor =
        selected ? theme.colorScheme.primary : theme.colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: borderColor, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: kSpaceWithinGroup,
              vertical: 14,
            ),
            child: Row(
              children: [
                _Swatches(palette: palette),
                const SizedBox(width: kSpaceWithinGroup),
                Expanded(
                  child: Text(
                    palette.name,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                if (selected)
                  Icon(Icons.check, color: theme.colorScheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Background, foreground and accent, left to right.
class _Swatches extends StatelessWidget {
  const _Swatches({required this.palette});

  final Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(palette.background),
        const SizedBox(width: 4),
        _dot(palette.foreground),
        const SizedBox(width: 4),
        _dot(palette.accent),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: palette.border),
      ),
    );
  }
}
