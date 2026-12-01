// Material TabBarView 形状的 Prism 兼容层：用 PageView 实现，与 m.TabController
// 双向同步（点击标签 animateTo 和拖动页面两条链路），不使用 Material TabBarView。
library;

import 'dart:ui' show SemanticsRole;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;

/// 与 [m.TabController] 联动的分页视图。
///
/// 支持 6 Tab 首页、视频详情多 Tab；`controller.length` 必须与 [children]
/// 长度一致。额外暴露 Prism 迁移期用到的竖向翻页，默认仍为横向。
class PrismTabBarView extends StatefulWidget {
  const PrismTabBarView({
    super.key,
    required this.children,
    this.controller,
    this.physics,
    this.dragStartBehavior = DragStartBehavior.start,
    this.viewportFraction = 1.0,
    this.clipBehavior = Clip.hardEdge,
    this.scrollDirection = Axis.horizontal,
    this.horizontalDragGestureRecognizer,
    this.hitTestBehavior,
  });

  final m.TabController? controller;
  final List<Widget> children;
  final ScrollPhysics? physics;
  final DragStartBehavior dragStartBehavior;
  final double viewportFraction;
  final Clip clipBehavior;
  final Axis scrollDirection;
  final Object? horizontalDragGestureRecognizer;
  final m.HitTestBehavior? hitTestBehavior;

  @override
  State<PrismTabBarView> createState() => _PrismTabBarViewState();
}

class _PrismTabBarViewState extends State<PrismTabBarView> {
  m.TabController? _controller;
  PageController? _pageController;
  int? _currentIndex;
  int _warpUnderwayCount = 0;
  int _scrollUnderwayCount = 0;

  bool get _controllerIsValid => _controller?.animation != null;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateController();
  }

  @override
  void didUpdateWidget(PrismTabBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _updateController();
      _jumpToPage(_currentIndex ?? 0);
    }
    if (widget.viewportFraction != oldWidget.viewportFraction ||
        widget.scrollDirection != oldWidget.scrollDirection) {
      _pageController?.dispose();
      _pageController = null;
      _ensurePageController();
    }
  }

  @override
  void dispose() {
    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleControllerTick);
    }
    _controller = null;
    _pageController?.dispose();
    super.dispose();
  }

  void _updateController() {
    final m.TabController? next =
        widget.controller ?? m.DefaultTabController.maybeOf(context);
    if (next == _controller) return;
    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleControllerTick);
    }
    _controller = next;
    if (next == null) {
      return;
    }
    next.animation!.addListener(_handleControllerTick);
    _currentIndex = next.index;
    _ensurePageController();
    if (_pageController!.initialPage != _currentIndex) {
      _jumpToPage(_currentIndex!);
    }
  }

  void _ensurePageController() {
    final pageController = _pageController;
    if (pageController == null) {
      _pageController = PageController(
        initialPage: _currentIndex ?? 0,
        viewportFraction: widget.viewportFraction,
      );
    }
  }

  void _jumpToPage(int page) {
    final pageController = _pageController;
    if (pageController == null || !pageController.hasClients) return;
    if (pageController.page?.round() == page) return;
    _warpUnderwayCount += 1;
    pageController.jumpToPage(page);
    _warpUnderwayCount -= 1;
  }

  Future<void> _animateToPage(int page) async {
    final pageController = _pageController;
    final controller = _controller;
    if (pageController == null ||
        !pageController.hasClients ||
        controller == null) {
      return;
    }
    _warpUnderwayCount += 1;
    await pageController.animateToPage(
      page,
      duration: controller.animationDuration,
      curve: Curves.ease,
    );
    _warpUnderwayCount -= 1;
  }

  void _handleControllerTick() {
    final controller = _controller;
    if (controller == null || _scrollUnderwayCount > 0) return;
    if (!controller.indexIsChanging) return;
    if (controller.index != _currentIndex) {
      _currentIndex = controller.index;
      _animateToPage(_currentIndex!);
    }
  }

  void _syncControllerOffset() {
    final controller = _controller;
    final pageController = _pageController;
    if (controller == null || pageController == null) return;
    final page = pageController.page;
    if (page == null) return;
    controller.offset = (page - controller.index).clamp(-1.0, 1.0);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    final controller = _controller;
    final pageController = _pageController;
    if (controller == null || pageController == null) return false;
    if (_warpUnderwayCount > 0 || _scrollUnderwayCount > 0) return false;
    if (notification.depth != 0) return false;
    if (!_controllerIsValid) return false;

    _scrollUnderwayCount += 1;
    final page = pageController.page ?? controller.index.toDouble();
    if (notification is ScrollUpdateNotification &&
        !controller.indexIsChanging) {
      if ((page - controller.index).abs() > 1.0) {
        controller.index = page.round();
        _currentIndex = controller.index;
      }
      _syncControllerOffset();
    } else if (notification is ScrollEndNotification) {
      final index = page.round().clamp(0, widget.children.length - 1);
      if (index != controller.index) {
        controller.index = index;
      }
      _currentIndex = controller.index;
      if (!controller.indexIsChanging) {
        _syncControllerOffset();
      }
    }
    _scrollUnderwayCount -= 1;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    assert(
      controller == null || controller.length == widget.children.length,
      'PrismTabBarView: controller.length 必须等于 children.length',
    );
    _ensurePageController();
    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: PageView(
        controller: _pageController,
        scrollDirection: widget.scrollDirection,
        dragStartBehavior: widget.dragStartBehavior,
        clipBehavior: widget.clipBehavior,
        physics: widget.physics == null
            ? const PageScrollPhysics().applyTo(const ClampingScrollPhysics())
            : const PageScrollPhysics().applyTo(widget.physics!),
        children: [
          for (final child in widget.children)
            Semantics(role: SemanticsRole.tabPanel, child: child),
        ],
      ),
    );
  }
}
