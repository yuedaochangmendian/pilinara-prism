import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/icons/icons.dart' as pi;
import 'package:prism_ui/prism_ui.dart' as p;

import 'package:PiliPlus/prism/prism_config.dart';

/// Material 形状的 Prism AppBar。
///
/// 只保留 PiliNara 页面真正用到的字段；`elevation`/`titleSpacing` 等
/// Material 专有样式不再暴露，避免迁移后又回到 Material 观感。
class PrismAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PrismAppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.bottom,
    this.centerTitle = false,
    this.toolbarHeight,
    this.backgroundColor,
    this.automaticallyImplyLeading = true,
    this.flexibleSpace,
    this.systemOverlayStyle,
    this.elevation,
    this.foregroundColor,
    this.titleTextStyle,
    this.titleSpacing,
    this.shape,
    this.primary,
    this.shadowColor,
    this.surfaceTintColor,
    this.forceMaterialTransparency,
  });

  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;

  /// 放在页面栏下方的固定头（通常是 TabBar）。
  final PreferredSizeWidget? bottom;

  final bool centerTitle;
  final double? toolbarHeight;
  final Color? backgroundColor;
  final bool automaticallyImplyLeading;

  /// 简单的背景层；折叠头请直接用 Sliver 版本。
  final Widget? flexibleSpace;

  final SystemUiOverlayStyle? systemOverlayStyle;

  // Material 形状兼容字段：Prism 浮动栏不使用高度/阴影/形状。
  final double? elevation;
  final Color? foregroundColor;
  final TextStyle? titleTextStyle;
  final double? titleSpacing;
  final ShapeBorder? shape;
  final bool? primary;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final bool? forceMaterialTransparency;

  double get _height => toolbarHeight ?? PrismConfig.pageToolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    // 单独使用（例如放进 Material Scaffold）时只画工具栏；
    // 正常路径由 PrismScaffold 负责浮动栏和 bottom 头。
    return p.AppBar(
      leading: leading,
      title: title,
      actions: actions ?? const [],
      centerTitle: centerTitle,
      toolbarHeight: _height,
      titleTextStyle: titleTextStyle,
      systemOverlayStyle: systemOverlayStyle,
    );
  }
}

/// Material 形状的 Prism Scaffold。
///
/// 与 Material `Scaffold` 的差异：
/// - `bottom` 通过 `PrismScaffold.header` 实现，不再挂在 AppBar 上；
/// - body 默认从浮动栏下方开始（不再穿到栏下），需要沉浸的页面自行
///   用 `PrismScaffoldBodyUnderBar` 或自定义 sliver。
class PrismScaffold extends StatelessWidget {
  const PrismScaffold({
    super.key,
    this.appBar,
    this.body,
    this.fab,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.drawer,
    this.endDrawer,
    this.bottomNavigationBar,
    this.bottomSheet,
    this.persistentFooterButtons,
    this.drawerScrimColor,
    this.drawerEdgeDragWidth,
    this.drawerEnableOpenDragGesture,
    this.endDrawerEnableOpenDragGesture,
    this.primary,
    this.extendBody,
    this.extendBodyBehindAppBar,
    this.hitTestBehavior,
    this.restorationId,
  });

  final Widget? appBar;
  final Widget? body;
  final Widget? fab;
  final Widget? floatingActionButton;
  final Object? floatingActionButtonLocation;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;

  // Material 形状兼容字段：迁移期接收，抽屉/底栏等由后续页面批次重写。
  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? bottomNavigationBar;
  final Widget? bottomSheet;
  final Object? persistentFooterButtons;
  final Color? drawerScrimColor;
  final double? drawerEdgeDragWidth;
  final bool? drawerEnableOpenDragGesture;
  final bool? endDrawerEnableOpenDragGesture;
  final bool? primary;
  final bool? extendBody;
  final bool? extendBodyBehindAppBar;
  final Object? hitTestBehavior;
  final Object? restorationId;

  static final ValueNotifier<bool> _neverLoading = ValueNotifier(false);

  PrismAppBar? get _prismBar =>
      appBar is PrismAppBar ? appBar as PrismAppBar : null;

  @override
  Widget build(BuildContext context) {
    final bar = appBar;
    if (bar == null) {
      // 无 AppBar 的沉浸页（视频/直播全屏）：body 铺满，不额外加状态栏。
      return _CustomBarScaffold(
        appBar: const SizedBox.shrink(),
        body: body ?? const SizedBox.shrink(),
        fab: this.fab ?? floatingActionButton,
        backgroundColor: backgroundColor,
      );
    }
    if (bar is! PrismAppBar) {
      // 自定义 AppBar（Obx、MultiSelectAppBarWidget、SimpleAppBar、SizedBox）
      // 自己已经包含状态栏/标题布局，按原 SimpleScaffold 的 Column 语义处理，
      // 避免 ScaffoldBar 再叠加一次状态栏。
      return _CustomBarScaffold(
        appBar: bar,
        body: body ?? const SizedBox.shrink(),
        fab: this.fab ?? floatingActionButton,
        backgroundColor: backgroundColor,
      );
    }
    final prismBar = _prismBar!;
    final barHeight = PrismConfig.pageToolbarHeight +
        (prismBar.bottom?.preferredSize.height ?? 0);
    final pBar = p.ScaffoldBar(
      isCompact: false,
      listenable: _neverLoading,
      loading: _neverLoading,
      height: barHeight,
      backgroundColor: prismBar.backgroundColor,
      builder: _buildBar,
    );

    Widget content = p.PrismScaffold(
      bar: pBar,
      body: _PrismBody(
        hasHeader: false,
        child: body ?? const SizedBox.shrink(),
      ),
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );

    final fab = this.fab ?? floatingActionButton;
    if (fab != null) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          content,
          PositionedDirectional(
            end: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: fab,
          ),
        ],
      );
    }
    return m.Material(type: m.MaterialType.transparency, child: content);
  }

  Widget _buildBar(BuildContext context) {
    final bar = _prismBar;
    if (bar == null) {
      // 自定义 AppBar（如 MultiSelectAppBarWidget）：先原样渲染，后续批次再重写。
      return appBar!;
    }
    final flexibleSpace = bar.flexibleSpace;
    final toolbar = p.AppBar(
      leading: bar.leading ?? _defaultLeading(context, bar),
      title: bar.title,
      actions: bar.actions ?? const [],
      centerTitle: bar.centerTitle,
      toolbarHeight: bar.toolbarHeight ?? PrismConfig.pageToolbarHeight,
      systemOverlayStyle: bar.systemOverlayStyle,
    );
    final bottom = bar.bottom;
    final content = bottom == null
        ? toolbar
        : Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [toolbar, bottom],
          );
    if (flexibleSpace == null) {
      return content;
    }
    return Stack(
      fit: StackFit.expand,
      children: [flexibleSpace, content],
    );
  }

  Widget? _defaultLeading(BuildContext context, PrismAppBar bar) {
    if (!bar.automaticallyImplyLeading) {
      return null;
    }
    final route = ModalRoute.of(context);
    final canPop = Navigator.canPop(context);
    if (route?.impliesAppBarDismissal != true && !canPop) {
      return null;
    }
    return p.IconButton(
      onPressed: () => Navigator.maybePop(context),
      icon: const pi.GlyphIcon(pi.Glyphs.chevronBack),
      tooltip: '返回',
    );
  }
}

/// 让 body 从浮动栏下方开始，并移除 Prism 已注入的顶部 padding，
/// 避免 SafeArea/ListView 二次留白。
class _PrismBody extends StatelessWidget {
  const _PrismBody({required this.hasHeader, required this.child});

  final bool hasHeader;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (hasHeader) {
      return child;
    }
    final top = MediaQuery.paddingOf(context).top;
    return SafeArea(
      top: false,
      bottom: true,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: child,
        ),
      ),
    );
  }
}

/// 自定义 AppBar 的页面：沿用原 SimpleScaffold 的 Column 语义，
/// 不再让 ScaffoldBar 叠加状态栏。
class _CustomBarScaffold extends StatelessWidget {
  const _CustomBarScaffold({
    required this.appBar,
    required this.body,
    this.fab,
    this.backgroundColor,
  });

  final Widget appBar;
  final Widget body;
  final Widget? fab;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        appBar,
        Expanded(child: body),
      ],
    );
    final fab = this.fab;
    if (fab != null) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          content,
          PositionedDirectional(
            end: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: fab,
          ),
        ],
      );
    }
    return m.Material(
      type: m.MaterialType.transparency,
      child: p.Surface(
        color: backgroundColor ??
            p.SurfaceLevel.page.colorOf(context.colorScheme),
        child: content,
      ),
    );
  }
}
