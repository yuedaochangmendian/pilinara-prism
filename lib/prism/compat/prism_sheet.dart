// Material 底部弹层的 Prism 兼容层：形状 API 保留，渲染走 p.showSheet。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// 仿 Material showModalBottomSheet。
///
/// 移动端用 [p.showSheet]（Prism 拖动手感），平板/桌面由 Prism 自动改为侧边
/// 弹层；[isScrollControlled] 时改用 [p.showSnapSheet] 以适配可滚动内容。
/// backgroundColor 通过 SheetProps 透传；elevation/shape/clipBehavior/
/// constraints/useSafeArea/enableDrag 等参数保留在签名里但 Prism 弹层不支持，
/// 以忽略处理；[isDismissible] 在 Prism 弹层始终可点击遮罩关闭。
Future<T?> prismShowSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool useSafeArea = false,
  bool isDismissible = true,
  bool enableDrag = true,
  m.Color? backgroundColor,
  double? elevation,
  m.ShapeBorder? shape,
  m.Clip? clipBehavior,
  m.BoxConstraints? constraints,
  m.Color? barrierColor,
  String? barrierLabel,
  Object? routeSettings,
  bool useRootNavigator = false,
  double? scrollControlDisabledMaxHeightRatio,
  Object? transitionAnimationController,
  Object? anchorPoint,
  Object? showDragHandle,
  Object? sheetAnimationStyle,
}) {
  Widget content = Builder(builder: builder);
  if (useSafeArea) {
    content = SafeArea(top: false, bottom: true, child: content);
  }
  if (isScrollControlled) {
    return p.showSnapSheet<T>(
      context,
      builder: (sheetContext, controller) => content,
    );
  }
  return p.showSheet<T>(
    context: context,
    builder: (_) => content,
    props: p.SheetProps(backgroundColor: backgroundColor),
  );
}

/// 操作菜单的一条数据：标题与点击回调。
@immutable
class PrismAction {
  const PrismAction({required this.title, required this.onPressed});

  final String title;
  final VoidCallback onPressed;
}

/// Prism 列表行风格的操作弹层，替代 SimpleDialog 操作菜单。
///
/// 直接 push [p.showFloatingDialog] false 会遮挡，这里用 [prismShowSheet]，
/// 让菜单从底部升起；点击任一项后先关闭弹层再执行动作。
class PrismActionSheet extends StatelessWidget {
  const PrismActionSheet({
    super.key,
    required this.title,
    required this.actions,
    this.cancelText = '取消',
  });

  final String title;
  final List<PrismAction> actions;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: Text(
            title,
            style: p.AppTextStyle.headline.of(context),
            textAlign: TextAlign.center,
          ),
        ),
        for (final action in actions)
          _actionRow(
            context,
            label: action.title,
            foreground: colorScheme.onSurface,
            onPressed: action.onPressed,
          ),
        const p.Divider(height: 12, thickness: 0),
        _actionRow(
          context,
          label: cancelText,
          foreground: colorScheme.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
      ],
    );
  }

  Widget _actionRow(
    BuildContext context, {
    required String label,
    required Color foreground,
    required VoidCallback onPressed,
  }) {
    final row = p.ListRow(
      title: Text(
        label,
        textAlign: TextAlign.center,
        style: p.AppTextStyle.body.of(context).copyWith(color: foreground),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: p.PressSurface(
        fill: p.SurfaceLevel.block.colorOf(context.colorScheme),
        shape: p.AppShape.all(p.AppCorner.md),
        onPressed: () {
          Navigator.of(context).pop();
          onPressed();
        },
        child: row,
      ),
    );
  }
}
