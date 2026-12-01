// Material 按钮家族的 Prism 兼容层：只用 Prism 按钮绘制，Material style 逐字段翻译。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

const _emptyStates = <WidgetState>{};

WidgetStateProperty<Color?>? _forwardColors(
  WidgetStateProperty<Color?>? source,
) => source == null
    ? null
    : WidgetStateProperty.resolveWith<Color?>(source.resolve);

WidgetStateProperty<BorderSide?>? _forwardSides(
  WidgetStateProperty<BorderSide?>? source,
) => source == null
    ? null
    : WidgetStateProperty.resolveWith<BorderSide?>(source.resolve);

/// 非颜色字段 Prism 只接受定值：取 Material 状态属性的 any 值。
T? _resolveAny<T>(WidgetStateProperty<T?>? property) =>
    property?.resolve(_emptyStates);

p.VisualDensity _translateDensity(m.VisualDensity? density) {
  if (density == null) return p.VisualDensity.standard;
  double clamp(double value) => value.clamp(-4.0, 4.0);
  return p.VisualDensity(
    horizontal: clamp(density.horizontal),
    vertical: clamp(density.vertical),
  );
}

p.TapTargetSize? _translateTapTarget(m.MaterialTapTargetSize? size) =>
    switch (size) {
      m.MaterialTapTargetSize.padded => p.TapTargetSize.padded,
      m.MaterialTapTargetSize.shrinkWrap => p.TapTargetSize.shrinkWrap,
      null => null,
    };

/// Material ButtonStyle → Prism ButtonStyle。
///
/// 颜色/边框保留状态感知（逐状态转发）；字体/形状/尺寸取 any 状态；
/// VisualDensity 两套类型不同，按数值（horizontal/vertical，单位 4px）转换。
p.ButtonStyle? _translateStyle(m.ButtonStyle? style) {
  if (style == null) return null;
  final textStyle = _resolveAny<TextStyle>(style.textStyle)?.copyWith(
    color: null,
  ); // 前景色交给 Prism 的 foregroundColor
  return p.ButtonStyle(
    foregroundColor: _forwardColors(style.foregroundColor),
    backgroundColor: _forwardColors(style.backgroundColor),
    overlayColor: _forwardColors(style.overlayColor),
    textStyle: textStyle,
    side: _forwardSides(style.side),
    shape: _resolveAny<OutlinedBorder>(style.shape),
    padding: _resolveAny<EdgeInsetsGeometry>(style.padding),
    minimumSize: _resolveAny<Size>(style.minimumSize),
    fixedSize: _resolveAny<Size>(style.fixedSize),
    maximumSize: _resolveAny<Size>(style.maximumSize),
    iconSize: _resolveAny<double>(style.iconSize),
    visualDensity: style.visualDensity == null
        ? null
        : _translateDensity(style.visualDensity),
    tapTargetSize: _translateTapTarget(style.tapTargetSize),
  );
}

/// Prism 按钮不支持的 Material 参数统一在此包装：长按、焦点、裁剪。
Widget _wrap({
  required Widget child,
  required VoidCallback? onLongPress,
  required FocusNode? focusNode,
  required bool autofocus,
  required Clip clipBehavior,
  required OutlinedBorder shape,
}) {
  var result = child;
  if (clipBehavior != Clip.none) {
    result = ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      clipBehavior: clipBehavior,
      child: result,
    );
  }
  final node = focusNode;
  if (node != null || autofocus) {
    result = Focus(
      focusNode: node,
      autofocus: autofocus,
      child: result,
    );
  }
  final longPress = onLongPress;
  if (longPress != null) {
    result = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: longPress,
      child: result,
    );
  }
  return result;
}

abstract class _PrismLabelButton extends StatelessWidget {
  const _PrismLabelButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.child,
    this.icon,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
    // 以下 Material 字段 Prism 无对应能力，保留签名以保证 codemod 可编译。
    this.onHover,
    this.onFocusChange,
    this.statesController,
    this.mouseCursor,
    this.elevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.enableFeedback,
    this.animationDuration,
    this.alignment,
    this.splashFactory,
    this.isSemanticButton,
    this.iconAlignment,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.color,
    this.textColor,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget? child;
  final Widget? icon;
  final m.ButtonStyle? style;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;
  final Object? onHover;
  final Object? onFocusChange;
  final Object? statesController;
  final Object? mouseCursor;
  final Object? elevation;
  final Object? shadowColor;
  final Object? surfaceTintColor;
  final Object? enableFeedback;
  final Object? animationDuration;
  final Object? alignment;
  final Object? splashFactory;
  final Object? isSemanticButton;
  final Object? iconAlignment;
  final Object? backgroundBuilder;
  final Object? foregroundBuilder;
  final Object? color;
  final Object? textColor;

  Widget buildButton(
    BuildContext context,
    Widget label,
    Widget? icon,
    p.ButtonStyle? style,
  );

  @override
  Widget build(BuildContext context) {
    final translated = _translateStyle(style);
    final label = child ?? const SizedBox.shrink();
    return _wrap(
      child: buildButton(context, label, icon, translated),
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      clipBehavior: clipBehavior,
      shape: translated?.shape ?? p.AppShape.full,
    );
  }
}

/// Material TextButton 的 Prism 版本。
class PrismTextButton extends _PrismLabelButton {
  const PrismTextButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.child,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  });

  const PrismTextButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.icon,
    required Widget label,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  }) : super(child: label);

  @override
  Widget buildButton(
    BuildContext context,
    Widget label,
    Widget? icon,
    p.ButtonStyle? style,
  ) => icon == null
      ? p.TextButton(onPressed: onPressed, style: style, child: label)
      : p.TextButton.icon(
          onPressed: onPressed,
          style: style,
          icon: icon,
          label: label,
        );
}

/// Material FilledButton 的 Prism 版本。
class PrismFilledButton extends _PrismLabelButton {
  const PrismFilledButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.child,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  });

  const PrismFilledButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.icon,
    required Widget label,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  }) : super(child: label);

  @override
  Widget buildButton(
    BuildContext context,
    Widget label,
    Widget? icon,
    p.ButtonStyle? style,
  ) => icon == null
      ? p.FilledButton(onPressed: onPressed, style: style, child: label)
      : p.FilledButton.icon(
          onPressed: onPressed,
          style: style,
          icon: icon,
          label: label,
        );
}

/// Material OutlinedButton 的 Prism 版本。
class PrismOutlinedButton extends _PrismLabelButton {
  const PrismOutlinedButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.child,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  });

  const PrismOutlinedButton.icon({
    super.key,
    required super.onPressed,
    super.onLongPress,
    required Widget super.icon,
    required Widget label,
    super.style,
    super.focusNode,
    super.autofocus,
    super.clipBehavior,
    super.onHover,
    super.onFocusChange,
    super.statesController,
    super.mouseCursor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.enableFeedback,
    super.animationDuration,
    super.alignment,
    super.splashFactory,
    super.isSemanticButton,
    super.iconAlignment,
    super.backgroundBuilder,
    super.foregroundBuilder,
    super.color,
    super.textColor,
  }) : super(child: label);

  @override
  Widget buildButton(
    BuildContext context,
    Widget label,
    Widget? icon,
    p.ButtonStyle? style,
  ) => icon == null
      ? p.OutlinedButton(onPressed: onPressed, style: style, child: label)
      : p.OutlinedButton.icon(
          onPressed: onPressed,
          style: style,
          icon: icon,
          label: label,
        );
}

/// Material IconButton 的 Prism 版本。
class PrismIconButton extends StatelessWidget {
  const PrismIconButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.icon,
    this.selectedIcon,
    this.isSelected,
    this.tooltip,
    this.iconSize,
    this.padding,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
    // 以下 Material 字段 Prism 无对应能力，保留签名以保证 codemod 可编译。
    this.onHover,
    this.onFocusChange,
    this.statesController,
    this.mouseCursor,
    this.color,
    this.focusColor,
    this.hoverColor,
    this.splashColor,
    this.splashRadius,
    this.constraints,
    this.visualDensity,
    this.tapTargetSize,
    this.alignment,
    this.enableFeedback,
    this.isSemanticButton,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget icon;
  final Widget? selectedIcon;
  final bool? isSelected;
  final String? tooltip;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final m.ButtonStyle? style;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;
  final Object? onHover;
  final Object? onFocusChange;
  final Object? statesController;
  final Object? mouseCursor;
  final Object? color;
  final Object? focusColor;
  final Object? hoverColor;
  final Object? splashColor;
  final Object? splashRadius;
  final Object? constraints;
  final m.VisualDensity? visualDensity;
  final Object? tapTargetSize;
  final Object? alignment;
  final Object? enableFeedback;
  final Object? isSemanticButton;

  @override
  Widget build(BuildContext context) {
    final translated = _translateStyle(style);
    final button = p.IconButton(
      onPressed: onPressed,
      icon: icon,
      selectedIcon: selectedIcon,
      isSelected: isSelected,
      tooltip: tooltip,
      iconSize: iconSize,
      padding: padding,
      style: translated,
    );
    return _wrap(
      child: button,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      clipBehavior: clipBehavior,
      shape: translated?.shape ?? p.AppShape.full,
    );
  }
}
