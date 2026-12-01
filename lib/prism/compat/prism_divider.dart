// Material Divider 的 Prism 兼容层；用 Prism Divider 渲染，线条颜色取 colorScheme。
library;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// 供 codemod 迁移使用的 Divider 替身。
///
/// [indent]/[endIndent] 会转成水平留白；[color] 为空时取 Prism 分隔线色。
class PrismDivider extends StatelessWidget {
  const PrismDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent = 0,
    this.endIndent = 0,
    this.color,
  });

  final double? height;
  final double? thickness;
  final double indent;
  final double endIndent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final line = p.Divider(
      height: height ?? 16,
      thickness: thickness ?? 0,
    );
    final effectiveColor = color ?? p.Divider.colorOf(context);
    Widget child = line;
    if (color != null) {
      child = Container(
        height: height ?? 16,
        alignment: Alignment.center,
        child: SizedBox(
          height: thickness ?? 1,
          child: ColoredBox(color: effectiveColor),
        ),
      );
    }
    if (indent == 0 && endIndent == 0) return child;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: child,
    );
  }
}
