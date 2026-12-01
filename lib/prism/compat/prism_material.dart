// Material 容器的 Prism 兼容层：只保留表面/裁剪/圆角语义。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

class PrismMaterial extends StatelessWidget {
  const PrismMaterial({
    super.key,
    this.type,
    this.color,
    this.elevation,
    this.borderRadius,
    this.shape,
    this.clipBehavior = Clip.none,
    this.shadowColor,
    this.surfaceTintColor,
    this.textStyle,
    this.animationDuration,
    this.borderOnForeground = true,
    this.child,
  });

  final m.MaterialType? type;
  final Color? color;
  final double? elevation;
  final BorderRadius? borderRadius;
  final ShapeBorder? shape;
  final Clip clipBehavior;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final TextStyle? textStyle;
  final Duration? animationDuration;
  final bool borderOnForeground;
  final Widget? child;

  bool get _transparent =>
      color == const Color(0x00000000) ||
      (type != null && type.toString().contains('transparency'));

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final effectiveShape = shape ??
        (type == m.MaterialType.circle
            ? const CircleBorder()
            : borderRadius == null
            ? null
            : RoundedRectangleBorder(borderRadius: borderRadius!));
    return p.Surface(
      color: _transparent
          ? const Color(0x00000000)
          : color ?? p.SurfaceLevel.card.colorOf(scheme),
      shape: effectiveShape,
      clipBehavior: clipBehavior,
      elevation: elevation ?? 0,
      shadowColor: shadowColor,
      textStyle: textStyle,
      child: child ?? const SizedBox.shrink(),
    );
  }
}
