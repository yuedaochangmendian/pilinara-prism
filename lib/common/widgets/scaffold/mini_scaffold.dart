import 'dart:async' show Completer;

import 'package:PiliPlus/common/widgets/scaffold/bottom_sheet_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// 视频/文章等沉浸页的 Prism 版 MiniScaffold。
///
/// 保留原 `showBottomSheet` 调用形状，内部不再使用 Material BottomSheet；
/// 弹层是 Prism 浮动表面 + 顶部圆角 + 拖拽把手，返回的控制器仅供页面
/// `close()/setState()` 使用。
class MiniScaffold extends StatefulWidget {
  const MiniScaffold({super.key, required this.body});

  final Widget body;

  static MiniScaffoldState of(BuildContext context) {
    return context.findAncestorStateOfType<MiniScaffoldState>()!;
  }

  static MiniScaffoldState? maybeOf(BuildContext context) {
    return context.findAncestorStateOfType<MiniScaffoldState>();
  }

  @override
  State<MiniScaffold> createState() => MiniScaffoldState();
}

class MiniScaffoldState extends State<MiniScaffold>
    with TickerProviderStateMixin {
  PrismSheetController? _current;
  Widget? _sheetWidget;

  void _closeCurrentSheet() => _current?.close();

  /// 关闭当前弹层；供视频页接管共享的 MiniScaffoldState 时清掉遗留 sheet。
  void closeBottomSheet() => _closeCurrentSheet();

  PrismSheetController showBottomSheet(
    WidgetBuilder builder, {
    BoxConstraints? constraints,
    bool? enableDrag,
    AnimationController? transitionAnimationController,
    Object? sheetAnimationStyle,
    double dragHeight = 45.0,
  }) {
    _closeCurrentSheet();
    final ownsController = transitionAnimationController == null;
    final animation = transitionAnimationController ??
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 260),
          reverseDuration: const Duration(milliseconds: 200),
        );
    final controller = PrismSheetController();
    final entry = m.LocalHistoryEntry(
      onRemove: () {
        if (!controller._removed) {
          controller.close();
        }
      },
    );
    controller._entry = entry;
    final route = Get.routing.route;
    if (route is m.ModalRoute) {
      route.addLocalHistoryEntry(entry);
    }
    final sheet = _PrismSheet(
      animation: animation,
      controller: controller,
      builder: builder,
      constraints: constraints,
      enableDrag: enableDrag ?? true,
      dragHeight: dragHeight,
      onClosed: () {
        controller._removed = true;
        if (!controller.completer.isCompleted) {
          controller.completer.complete();
        }
        if (ownsController) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            animation.dispose();
          });
        }
        if (mounted && identical(_current, controller)) {
          setState(() {
            _current = null;
            _sheetWidget = null;
          });
        }
      },
    );
    setState(() {
      _current = controller;
      _sheetWidget = sheet;
    });
    animation.forward();
    return controller;
  }

  @override
  void dispose() {
    _closeCurrentSheet();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetLayout(
      body: widget.body,
      bottomSheet: _sheetWidget,
    );
  }
}

/// 供页面调用的最小控制器；不暴露 Material 类型。
class PrismSheetController {
  PrismSheetController();

  final Completer<void> completer = Completer<void>();
  m.LocalHistoryEntry? _entry;
  _PrismSheetState? _state;
  bool _removed = false;

  bool get isLocalHistoryEntry => false;

  void close() => _state?.close();

  void setState(VoidCallback fn) => _state?.setSheetState(fn);
}

class _PrismSheet extends StatefulWidget {
  const _PrismSheet({
    required this.animation,
    required this.controller,
    required this.builder,
    required this.enableDrag,
    required this.dragHeight,
    required this.onClosed,
    this.constraints,
  });

  final AnimationController animation;
  final PrismSheetController controller;
  final WidgetBuilder builder;
  final bool enableDrag;
  final double dragHeight;
  final VoidCallback onClosed;
  final BoxConstraints? constraints;

  @override
  State<_PrismSheet> createState() => _PrismSheetState();
}

class _PrismSheetState extends State<_PrismSheet> {
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    widget.animation.addStatusListener(_onAnimationStatus);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onAnimationStatus);
    if (identical(widget.controller._state, this)) {
      widget.controller._state = null;
    }
    super.dispose();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      widget.controller._entry?.remove();
      widget.controller._entry = null;
      widget.onClosed();
    }
  }

  void close() {
    if (_closing) return;
    _closing = true;
    widget.animation.reverse();
  }

  void setSheetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!widget.enableDrag) return;
    final height = _estimatedHeight(context);
    final delta = details.primaryDelta ?? 0;
    widget.animation.value = (widget.animation.value - delta / height)
        .clamp(0.0, 1.0);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!widget.enableDrag) return;
    if (widget.animation.value < 0.55 ||
        (details.primaryVelocity ?? 0) > 700) {
      close();
    } else {
      widget.animation.forward();
    }
  }

  double _estimatedHeight(BuildContext context) {
    final maxHeight = widget.constraints?.maxHeight;
    if (maxHeight != null && maxHeight.isFinite) return maxHeight;
    return MediaQuery.sizeOf(context).height * 0.6;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(
          widget.animation.value.clamp(0.0, 1.0),
        );
        return FractionalTranslation(
          translation: Offset(0, 1 - t),
          child: Opacity(opacity: t, child: child),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: p.Surface(
          color: p.SurfaceLevel.floatingOf(scheme).colorOf(scheme),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: ConstrainedBox(
            constraints: widget.constraints ??
                BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.8,
                ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate:
                      widget.enableDrag ? _handleDragUpdate : null,
                  onVerticalDragEnd: widget.enableDrag ? _handleDragEnd : null,
                  child: SizedBox(
                    height: widget.dragHeight,
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Builder(builder: widget.builder),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
