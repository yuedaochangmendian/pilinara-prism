// Material Card 的 Prism 兼容层；用 Prism Surface 渲染，elevation 忽略。
library;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// 供 codemod 迁移使用的 Card 替身。
///
/// [color] 为空时取 Prism card 层级的表面色；[shape] 为空时用 Prism 圆角。
class PrismCard extends StatelessWidget {
  const PrismCard({
    super.key,
    this.child,
    this.color,
    this.elevation,
    this.margin,
    this.shape,
    this.clipBehavior = Clip.none,
  });

  final Widget? child;
  final Color? color;
  final double? elevation;
  final EdgeInsetsGeometry? margin;
  final ShapeBorder? shape;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final surface = p.Surface(
      color: color ?? p.SurfaceLevel.card.colorOf(context.colorScheme),
      shape: shape ?? p.AppShape.all(p.AppCorner.md),
      clipBehavior: clipBehavior,
      child: child ?? const SizedBox.shrink(),
    );
    if (margin == null) return surface;
    return Padding(padding: margin!, child: surface);
  }
}
