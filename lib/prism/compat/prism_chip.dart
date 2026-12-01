// Material Chip 家族的最小 Prism 兼容层：用 p.PressSurface 绘制 Prism 胶囊，
// 支持常用字段；颜色来自 context.colorScheme，字体走 p.AppTextStyle。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/icons/icons.dart' as pi;
import 'package:prism_ui/prism_ui.dart' as p;
import 'package:prism_ui/prism_ui.dart' show ColorScheme;

/// Prism 胶囊基类。[avatar]/[label] 与 Material Chip 一致。
class PrismChip extends StatelessWidget {
  const PrismChip({
    super.key,
    required this.label,
    this.avatar,
    this.onPressed,
    this.onDeleted,
    this.selected = false,
    this.selectedColor,
    this.backgroundColor,
    this.labelStyle,
    this.visualDensity,
    this.padding,
    this.shape,
    this.side,
    this.deleteIcon,
    this.deleteIconColor,
    this.labelPadding,
    this.color,
    this.isEnabled = true,
    this.tooltip,
    this.autofocus = false,
    this.focusNode,
    this.clipBehavior = Clip.none,
  });

  final Widget label;
  final Widget? avatar;
  final VoidCallback? onPressed;
  final VoidCallback? onDeleted;
  final bool selected;
  final Color? selectedColor;
  final Color? backgroundColor;
  final TextStyle? labelStyle;
  final m.VisualDensity? visualDensity;
  final EdgeInsetsGeometry? padding;
  final OutlinedBorder? shape;
  final BorderSide? side;
  final Widget? deleteIcon;
  final Color? deleteIconColor;
  final EdgeInsetsGeometry? labelPadding;
  final Object? color;
  final bool isEnabled;
  final String? tooltip;
  final bool autofocus;
  final FocusNode? focusNode;
  final Clip clipBehavior;

  /// 子类覆盖点击行为（选中切换 / 过滤回调）。
  VoidCallback? get effectiveOnPressed => onPressed ?? onDeleted;

  Color? backgroundOf(ColorScheme colorScheme) => backgroundColor;

  @override
  Widget build(BuildContext context) => _buildChip(context, effectiveOnPressed);

  Widget _buildChip(BuildContext context, VoidCallback? pressed) {
    final colorScheme = context.colorScheme;
    final density = visualDensity ?? m.VisualDensity.standard;
    final vertical = density.vertical * 2;
    final horizontal = density.horizontal * 2;
    final basePadding =
        (padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 4))
            .resolve(Directionality.maybeOf(context) ?? TextDirection.ltr);
    final resolvedPadding =
        basePadding +
        EdgeInsets.only(
          left: horizontal,
          right: horizontal,
          top: vertical,
          bottom: vertical,
        );
    final labelGap = labelPadding ?? const EdgeInsets.symmetric(horizontal: 4);
    final background = backgroundOf(colorScheme);
    final fill = selected
        ? (selectedColor ?? background ?? colorScheme.primary)
        : (background ?? colorScheme.surfaceContainerHighest);
    final foreground = selected && selectedColor == null && background == null
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;
    final style =
        (labelStyle ??
                p.AppTextStyle.subheadline.of(
                  context,
                  emphasized: true,
                ))
            .copyWith(color: foreground);
    final effectiveShape = shape ?? p.AppShape.full;
    final effectiveSide = side ?? BorderSide.none;

    Widget body = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (avatar case final avatar?) ...[avatar, const SizedBox(width: 6)],
        Padding(
          padding: labelGap,
          child: DefaultTextStyle(style: style, child: label),
        ),
        if (onDeleted != null) ...[
          const SizedBox(width: 2),
          GestureDetector(
            onTap: isEnabled ? onDeleted : null,
            child: IconTheme(
              data: IconThemeData(
                color: deleteIconColor ?? foreground,
                size: 16,
              ),
              child: deleteIcon ?? const _CloseGlyph(),
            ),
          ),
        ],
      ],
    );

    Widget chip = p.PressSurface(
      fill: isEnabled ? fill : colorScheme.onSurface.opacity12,
      shape: effectiveShape.copyWith(side: effectiveSide),
      inkColor: foreground,
      onPressed: isEnabled ? pressed : null,
      selected: selected,
      padding: resolvedPadding,
      textStyle: style,
      clipsChild: clipBehavior != Clip.none,
      child: body,
    );
    final tip = tooltip;
    if (tip case final tip?) {
      chip = p.Tooltip(message: tip, child: chip);
    }
    return Semantics(
      selected: selected,
      enabled: isEnabled,
      child: chip,
    );
  }
}

/// 操作型胶囊：点按触发动作，不做选中态。
class PrismActionChip extends PrismChip {
  const PrismActionChip({
    super.key,
    required super.label,
    super.avatar,
    super.onPressed,
    super.backgroundColor,
    super.labelStyle,
    super.visualDensity,
    super.padding,
    super.shape,
    super.side,
    super.isEnabled,
    super.tooltip,
  });

  @override
  Color? backgroundOf(ColorScheme colorScheme) =>
      backgroundColor ?? colorScheme.surfaceContainerHighest;
}

/// 过滤型胶囊：选中态用主色填充，点击回调携带新的选中值。
class PrismFilterChip extends PrismChip {
  const PrismFilterChip({
    super.key,
    required super.label,
    super.avatar,
    required this.onSelected,
    super.selected,
    super.selectedColor,
    super.backgroundColor,
    super.labelStyle,
    super.visualDensity,
    super.padding,
    super.shape,
    super.side,
    super.isEnabled,
    super.tooltip,
  });

  final ValueChanged<bool>? onSelected;

  @override
  VoidCallback? get effectiveOnPressed =>
      onSelected == null ? null : () => onSelected!(!selected);
}

class _CloseGlyph extends StatelessWidget {
  const _CloseGlyph();

  @override
  Widget build(BuildContext context) =>
      const pi.GlyphIcon(pi.Glyphs.close, size: 16);
}
