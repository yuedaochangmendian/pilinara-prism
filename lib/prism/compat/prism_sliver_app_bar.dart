// Material SliverAppBar 的 Prism 兼容层；用 SliverPersistentHeader 自绘并保留常用形状 API。
library;

import 'package:flutter/foundation.dart'
    show AsyncCallback, defaultTargetPlatform;
import 'package:flutter/rendering.dart'
    show FloatingHeaderSnapConfiguration, OverScrollHeaderStretchConfiguration;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;
import 'package:prism_ui/icons/icons.dart' as pi;

/// Material SliverAppBar 形状的 Prism 折叠头。
///
/// 先覆盖视频详情 / 空间页常见的 `expandedHeight + flexibleSpace + pinned` 用法：
/// 背景固定在 Prism [p.SurfaceLevel.page]，标题随滚动淡入并收拢到工具栏，
/// `bottom`（通常是 TabBar）贴在头部底边。`elevation` 等 Material 专有样式
/// 保留在构造函数里但忽略，避免把 Material 观感带回页面。
class PrismSliverAppBar extends StatefulWidget {
  const PrismSliverAppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.flexibleSpace,
    this.bottom,
    this.backgroundColor,
    this.centerTitle,
    this.expandedHeight,
    this.collapsedHeight,
    this.pinned = false,
    this.floating = false,
    this.snap = false,
    this.stretch = false,
    this.stretchTriggerOffset = 100,
    this.onStretchTrigger,
    this.systemOverlayStyle,
    this.elevation,
    this.scrolledUnderElevation,
    this.forceElevated = false,
    this.shadowColor,
    this.surfaceTintColor,
    this.foregroundColor,
    this.iconTheme,
    this.actionsIconTheme,
    this.primary = true,
    this.excludeHeaderSemantics = false,
    this.titleSpacing,
    this.toolbarHeight,
    this.leadingWidth,
    this.shape,
  });

  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? flexibleSpace;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final bool? centerTitle;
  final double? expandedHeight;
  final double? collapsedHeight;
  final bool pinned;
  final bool floating;
  final bool snap;
  final bool stretch;
  final double stretchTriggerOffset;
  final AsyncCallback? onStretchTrigger;
  final SystemUiOverlayStyle? systemOverlayStyle;

  // 以下仅用于形状兼容，不参与绘制。
  final double? elevation;
  final double? scrolledUnderElevation;
  final bool forceElevated;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final Color? foregroundColor;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final bool primary;
  final bool excludeHeaderSemantics;
  final double? titleSpacing;
  final double? toolbarHeight;
  final double? leadingWidth;
  final ShapeBorder? shape;

  @override
  State<PrismSliverAppBar> createState() => _PrismSliverAppBarState();
}

class _PrismSliverAppBarState extends State<PrismSliverAppBar>
    with TickerProviderStateMixin {
  late final FloatingHeaderSnapConfiguration? _snapConfiguration;
  late final OverScrollHeaderStretchConfiguration? _stretchConfiguration;

  @override
  void initState() {
    super.initState();
    _snapConfiguration = widget.snap ? FloatingHeaderSnapConfiguration() : null;
    _stretchConfiguration = widget.stretch
        ? OverScrollHeaderStretchConfiguration(
            stretchTriggerOffset: widget.stretchTriggerOffset,
            onStretchTrigger: widget.onStretchTrigger,
          )
        : null;
  }

  @override
  void didUpdateWidget(covariant PrismSliverAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snap != widget.snap) {
      _snapConfiguration = widget.snap
          ? FloatingHeaderSnapConfiguration()
          : null;
    }
    if (oldWidget.stretch != widget.stretch ||
        oldWidget.stretchTriggerOffset != widget.stretchTriggerOffset ||
        oldWidget.onStretchTrigger != widget.onStretchTrigger) {
      _stretchConfiguration = widget.stretch
          ? OverScrollHeaderStretchConfiguration(
              stretchTriggerOffset: widget.stretchTriggerOffset,
              onStretchTrigger: widget.onStretchTrigger,
            )
          : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final toolbar = widget.toolbarHeight ?? 56.0;
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0;
    final minExtent = toolbar + bottomHeight;
    final maxExtent = widget.expandedHeight ?? minExtent;
    final height = maxExtent < minExtent ? minExtent : maxExtent;
    final centerTitle =
        widget.centerTitle ??
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);

    return SliverPersistentHeader(
      pinned: widget.pinned,
      floating: widget.floating,
      delegate: _PrismSliverAppBarDelegate(
        minExtent: minExtent,
        maxExtent: height,
        toolbarHeight: toolbar,
        bottomHeight: bottomHeight,
        centerTitle: centerTitle,
        onBuild: (context, shrinkOffset, overlapsContent) => _buildBar(
          context,
          shrinkOffset,
          maxExtent - minExtent,
          overlapsContent,
        ),
        vsync: this,
        snapConfiguration: _snapConfiguration,
        stretchConfiguration: _stretchConfiguration,
      ),
    );
  }

  Widget _buildBar(
    BuildContext context,
    double shrinkOffset,
    double flexibleExtent,
    bool overlapsContent,
  ) {
    final colorScheme = context.colorScheme;
    final background =
        widget.backgroundColor ?? p.SurfaceLevel.page.colorOf(colorScheme);
    final progress = flexibleExtent <= 0
        ? 1.0
        : (shrinkOffset / flexibleExtent).clamp(0.0, 1.0);
    final flexible = widget.flexibleSpace;

    final toolbar = _buildToolbar(context, progress, overlapsContent);
    final overlay = widget.systemOverlayStyle;

    Widget bar = p.Surface(
      color: background,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          if (flexible != null)
            IgnorePointer(
              ignoring: progress > 0.95,
              child: Opacity(
                opacity: 1 - progress,
                child: SizedBox.expand(child: flexible),
              ),
            ),
          toolbar,
        ],
      ),
    );

    if (overlay != null) {
      bar = AnnotatedRegion<SystemUiOverlayStyle>(value: overlay, child: bar);
    }

    final bottom = widget.bottom;
    if (bottom == null) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: bar),
        bottom,
      ],
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    double progress,
    bool overlapsContent,
  ) {
    final colorScheme = context.colorScheme;
    final expandedTitle = widget.title;
    final flexible = widget.flexibleSpace;
    final titleOpacity = flexible == null ? 1.0 : progress;
    Widget? title = expandedTitle;
    if (title != null && flexible != null) {
      title = IgnorePointer(
        ignoring: titleOpacity < 0.05,
        child: Opacity(opacity: titleOpacity, child: title),
      );
    }
    if (title != null) {
      title = DefaultTextStyle(
        style: p.AppTextStyle.title3
            .of(context)
            .copyWith(color: colorScheme.onSurface),
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: title,
      );
    }

    final leading = widget.leading ?? _defaultLeading(context);
    final actions = widget.actions ?? const <Widget>[];
    final iconTheme = IconThemeData(color: colorScheme.onSurfaceVariant);
    final centerTitle = widget.centerTitle ?? false;

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: widget.toolbarHeight ?? 56,
      child: IconTheme(
        data: iconTheme,
        child: NavigationToolbar(
          leading: leading,
          middle: title,
          trailing: actions.isEmpty ? null : Row(children: actions),
          centerMiddle: centerTitle,
          middleSpacing:
              widget.titleSpacing ?? NavigationToolbar.kMiddleSpacing,
        ),
      ),
    );
  }

  Widget? _defaultLeading(BuildContext context) {
    if (!widget.automaticallyImplyLeading) return null;
    final route = ModalRoute.of(context);
    if (route?.impliesAppBarDismissal != true && !Navigator.canPop(context)) {
      return null;
    }
    return p.IconButton(
      onPressed: () => Navigator.maybePop(context),
      icon: pi.GlyphIcon(pi.Glyphs.backFor(defaultTargetPlatform)),
      tooltip: '返回',
    );
  }
}

class _PrismSliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  const _PrismSliverAppBarDelegate({
    required this.minExtent,
    required this.maxExtent,
    required this.toolbarHeight,
    required this.bottomHeight,
    required this.centerTitle,
    required this.onBuild,
    required this.vsync,
    this.snapConfiguration,
    this.stretchConfiguration,
  });

  @override
  final double minExtent;
  @override
  final double maxExtent;
  final double toolbarHeight;
  final double bottomHeight;
  final bool centerTitle;
  final Widget Function(BuildContext, double, bool) onBuild;
  @override
  final TickerProvider vsync;
  @override
  final FloatingHeaderSnapConfiguration? snapConfiguration;
  @override
  final OverScrollHeaderStretchConfiguration? stretchConfiguration;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => onBuild(context, shrinkOffset, overlapsContent);

  @override
  bool shouldRebuild(covariant _PrismSliverAppBarDelegate old) =>
      minExtent != old.minExtent ||
      maxExtent != old.maxExtent ||
      toolbarHeight != old.toolbarHeight ||
      bottomHeight != old.bottomHeight ||
      centerTitle != old.centerTitle ||
      snapConfiguration != old.snapConfiguration ||
      stretchConfiguration != old.stretchConfiguration;
}
