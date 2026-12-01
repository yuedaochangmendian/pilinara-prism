// Material ListTile 的 Prism 兼容层；用 Prism ListRow 渲染，未支持的字段可编译但忽略。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// 供 codemod 迁移使用的 ListTile 替身。
///
/// 仅布局字段 leading/title/subtitle/trailing/contentPadding/minTileHeight
/// 会映射到 [p.ListRow]；其余 Material 参数保留在构造函数里但忽略。
class PrismListTile extends StatelessWidget {
  const PrismListTile({
    super.key,
    this.safeArea = false,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.isThreeLine,
    this.dense,
    this.visualDensity,
    this.shape,
    this.style,
    this.selectedColor,
    this.iconColor,
    this.textColor,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.leadingAndTrailingTextStyle,
    this.contentPadding,
    this.enabled = true,
    this.onTap,
    this.onTapUp,
    this.onLongPress,
    this.onSecondaryTap,
    this.onSecondaryTapUp,
    this.onFocusChange,
    this.mouseCursor,
    this.selected = false,
    this.focusColor,
    this.hoverColor,
    this.splashColor,
    this.focusNode,
    this.autofocus = false,
    this.tileColor,
    this.selectedTileColor,
    this.enableFeedback,
    this.horizontalTitleGap,
    this.minVerticalPadding,
    this.minLeadingWidth,
    this.minTileHeight,
    this.titleAlignment,
    this.internalAddSemanticForOnTap = true,
    this.statesController,
  });

  final bool safeArea;
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final bool? isThreeLine;
  final bool? dense;
  final m.VisualDensity? visualDensity;
  final ShapeBorder? shape;
  final m.ListTileStyle? style;
  final Color? selectedColor;
  final Color? iconColor;
  final Color? textColor;
  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final TextStyle? leadingAndTrailingTextStyle;
  final EdgeInsetsGeometry? contentPadding;
  final bool enabled;
  final VoidCallback? onTap;
  final Object? onTapUp;
  final VoidCallback? onLongPress;
  final Object? onSecondaryTap;
  final Object? onSecondaryTapUp;
  final ValueChanged<bool>? onFocusChange;
  final Object? mouseCursor;
  final bool selected;
  final Color? focusColor;
  final Color? hoverColor;
  final Color? splashColor;
  final Object? focusNode;
  final bool autofocus;
  final Color? tileColor;
  final Color? selectedTileColor;
  final bool? enableFeedback;
  final double? horizontalTitleGap;
  final double? minVerticalPadding;
  final double? minLeadingWidth;
  final double? minTileHeight;
  final Object? titleAlignment;
  final bool internalAddSemanticForOnTap;
  final Object? statesController;

  @override
  Widget build(BuildContext context) {
    final padding =
        contentPadding ?? const EdgeInsets.symmetric(horizontal: 16);
    final row = p.ListRow(
      leading: leading,
      title: title ?? const SizedBox.shrink(),
      subtitle: subtitle,
      trailing: trailing,
      padding: padding,
      horizontalTitleGap: horizontalTitleGap,
      minVerticalPadding: minVerticalPadding,
      minHeight: minTileHeight,
    );
    final background = selected ? (selectedTileColor ?? tileColor) : tileColor;
    Widget child = row;
    if (background != null) {
      child = DecoratedBox(
        decoration: BoxDecoration(color: background),
        child: child,
      );
    }
    if (!enabled) {
      child = Opacity(opacity: 0.38, child: child);
    }
    if (selected) {
      child = Semantics(selected: true, child: child);
    }
    final onTap = enabled ? this.onTap : null;
    final onLongPress = enabled ? this.onLongPress : null;
    final interactive = onTap ?? onLongPress;
    if (interactive == null) return child;
    return Semantics(
      button: internalAddSemanticForOnTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: child,
      ),
    );
  }
}
