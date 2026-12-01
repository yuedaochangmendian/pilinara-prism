// Material TabBar 形状的 Prism 兼容层：保留调用方 API，视觉全部走 Prism。
//
// 指示器用 controller.animation 驱动 CustomPaint，跟手在相邻标签间连续滑动；
// 标签本体用 p.PressSurface 绘制，支持等分/可滚动两种布局。
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

const double _tabHeight = 40.0;
const double _horizontalInset = 16.0;

/// Prism 风格标签条。字段与 Material `TabBar` 同名；无法映射的样式参数用
/// [Object?] 接收后忽略，避免迁移期改调用点。
class PrismTabBar extends StatefulWidget implements PreferredSizeWidget {
  const PrismTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.isScrollable = false,
    this.indicatorColor,
    this.indicatorWeight = 2.0,
    this.indicatorSize,
    this.indicatorPadding = EdgeInsets.zero,
    this.labelColor,
    this.unselectedLabelColor,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.onTap,
    this.tabAlignment,
    this.dividerColor,
    this.padding,
    this.physics,
    this.enableFeedback,
    this.overlayColor,
    this.splashBorderRadius,
    this.indicator,
    this.scrollController,
    this.automaticIndicatorColorAdjustment,
    this.dividerHeight,
    this.labelPadding,
    this.dragStartBehavior,
    this.mouseCursor,
    this.onHover,
    this.onFocusChange,
    this.splashFactory,
    this.textScaler,
    this.indicatorAnimation,
  });

  /// 通常传 `List<m.Tab>`，也接受任意 Widget（含自定义标签）。
  final List<Widget> tabs;
  final m.TabController? controller;
  final bool isScrollable;
  final Color? indicatorColor;
  final double indicatorWeight;
  final m.TabBarIndicatorSize? indicatorSize;
  final EdgeInsetsGeometry indicatorPadding;
  final Color? labelColor;
  final Color? unselectedLabelColor;
  final TextStyle? labelStyle;
  final TextStyle? unselectedLabelStyle;
  final ValueChanged<int>? onTap;
  final m.TabAlignment? tabAlignment;
  final Color? dividerColor;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool? enableFeedback;
  final Object? overlayColor;
  final BorderRadius? splashBorderRadius;

  /// 自定义 box 指示器：只取 decoration 的颜色，仍按 Prism 药丸/下划线绘制。
  final Decoration? indicator;

  /// 迁移期兼容参数：Prism 标签条不使用，保留以便调用点无需改动。
  final Object? scrollController;
  final Object? automaticIndicatorColorAdjustment;
  final Object? dividerHeight;
  final EdgeInsets? labelPadding;
  final Object? dragStartBehavior;
  final Object? mouseCursor;
  final Object? onHover;
  final Object? onFocusChange;
  final Object? splashFactory;
  final Object? textScaler;
  final Object? indicatorAnimation;

  @override
  Size get preferredSize => const Size.fromHeight(_tabHeight);

  @override
  State<PrismTabBar> createState() => _PrismTabBarState();
}

class _PrismTabBarState extends State<PrismTabBar> {
  m.TabController? _controller;
  final List<GlobalKey> _keys = [];
  final GlobalKey _paintKey = GlobalKey(debugLabel: 'prismTabPaint');
  int? _currentIndex;

  bool get _controllerIsValid => _controller?.animation != null;

  @override
  void initState() {
    super.initState();
    _syncKeys();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateController();
  }

  @override
  void didUpdateWidget(PrismTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabs.length != oldWidget.tabs.length) {
      _syncKeys();
    }
    if (widget.controller != oldWidget.controller) {
      _updateController();
    }
  }

  @override
  void dispose() {
    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleControllerTick);
      _controller!.removeListener(_handleControllerChange);
    }
    _controller = null;
    super.dispose();
  }

  void _syncKeys() {
    while (_keys.length < widget.tabs.length) {
      _keys.add(GlobalKey(debugLabel: 'prismTab${_keys.length}'));
    }
    if (_keys.length > widget.tabs.length) {
      _keys.removeRange(widget.tabs.length, _keys.length);
    }
  }

  void _updateController() {
    final m.TabController? next =
        widget.controller ?? m.DefaultTabController.maybeOf(context);
    if (next == null) {
      throw FlutterError(
        'PrismTabBar 需要 controller，或上方存在 m.DefaultTabController。',
      );
    }
    if (next == _controller) return;
    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleControllerTick);
      _controller!.removeListener(_handleControllerChange);
    }
    _controller = next;
    next.animation!.addListener(_handleControllerTick);
    next.addListener(_handleControllerChange);
    _currentIndex = next.index;
  }

  void _handleControllerTick() {
    // 拖拽期间跟随 TabBarView 的页面偏移连续移动；animateTo 期间也重绘。
    if (mounted) setState(() {});
  }

  void _handleControllerChange() {
    final controller = _controller;
    if (controller == null || !mounted || controller.index == _currentIndex) {
      return;
    }
    _currentIndex = controller.index;
  }

  void _handleTap(int index) {
    final controller = _controller;
    if (controller != null && !controller.indexIsChanging) {
      controller.animateTo(index);
    }
    widget.onTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.tabs.length;
    final colorScheme = context.colorScheme;
    final controller = _controller;
    final animation = controller?.animation;
    final rawPosition = animation == null
        ? (controller?.index ?? 0).toDouble()
        : animation.value
              .clamp(0.0, math.max(0.0, (count - 1).toDouble()))
              .toDouble();
    final position = rawPosition.isFinite
        ? rawPosition
        : (controller?.index ?? 0).toDouble();

    final indicatorSize = widget.indicatorSize ?? m.TabBarIndicatorSize.tab;
    final indicatorColor =
        _decorationColorOf(widget.indicator) ??
        widget.indicatorColor ??
        (indicatorSize == m.TabBarIndicatorSize.label
            ? colorScheme.primary
            : colorScheme.primaryContainer);
    final selectedColor = widget.labelColor ?? colorScheme.primary;
    final unselectedColor =
        widget.unselectedLabelColor ?? colorScheme.onSurfaceVariant.opacity60;

    final labels = <Widget>[
      for (var i = 0; i < count; i++)
        _TabLabel(
          key: _keys[i],
          tab: widget.tabs[i],
          index: i,
          position: position,
          selectedColor: selectedColor,
          unselectedColor: unselectedColor,
          selectedStyle: widget.labelStyle,
          unselectedStyle: widget.unselectedLabelStyle,
          enableFeedback: widget.enableFeedback,
          onTap: _handleTap,
          splashBorderRadius: widget.splashBorderRadius,
        ),
    ];

    Widget row;
    if (widget.isScrollable) {
      row = SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: widget.physics ?? const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: _horizontalInset),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: labels,
        ),
      );
    } else {
      row = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final label in labels) Expanded(child: label)],
      );
    }

    Widget content = SizedBox(
      height: _tabHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (count > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  key: _paintKey,
                  painter: _PrismTabIndicatorPainter(
                    canvasKey: _paintKey,
                    position: position,
                    keys: _keys,
                    color: indicatorColor,
                    weight: widget.indicatorWeight > 0
                        ? widget.indicatorWeight
                        : 2.0,
                    padding: widget.indicatorPadding,
                    size: indicatorSize,
                    textDirection: Directionality.maybeOf(context),
                  ),
                ),
              ),
            ),
          row,
        ],
      ),
    );

    final padding = widget.padding;
    // 可滚动时留白交给内部滚动视图，避免双重缩进。
    if (!widget.isScrollable && padding != null) {
      content = Padding(padding: padding, child: content);
    }
    final divider = widget.dividerColor;
    if (divider != null) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: divider)),
        ),
        child: content,
      );
    }
    return Semantics(container: true, child: content);
  }
}

Color? _decorationColorOf(Decoration? decoration) => switch (decoration) {
  BoxDecoration(:final color) => color,
  ShapeDecoration(:final color) => color,
  _ => null,
};

/// 标签本体：把 Material `Tab` 的 text/icon/child 解包成一个 PressSurface。
class _TabLabel extends StatelessWidget {
  const _TabLabel({
    super.key,
    required this.tab,
    required this.index,
    required this.position,
    required this.selectedColor,
    required this.unselectedColor,
    required this.selectedStyle,
    required this.unselectedStyle,
    required this.enableFeedback,
    required this.onTap,
    required this.splashBorderRadius,
  });

  final Widget tab;
  final int index;
  final double position;
  final Color selectedColor;
  final Color unselectedColor;
  final TextStyle? selectedStyle;
  final TextStyle? unselectedStyle;
  final bool? enableFeedback;
  final ValueChanged<int> onTap;
  final BorderRadius? splashBorderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    // 按动画进度插值，拖页时 controller.offset 已反映在 animation.value 中。
    final distance = (index - position).abs();
    final t = (distance / 0.5).clamp(0.0, 1.0);
    final color = Color.lerp(selectedColor, unselectedColor, t)!;
    final baseStyle = p.AppTextStyle.subheadline.of(
      context,
      emphasized: distance < 0.5,
    );
    final style =
        (distance < 0.5 ? selectedStyle : unselectedStyle)?.merge(baseStyle) ??
        baseStyle;

    Widget content;
    Widget? icon;
    if (tab is m.Tab) {
      final materialTab = tab as m.Tab;
      icon = materialTab.icon;
      final text = materialTab.text;
      final child = materialTab.child;
      if (text != null) {
        content = Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: color),
        );
      } else if (child != null) {
        content = DefaultTextStyle(
          style: style.copyWith(color: color),
          child: child,
        );
      } else {
        content = const SizedBox.shrink();
      }
    } else {
      content = DefaultTextStyle(
        style: style.copyWith(color: color),
        child: tab,
      );
    }
    if (icon != null) {
      final themedIcon = IconTheme.merge(
        data: IconThemeData(color: color, size: 20),
        child: icon,
      );
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          themedIcon,
          const SizedBox(height: 2),
          content,
        ],
      );
    }

    // PressSurface 提供 Prism 的按压反馈；底色透明，不引入 Material 水波。
    return Semantics(
      selected: distance < 0.5,
      child: p.PressSurface(
        fill: const Color(0x00000000),
        shape: p.AppShape.of(
          splashBorderRadius ?? const BorderRadius.all(Radius.circular(12)),
        ),
        look: enableFeedback == false ? p.PressLook.none : p.PressLook.ink,
        inkColor: colorScheme.primary,
        onPressed: () => onTap(index),
        childFills: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(child: content),
        ),
      ),
    );
  }
}

/// 动画指示器：药丸（整格）或下划线（文字宽），位置由 [position] 在相邻
/// 标签之间插值，跟手连续；绘制坐标统一换算出 CustomPaint 的局部坐标。
class _PrismTabIndicatorPainter extends CustomPainter {
  const _PrismTabIndicatorPainter({
    required this.canvasKey,
    required this.position,
    required this.keys,
    required this.color,
    required this.weight,
    required this.padding,
    required this.size,
    required this.textDirection,
  });

  final GlobalKey canvasKey;
  final double position;
  final List<GlobalKey> keys;
  final Color color;
  final double weight;
  final EdgeInsetsGeometry padding;
  final m.TabBarIndicatorSize size;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    if (!position.isFinite ||
        !canvasSize.width.isFinite ||
        !canvasSize.height.isFinite) {
      return;
    }
    final boxes = <RenderBox>[];
    for (final key in keys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null ||
          !box.hasSize ||
          !box.size.width.isFinite ||
          !box.size.height.isFinite) {
        return;
      }
      boxes.add(box);
    }
    final parent =
        canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (parent == null || boxes.isEmpty) return;
    final origin = parent.localToGlobal(Offset.zero);
    final rects = [
      for (final box in boxes)
        (box.localToGlobal(Offset.zero) & box.size).shift(-origin),
    ];

    final left = position.floor().clamp(0, boxes.length - 1);
    final right = position.ceil().clamp(0, boxes.length - 1);
    final t = (position - left).clamp(0.0, 1.0);
    final rect = Rect.fromLTRB(
      rects[left].left + (rects[right].left - rects[left].left) * t,
      rects[left].top + (rects[right].top - rects[left].top) * t,
      rects[left].right + (rects[right].right - rects[left].right) * t,
      rects[left].bottom + (rects[right].bottom - rects[left].bottom) * t,
    );

    final resolved = padding.resolve(textDirection ?? TextDirection.ltr);
    final target = Rect.fromLTRB(
      rect.left + resolved.left,
      rect.top + resolved.top,
      rect.right - resolved.right,
      rect.bottom - resolved.bottom,
    );
    if (!target.left.isFinite ||
        !target.top.isFinite ||
        !target.right.isFinite ||
        !target.bottom.isFinite ||
        target.width <= 0 ||
        target.height <= 0) {
      return;
    }

    final RRect indicator;
    if (size == m.TabBarIndicatorSize.label) {
      indicator = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          target.left,
          canvasSize.height - weight - 2,
          target.width,
          weight,
        ),
        const Radius.circular(6),
      );
    } else {
      indicator = RRect.fromRectAndRadius(
        const EdgeInsets.symmetric(
          vertical: 5,
          horizontal: 3,
        ).deflateRect(target),
        const Radius.circular(1000),
      );
    }
    canvas.drawRRect(indicator, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PrismTabIndicatorPainter oldDelegate) =>
      position != oldDelegate.position ||
      color != oldDelegate.color ||
      weight != oldDelegate.weight ||
      padding != oldDelegate.padding ||
      size != oldDelegate.size;
}
