// Material 对话框家族的 Prism 兼容层：保留形状 API，渲染走 p.AlertDialog。
library;

import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart'
    show CustomPopupMenuItem;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/icons/icons.dart' as pi;
import 'package:prism_ui/prism_ui.dart' as p;

/// Material AlertDialog 形状的 Prism 替身。
///
/// [title] 同时接受 String 与 Widget；Prism 的 [p.AlertDialog] 已有 titleWidget，
/// String 标题会转成居中文本。[backgroundColor] 通过替换浮动层级的色值生效；
/// elevation/shape/actionsPadding/scrollable/clipBehavior 等 Prism 不支持的字段保留在
/// 构造函数里以便迁移期调用点无需改动，但不参与绘制。
class PrismAlertDialog extends StatelessWidget {
  const PrismAlertDialog({
    super.key,
    this.title,
    this.titleWidget,
    this.content,
    this.actions,
    this.actionsPadding,
    this.insetPadding,
    this.backgroundColor,
    this.elevation,
    this.scrollable = true,
    this.shape,
    this.alignment,
    this.icon,
    this.iconColor,
    this.iconPadding,
    this.titlePadding,
    this.titleTextStyle,
    this.contentTextStyle,
    this.semanticLabel,
    this.clipBehavior,
    this.contentPadding,
    this.constraints,
    this.surfaceTintColor,
    this.shadowColor,
  });

  /// String 或 Widget；Widget 优先作为 [titleWidget] 渲染。
  final Object? title;
  final Widget? titleWidget;
  final Widget? content;
  final List<Widget>? actions;

  // 以下字段为 Material 形状 API，Prism 对话框不支持时忽略。
  final EdgeInsets? actionsPadding;
  final EdgeInsets? insetPadding;
  final m.Color? backgroundColor;
  final double? elevation;
  final bool scrollable;
  final Object? shape;
  final m.AlignmentGeometry? alignment;
  final Object? icon;
  final Object? iconColor;
  final Object? iconPadding;
  final EdgeInsets? titlePadding;
  final m.TextStyle? titleTextStyle;
  final m.TextStyle? contentTextStyle;
  final Object? semanticLabel;
  final m.Clip? clipBehavior;
  final EdgeInsets? contentPadding;
  final m.BoxConstraints? constraints;
  final m.Color? surfaceTintColor;
  final m.Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final resolvedTitleWidget = _buildTitle(context);
    Widget dialog = p.AlertDialog(
      title: resolvedTitleWidget == null
          ? (title is String ? title! as String : ' ')
          : '',
      titleWidget: resolvedTitleWidget,
      trailing: icon is Widget ? icon! as Widget : null,
      actions: actions,
      padding: contentPadding,
      child: content,
    );

    // Prism 用浮动表面层级决定背景；改色时复制 ColorScheme 的对应层级色。
    final background = backgroundColor;
    if (background != null) {
      final colorScheme = context.colorScheme.copyWith(
        surfaceBright: background,
        surfaceContainer: background,
        surfaceContainerHigh: background,
      );
      dialog = p.Theme(
        data: p.Theme.of(context).copyWith(colorScheme: colorScheme),
        child: dialog,
      );
    }

    final inset = insetPadding;
    if (inset != null) {
      dialog = Padding(padding: inset, child: dialog);
    }
    final alignment = this.alignment;
    if (alignment != null && alignment != Alignment.center) {
      dialog = Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: dialog,
      );
    }
    return dialog;
  }

  Widget? _buildTitle(BuildContext context) {
    final explicit = titleWidget;
    if (explicit != null) {
      final style = titleTextStyle;
      return style == null
          ? explicit
          : DefaultTextStyle(style: style, child: explicit);
    }
    final value = title;
    if (value is Widget) {
      final style = titleTextStyle;
      return style == null ? value : DefaultTextStyle(style: style, child: value);
    }
    if (value is String) {
      return Text(
        value,
        style: titleTextStyle ?? p.AppTextStyle.headline.of(context),
        textAlign: TextAlign.center,
      );
    }
    return null;
  }
}

/// Material SimpleDialogOption 的 Prism 替身：仅承载 child 与自己的点击回调。
class PrismSimpleDialogOption extends StatelessWidget {
  const PrismSimpleDialogOption({
    super.key,
    required this.child,
    this.onPressed,
  });

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => child;
}

/// 用 Prism 列表行渲染的操作/选择对话框，替代 Material SimpleDialog。
///
/// [onPressed] 作为整块列表行的默认点击回调；单个 [PrismSimpleDialogOption]
/// 自带回调时优先。contentPadding/titlePadding/clipBehavior 为迁移期兼容参数。
class PrismSimpleDialog extends StatelessWidget {
  const PrismSimpleDialog({
    super.key,
    this.title,
    required this.children,
    this.onPressed,
    this.backgroundColor,
    this.contentPadding,
    this.titlePadding,
    this.clipBehavior,
  });

  final Widget? title;
  final List<Widget> children;
  final VoidCallback? onPressed;
  final m.Color? backgroundColor;
  final EdgeInsets? contentPadding;
  final EdgeInsets? titlePadding;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return p.Surface(
      color: backgroundColor ?? p.SurfaceLevel.card.colorOf(colorScheme),
      shape: p.AppShape.all(p.AppCorner.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: DefaultTextStyle(
                style: p.AppTextStyle.headline.of(context),
                child: title!,
              ),
            ),
          Padding(
            padding: contentPadding ?? EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children) _buildRow(child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(Widget child) {
    final option = child is PrismSimpleDialogOption ? child : null;
    final pressed = option?.onPressed ?? onPressed;
    final row = p.ListRow(title: option?.child ?? child);
    if (pressed == null) return row;
    return p.PressSurface(
      fill: m.Colors.transparent,
      shape: p.AppShape.none,
      onPressed: pressed,
      child: row,
    );
  }
}

/// 仿 Material showDialog，用 [p.showFloatingDialog] 弹出任意 builder。
///
/// barrierColor/barrierLabel/routeSettings/anchorPoint 等 Prism 路由不支持的
/// 参数以 Object? 接收后忽略；[barrierDismissible] 会透传给 Prism。
Future<T?> prismShowDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Object? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = false,
  Object? routeSettings,
  Object? anchorPoint,
}) {
  return p.showFloatingDialog<T>(
    context: context,
    child: Builder(builder: builder),
    dismissible: barrierDismissible,
  );
}

/// 仿 Material 的确认对话框：取消返回 false，确认返回 true，遮罩关闭按 false。
Future<bool> prismConfirm({
  required BuildContext context,
  required Object title,
  Object? content,
  Widget? titleWidget,
  String confirmText = '确认',
  String cancelText = '取消',
  bool barrierDismissible = true,
}) async {
  final result = await prismShowDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) => PrismAlertDialog(
      title: title,
      titleWidget: titleWidget,
      content: _dialogBody(content),
      actions: [
        p.TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(cancelText),
        ),
        p.TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}

Widget? _dialogBody(Object? value) {
  if (value == null) return null;
  if (value is Widget) return value;
  if (value is String) return Text(value);
  return null;
}

/// 位置菜单：保留 `showMenu` 调用形状，渲染为 Prism 浮动菜单。
Future<T?> prismShowMenu<T>({
  required BuildContext context,
  required RelativeRect position,
  required List<m.PopupMenuEntry<T>> items,
  T? initialValue,
  double? elevation,
  String? semanticLabel,
  ShapeBorder? shape,
  Color? color,
  Clip? clipBehavior,
  bool useRootNavigator = false,
}) {
  final scheme = context.colorScheme;
  final rows = <Widget>[];
  for (final item in items) {
    if (item is CustomPopupMenuItem<T>) {
      final child = item.child;
      if (child != null) {
        rows.add(_prismMenuRow<T>(
          context,
          child,
          item.value,
          item.enabled,
          item.onTap,
        ));
      }
    } else if (item is m.PopupMenuItem<T>) {
      final child = item.child;
      if (child != null) {
        rows.add(_prismMenuRow<T>(
          context,
          child,
          item.value,
          item.enabled,
          item.onTap,
        ));
      }
    } else if (item is m.PopupMenuDivider) {
      rows.add(const p.Divider());
    } else {
      rows.add(item);
    }
  }
  return p.showFloatingDialog<T>(
    context: context,
    child: p.Surface(
      color: p.SurfaceLevel.floatingOf(scheme).colorOf(scheme),
      shape: p.AppShape.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 200,
          maxWidth: 320,
          maxHeight: 480,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: rows,
          ),
        ),
      ),
    ),
  );
}

Widget _prismMenuRow<T>(
  BuildContext context,
  Widget child,
  T? value,
  bool enabled,
  VoidCallback? onTap,
) {
  return p.PressSurface(
    fill: const Color(0x00000000),
    shape: p.AppShape.all(10),
    onPressed: enabled
        ? () {
            Navigator.of(context).pop(value);
            if (onTap != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onTap());
            }
          }
        : null,
    child: p.ListRow(title: child, minHeight: 44),
  );
}

/// 迁移期日期选择：暂借 Material picker，后续替换为 Prism 日历。
Future<DateTime?> prismShowDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  Object? initialEntryMode,
  String? helpText,
  String? cancelText,
  String? confirmText,
  String? fieldLabelText,
  String? fieldHintText,
  String? errorFormatText,
  String? errorInvalidText,
  Object? textDirection,
  Locale? locale,
  Object? builder,
  bool barrierDismissible = true,
  Object? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  Object? routeSettings,
  Object? anchorPoint,
  Object? switchToInputEntryModeIcon,
  Object? initialDatePickerMode,
}) {
  return p.showFloatingDialog<DateTime>(
    context: context,
    dismissible: barrierDismissible,
    child: _PrismDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText ?? '选择日期',
      cancelText: cancelText ?? '取消',
      confirmText: confirmText ?? '确定',
    ),
  );
}

/// 迁移期时间选择：暂借 Material picker，后续替换为 Prism 滚轮。
Future<m.TimeOfDay?> prismShowTimePicker({
  required BuildContext context,
  required m.TimeOfDay initialTime,
  String? helpText,
  String? cancelText,
  String? confirmText,
  String? hourLabelText,
  String? minuteLabelText,
  Object? builder,
  bool barrierDismissible = true,
  Object? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  Object? routeSettings,
  Object? initialEntryMode,
  Object? initialTimePickerMode,
}) {
  return p.showFloatingDialog<m.TimeOfDay>(
    context: context,
    dismissible: barrierDismissible,
    child: _PrismTimePickerDialog(
      initialTime: initialTime,
      helpText: helpText ?? '选择时间',
      cancelText: cancelText ?? '取消',
      confirmText: confirmText ?? '确定',
      hourLabel: hourLabelText,
      minuteLabel: minuteLabelText,
    ),
  );
}

class _PrismDatePickerDialog extends StatefulWidget {
  const _PrismDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.helpText,
    required this.cancelText,
    required this.confirmText,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String helpText;
  final String cancelText;
  final String confirmText;

  @override
  State<_PrismDatePickerDialog> createState() => _PrismDatePickerDialogState();
}

class _PrismDatePickerDialogState extends State<_PrismDatePickerDialog> {
  late DateTime _selected = widget.initialDate;
  late DateTime _month = DateTime(
    widget.initialDate.year,
    widget.initialDate.month,
  );

  bool get _canPrev => _month.isAfter(
    DateTime(widget.firstDate.year, widget.firstDate.month),
  );

  bool get _canNext => _month.isBefore(
    DateTime(widget.lastDate.year, widget.lastDate.month),
  );

  void _changeMonth(int delta) {
    final next = DateTime(_month.year, _month.month + delta);
    if (next.isBefore(DateTime(widget.firstDate.year, widget.firstDate.month)) ||
        next.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month))) {
      return;
    }
    setState(() => _month = next);
  }

  bool _enabled(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final first = DateTime(
      widget.firstDate.year,
      widget.firstDate.month,
      widget.firstDate.day,
    );
    final last = DateTime(
      widget.lastDate.year,
      widget.lastDate.month,
      widget.lastDate.day,
    );
    return !day.isBefore(first) && !day.isAfter(last);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday;
    final offset = firstWeekday - DateTime.monday;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    return p.AlertDialog(
      title: widget.helpText,
      titleWidget: Text(widget.helpText),
      actions: [
        p.TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelText),
        ),
        p.TextButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(widget.confirmText),
        ),
      ],
      child: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                p.IconButton(
                  onPressed: _canPrev ? () => _changeMonth(-1) : null,
                  icon: const pi.GlyphIcon(pi.Glyphs.chevronBack),
                  tooltip: '上个月',
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '${_month.year}年${_month.month}月',
                      style: p.AppTextStyle.headline.of(context),
                    ),
                  ),
                ),
                p.IconButton(
                  onPressed: _canNext ? () => _changeMonth(1) : null,
                  icon: const pi.GlyphIcon(pi.Glyphs.chevronForward),
                  tooltip: '下个月',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (final label in const ['一', '二', '三', '四', '五', '六', '日'])
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: p.AppTextStyle.caption1.of(context).copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.15,
              ),
              itemCount: 42,
              itemBuilder: (context, index) {
                final day = index - offset + 1;
                if (day < 1 || day > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final date = DateTime(_month.year, _month.month, day);
                final selected = date.year == _selected.year &&
                    date.month == _selected.month &&
                    date.day == _selected.day;
                final enabled = _enabled(date);
                return Padding(
                  padding: const EdgeInsets.all(2),
                  child: p.PressSurface(
                    fill: selected
                        ? scheme.primaryContainer
                        : const Color(0x00000000),
                    shape: p.AppShape.all(10),
                    onPressed: enabled
                        ? () => setState(() => _selected = date)
                        : null,
                    child: Center(
                      child: Text(
                        '$day',
                        style: p.AppTextStyle.subheadline.of(context).copyWith(
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : enabled
                                  ? scheme.onSurface
                                  : scheme.onSurface.withValues(alpha: 0.38),
                            ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PrismTimePickerDialog extends StatefulWidget {
  const _PrismTimePickerDialog({
    required this.initialTime,
    required this.helpText,
    required this.cancelText,
    required this.confirmText,
    this.hourLabel,
    this.minuteLabel,
  });

  final m.TimeOfDay initialTime;
  final String helpText;
  final String cancelText;
  final String confirmText;
  final String? hourLabel;
  final String? minuteLabel;

  @override
  State<_PrismTimePickerDialog> createState() => _PrismTimePickerDialogState();
}

class _PrismTimePickerDialogState extends State<_PrismTimePickerDialog> {
  late int _hour = widget.initialTime.hour;
  late int _minute = widget.initialTime.minute;
  late final FixedExtentScrollController _hourController =
      FixedExtentScrollController(initialItem: _hour);
  late final FixedExtentScrollController _minuteController =
      FixedExtentScrollController(initialItem: _minute);

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  Widget _wheel({
    required int count,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
    String? label,
  }) {
    return Column(
      children: [
        Expanded(
          child: ListWheelScrollView.useDelegate(
            itemExtent: 40,
            diameterRatio: 2,
            perspective: 0.003,
            physics: const FixedExtentScrollPhysics(),
            controller: controller,
            onSelectedItemChanged: onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: count,
              builder: (context, index) => Center(
                child: Text(
                  '$index'.padLeft(2, '0'),
                  style: p.AppTextStyle.title2.of(context),
                ),
              ),
            ),
          ),
        ),
        if (label != null)
          Text(
            label,
            style: p.AppTextStyle.caption1.of(context).copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return p.AlertDialog(
      title: widget.helpText,
      titleWidget: Text(widget.helpText),
      actions: [
        p.TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelText),
        ),
        p.TextButton(
          onPressed: () => Navigator.of(context).pop(
            m.TimeOfDay(hour: _hour, minute: _minute),
          ),
          child: Text(widget.confirmText),
        ),
      ],
      child: SizedBox(
        height: 190,
        child: Row(
          children: [
            Expanded(
              child: _wheel(
                count: 24,
                controller: _hourController,
                label: widget.hourLabel,
                onChanged: (value) => _hour = value,
              ),
            ),
            Text(':', style: p.AppTextStyle.title2.of(context)),
            Expanded(
              child: _wheel(
                count: 60,
                controller: _minuteController,
                label: widget.minuteLabel,
                onChanged: (value) => _minute = value,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
