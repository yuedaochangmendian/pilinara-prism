// Material RefreshIndicator 的 Prism 兼容层；用 ScrollNotification 驱动 p.Surface + p.ActivityIndicator。
library;

import 'dart:async' show Completer, Future;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// 与 Material RefreshCallback 一致：Future 完成时收起指示器。
typedef PrismRefreshCallback = Future<void> Function();

/// Material RefreshIndicatorTriggerMode 的形状替身。
enum PrismRefreshTriggerMode {
  /// 任意滚动位置开始的下拉都可以触发。
  anywhere,

  /// 只有在顶部开始的下拉才可以触发（默认）。
  onEdge,
}

/// 刷新状态，便于外部按状态改变内容。
enum PrismRefreshStatus {
  drag,
  armed,
  snap,
  refresh,
  done,
  canceled,
}

/// Material 形状的下拉刷新。
///
/// 只借用 Material 的 API 与手势语义（通知驱动、松手触发、Future 完成前保持），
/// 指示器与进度动画完全由 Prism 的 [p.ActivityIndicator] / [p.Surface] 绘制。
class PrismRefreshIndicator extends StatefulWidget {
  const PrismRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.displacement = 40,
    this.edgeOffset = 0,
    this.color,
    this.backgroundColor,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.semanticsLabel,
    this.strokeWidth = 2,
    this.triggerMode = PrismRefreshTriggerMode.onEdge,
    this.onStatusChange,
  }) : assert(displacement >= 0),
       assert(edgeOffset >= 0);

  /// 触发刷新的回调，返回的 Future 完成时指示器才开始退场。
  final PrismRefreshCallback onRefresh;

  /// 支持任意含 Scrollable 的后代；CustomScrollView / SuperSliverList 亦可用。
  final Widget child;

  /// 指示器完全展开时相对边缘的位移。
  final double displacement;

  /// 指示器停靠位置与父级边缘的距离。
  final double edgeOffset;

  /// 指示器前景色，默认取 `context.colorScheme.primary`。
  final Color? color;

  /// 指示器底盘颜色，默认取 Prism 页面 Surface。
  final Color? backgroundColor;

  /// 过滤子级 ScrollNotification；嵌套 ScrollView 可传 depth > 0 的谓词。
  final ScrollNotificationPredicate notificationPredicate;

  /// 无障碍标签。
  final String? semanticsLabel;

  /// 仅作为形状 API 保留（Prism 的进度绘制不使用描边宽度）。
  final double strokeWidth;

  /// 触发方式：默认仅顶部开始的下拉有效。
  final PrismRefreshTriggerMode triggerMode;

  /// 状态变化通知。
  final ValueChanged<PrismRefreshStatus?>? onStatusChange;

  @override
  State<PrismRefreshIndicator> createState() => PrismRefreshIndicatorState();
}

/// 兼容 Material `RefreshIndicatorState.show()` 的命令式入口。
class PrismRefreshIndicatorState extends State<PrismRefreshIndicator>
    with TickerProviderStateMixin {
  // 与 Flutter/Material 一致：拖到 1.5 倍位移才算完全 armed。
  static const _dragSizeFactorLimit = 1.5;
  static const _indicatorSize = 40.0;
  static const _snapDuration = Duration(milliseconds: 150);
  static const _dismissDuration = Duration(milliseconds: 200);

  late final AnimationController _position = AnimationController(vsync: this);
  late final AnimationController _scale = AnimationController(vsync: this);

  PrismRefreshStatus? _status;
  double? _dragOffset;
  Future<void> _pending = Future<void>.value();

  @override
  void dispose() {
    _position.dispose();
    _scale.dispose();
    super.dispose();
  }

  void _emit(PrismRefreshStatus? status) => widget.onStatusChange?.call(status);

  void _setStatus(PrismRefreshStatus status) {
    if (_status == status) return;
    setState(() => _status = status);
    _emit(status);
  }

  bool _atStartEdge(ScrollMetrics metrics) {
    if (metrics.axisDirection == AxisDirection.down) {
      return metrics.extentBefore == 0;
    }
    if (metrics.axisDirection == AxisDirection.up) {
      return metrics.extentAfter == 0;
    }
    return false;
  }

  bool _shouldStart(ScrollNotification notification) {
    if (_status != null) return false;
    if (!_atStartEdge(notification.metrics)) return false;
    if (notification is ScrollStartNotification) {
      return notification.dragDetails != null;
    }
    return notification is ScrollUpdateNotification &&
        notification.dragDetails != null &&
        widget.triggerMode == PrismRefreshTriggerMode.anywhere;
  }

  /// 拖动距离 -> [0, 1]；arm 后至少保持 1/1.5 的展开度。
  void _checkDragOffset() {
    final dragExtent =
        (widget.displacement + _indicatorSize) * _dragSizeFactorLimit;
    var value = (_dragOffset ?? 0) / dragExtent;
    if (_status == PrismRefreshStatus.armed) {
      value = value.clamp(1 / _dragSizeFactorLimit, 1);
    }
    _position.value = clampDouble(value, 0, 1);
    if (_status == PrismRefreshStatus.drag &&
        _position.value * _dragSizeFactorLimit >= 1) {
      _setStatus(PrismRefreshStatus.armed);
    }
  }

  bool _handleScroll(ScrollNotification notification) {
    if (!widget.notificationPredicate(notification)) return false;

    if (_shouldStart(notification)) {
      _dragOffset = 0;
      _position.value = 0;
      _scale.value = 0;
      _setStatus(PrismRefreshStatus.drag);
      return false;
    }

    if (_status == PrismRefreshStatus.drag ||
        _status == PrismRefreshStatus.armed) {
      if (notification is ScrollUpdateNotification) {
        final delta = notification.scrollDelta ?? 0;
        // 顶部下拉：scrollDelta 为负，取反得到向下的拖拽距离。
        _dragOffset = (_dragOffset ?? 0) - delta;
        _checkDragOffset();
        // BouncingScrollPhysics 回弹时 dragDetails 为空：松手后自动触发。
        if (_status == PrismRefreshStatus.armed &&
            notification.dragDetails == null) {
          _show();
        }
      } else if (notification is OverscrollNotification) {
        // Android overscroll / super_sliver_list 的越界量：顶部为负。
        _dragOffset = (_dragOffset ?? 0) - notification.overscroll;
        _checkDragOffset();
      } else if (notification is ScrollEndNotification) {
        if (_position.value * _dragSizeFactorLimit >= 1) {
          _show();
        } else {
          _dismiss(PrismRefreshStatus.canceled);
        }
      }
    }
    // 返回 false 让通知继续冒泡，避免影响 NestedScrollView / 外层刷新。
    return false;
  }

  bool _handleOverscrollIndicator(
    OverscrollIndicatorNotification notification,
  ) {
    if (notification.depth != 0 || !notification.leading) return false;
    if (_status == PrismRefreshStatus.drag ||
        _status == PrismRefreshStatus.armed) {
      notification.disallowIndicator();
      return true;
    }
    return false;
  }

  Future<void> _show() {
    if (_status == PrismRefreshStatus.snap ||
        _status == PrismRefreshStatus.refresh) {
      return _pending;
    }
    final completer = Completer<void>();
    final current = completer.future;
    _pending = current;
    _setStatus(PrismRefreshStatus.snap);
    _position
        .animateTo(1 / _dragSizeFactorLimit, duration: _snapDuration)
        .then(
          (_) {
            if (!mounted || _status != PrismRefreshStatus.snap) return;
            _setStatus(PrismRefreshStatus.refresh);
            widget.onRefresh().whenComplete(() {
              if (!completer.isCompleted) completer.complete();
              if (mounted && _status == PrismRefreshStatus.refresh) {
                _dismiss(PrismRefreshStatus.done);
              }
            });
          },
          onError: (Object error, StackTrace stack) {
            if (!completer.isCompleted) completer.completeError(error, stack);
            if (mounted && _status == PrismRefreshStatus.snap) {
              _dismiss(PrismRefreshStatus.canceled);
            }
          },
        );
    return current;
  }

  Future<void> _dismiss(PrismRefreshStatus next) async {
    _setStatus(next);
    if (next == PrismRefreshStatus.done) {
      await _scale.animateTo(1, duration: _dismissDuration);
    } else {
      await _position.animateTo(0, duration: _dismissDuration);
      if (!mounted || _status != next) return;
      _setStatus(PrismRefreshStatus.canceled);
      await _scale.animateTo(1, duration: const Duration(milliseconds: 1));
    }
    if (!mounted || _status != next) return;
    if (mounted) setState(() => _status = null);
    _emit(null);
    _dragOffset = null;
  }

  /// 不依赖滚动地触发刷新；Future 在 onRefresh 完成时结束。
  Future<void> show() {
    if (_status != PrismRefreshStatus.refresh &&
        _status != PrismRefreshStatus.snap) {
      if (_status == null) {
        _dragOffset = 0;
        _position.value = 0;
        _scale.value = 0;
      }
      return _show();
    }
    return _pending;
  }

  Widget _buildIndicator(BuildContext context) {
    final colorScheme = context.colorScheme;
    final color = widget.color ?? colorScheme.primary;
    final background =
        widget.backgroundColor ?? p.SurfaceLevel.page.colorOf(colorScheme);
    final refreshing =
        _status == PrismRefreshStatus.refresh ||
        _status == PrismRefreshStatus.done;
    final opacity = refreshing
        ? 1.0
        : clampDouble(_position.value * _dragSizeFactorLimit, 0, 1);
    final settled = refreshing
        ? 0.0
        : widget.edgeOffset +
              (widget.displacement + _indicatorSize) * _position.value -
              _indicatorSize;

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, settled),
        child: Center(
          child: p.Surface(
            color: background,
            elevation: 2,
            shape: const CircleBorder(),
            child: SizedBox.square(
              dimension: _indicatorSize,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: p.ActivityIndicator(
                  color: color,
                  semanticLabel: widget.semanticsLabel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _handleScroll,
      child: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: _handleOverscrollIndicator,
        child: AnimatedBuilder(
          animation: Listenable.merge([_position, _scale]),
          builder: (context, child) {
            final status = _status;
            if (status == null) return child!;
            return Stack(
              fit: StackFit.passthrough,
              children: [child!, _buildIndicator(context)],
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
