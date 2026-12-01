// Material Badge 的 Prism 兼容层。
library;

import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// 未读/数量角标；用 Prism 的 error 容器色绘制。
class PrismBadge extends StatelessWidget {
  const PrismBadge({
    super.key,
    this.label,
    this.child,
    this.isLabelVisible = true,
    this.backgroundColor,
    this.textColor,
    this.padding,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset,
    this.largeSize,
    this.smallSize,
    this.textStyle,
  });

  final Widget? label;
  final Widget? child;
  final bool isLabelVisible;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;
  final Offset? offset;
  final double? largeSize;
  final double? smallSize;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final child = this.child;
    if (!isLabelVisible) {
      return child ?? const SizedBox.shrink();
    }
    final hasLabel = label != null;
    final dot = hasLabel
        ? null
        : SizedBox.square(
            dimension: smallSize ?? 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor ?? scheme.error,
                shape: BoxShape.circle,
              ),
            ),
          );
    final badge = DefaultTextStyle.merge(
      style: textStyle ??
          p.AppTextStyle.caption2.of(context).copyWith(
                color: textColor ?? scheme.onError,
                fontWeight: FontWeight.w700,
              ),
      child: Container(
        padding: padding ??
            const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        constraints: BoxConstraints(minWidth: largeSize ?? 16),
        decoration: BoxDecoration(
          color: backgroundColor ?? scheme.error,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: label ?? dot,
      ),
    );
    if (child == null) {
      return badge;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: offset?.dy,
          end: offset?.dx,
          child: Align(alignment: alignment, child: badge),
        ),
      ],
    );
  }
}
