// Material FloatingActionButton 的 Prism 兼容层。
library;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// Material 形状的悬浮按钮；用 Prism 圆形表面 + 按压缩放绘制。
class PrismFab extends StatelessWidget {
  const PrismFab({
    super.key,
    required this.onPressed,
    this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.shape,
    this.mini = false,
    this.isExtended = false,
    this.label,
    this.heroTag,
  });

  final VoidCallback? onPressed;
  final Widget? child;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final ShapeBorder? shape;
  final bool mini;
  final bool isExtended;
  final Widget? label;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final size = mini ? 40.0 : 56.0;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (child != null)
          IconTheme.merge(
            data: IconThemeData(
              color: foregroundColor ?? scheme.onPrimary,
              size: mini ? 20 : 24,
            ),
            child: child!,
          ),
        if (label != null) ...[
          const SizedBox(width: 8),
          DefaultTextStyle.merge(
            style: p.AppTextStyle.subheadline.of(context).copyWith(
              color: foregroundColor ?? scheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
            child: label!,
          ),
        ],
      ],
    );
    final button = p.Card(
      onPressed: onPressed,
      radius: isExtended ? size / 2 : null,
      fill: backgroundColor ?? scheme.primary,
      shape: shape == null || shape is OutlinedBorder
          ? shape as OutlinedBorder?
          : null,
      child: SizedBox(
        height: size,
        width: isExtended ? null : size,
        child: Padding(
          padding: isExtended
              ? const EdgeInsets.symmetric(horizontal: 20)
              : EdgeInsets.zero,
          child: Center(child: content),
        ),
      ),
    );
    final tooltip = this.tooltip;
    if (tooltip == null) {
      return button;
    }
    return p.Tooltip(message: tooltip, child: button);
  }
}
