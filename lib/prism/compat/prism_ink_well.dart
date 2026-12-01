// Material InkWell 的 Prism 兼容层：按压反馈走 Prism PressSurface。
library;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

class PrismInkWell extends StatelessWidget {
  const PrismInkWell({
    super.key,
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onSecondaryTapUp,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.borderRadius,
    this.customBorder,
    this.splashColor,
    this.highlightColor,
    this.hoverColor,
    this.focusColor,
    this.canRequestFocus,
    this.enableFeedback,
    this.excludeFromSemantics,
    this.mouseCursor,
    this.splashFactory,
    this.radius,
    this.overlayColor,
    this.statesController,
    this.focusNode,
    this.autofocus,
    this.onHover,
    this.onFocusChange,
    this.child,
  });

  final VoidCallback? onTap;
  final GestureTapCallback? onDoubleTap;
  final GestureLongPressCallback? onLongPress;
  final GestureTapCallback? onSecondaryTap;
  final GestureTapUpCallback? onSecondaryTapUp;
  final GestureTapDownCallback? onTapDown;
  final GestureTapUpCallback? onTapUp;
  final GestureTapCancelCallback? onTapCancel;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;
  final Color? splashColor;
  final Color? highlightColor;
  final Color? hoverColor;
  final Color? focusColor;
  final bool? canRequestFocus;
  final bool? enableFeedback;
  final bool? excludeFromSemantics;
  final Object? mouseCursor;
  final Object? splashFactory;
  final double? radius;
  final Object? overlayColor;
  final Object? statesController;
  final FocusNode? focusNode;
  final bool? autofocus;
  final Object? onHover;
  final Object? onFocusChange;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final shape = customBorder is OutlinedBorder
        ? customBorder! as OutlinedBorder
        : borderRadius != null
        ? p.AppShape.of(borderRadius!)
        : p.AppShape.none;
    final gestures = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: onDoubleTap,
      onLongPress: onLongPress,
      onSecondaryTap: onSecondaryTap,
      onSecondaryTapUp: onSecondaryTapUp,
      onTapDown: onTapDown,
      onTapUp: onTapUp,
      onTapCancel: onTapCancel,
      child: child ?? const SizedBox.expand(),
    );
    if (onTap == null) {
      return gestures;
    }
    return p.PressSurface(
      fill: splashColor ?? const Color(0x00000000),
      shape: shape,
      onPressed: onTap,
      child: gestures,
    );
  }
}
