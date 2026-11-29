import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/app_settings.dart';

/// Visual palette preset selector displaying live color swatches for every
/// theme option in [AppPalettePreset].
class ThemePresetPicker extends StatelessWidget {
  const ThemePresetPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppPalettePreset selected;
  final ValueChanged<AppPalettePreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppPalettePreset.values.map((preset) {
        final isSelected = preset == selected;
        final swatch = AppTheme.previewColorsFor(preset, brightness);

        return InkWell(
          key: Key('palette_preset_${preset.name}'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => onSelected(preset),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? swatch.primary.withAlpha(28)
                  : theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? swatch.primary
                    : theme.colorScheme.outlineVariant,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [swatch.primary, swatch.secondary],
                    ),
                    border: Border.all(color: swatch.canvas, width: 2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  preset.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? swatch.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: swatch.primary,
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
