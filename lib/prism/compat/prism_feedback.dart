// 反馈提示兼容层：用 Prism BannerHost 与 overlay 自绘加载态，替代 SmartDialog。
library;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// 全局加载态状态；showLoading 自增计数，hideLoading 自减（负数按 0 处理）。
final ValueNotifier<int> _loadingCount = ValueNotifier<int>(0);

/// 加载提示的全局控制器，供应用最外层挂载 [PrismLoadingOverlay] 使用。
class PrismFeedback {
  const PrismFeedback._();

  /// 顶部横幅；没有 [p.BannerHost] 时安全返回，不抛异常。
  static void showBanner(
    BuildContext context,
    String text, {
    p.BannerLevel level = p.BannerLevel.info,
    VoidCallback? onTap,
  }) {
    p.BannerHost.maybeOf(context)?.show(text, level: level, onTap: onTap);
  }

  /// 显示不可取消的加载遮罩；重复调用会叠加引用计数。
  static void showLoading(BuildContext context, [String? message]) {
    _loading.value = (message ?? '').trim().isEmpty ? null : message!.trim();
    _loadingCount.value++;
  }

  /// 关闭一次加载遮罩；与 showLoading 成对使用。
  static void hideLoading() {
    if (_loadingCount.value > 0) _loadingCount.value--;
    if (_loadingCount.value == 0) _loading.value = null;
  }

  /// 便捷 toast：走与 [showBanner] 相同的横幅通道。
  static void showToast(BuildContext context, String text) =>
      showBanner(context, text);

  /// 当前加载文案（null 表示无遮罩）。
  static ValueListenable<String?> get loadingMessage => _loading;

  /// 加载次数；供外部诊断或强制清空。
  static ValueListenable<int> get loadingCount => _loadingCount;

  /// 强制清空加载态（异常兜底用）。
  static void clearLoading() {
    _loadingCount.value = 0;
    _loading.value = null;
  }
}

final ValueNotifier<String?> _loading = ValueNotifier<String?>(null);

/// 应用最外层挂一个本组件后，[PrismFeedback.showLoading] 才会显示。
///
/// 不使用 SmartDialog：通过 [Overlay.of] 在 Navigator 上层插入入口，按
/// Prism 的表面层级与 [p.ActivityIndicator] 自绘，barrier 吞掉点击。
class PrismLoadingOverlay extends StatefulWidget {
  const PrismLoadingOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<PrismLoadingOverlay> createState() => _PrismLoadingOverlayState();
}

class _PrismLoadingOverlayState extends State<PrismLoadingOverlay> {
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    _loading.addListener(_handleChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(context);
  }

  @override
  void didUpdateWidget(PrismLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(context);
  }

  @override
  void dispose() {
    _loading.removeListener(_handleChange);
    _entry?.remove();
    _entry?.dispose();
    super.dispose();
  }

  void _handleChange() => _sync(context);

  void _sync(BuildContext context) {
    final visible = _loadingCount.value > 0;
    if (visible && _entry == null) {
      _entry = OverlayEntry(
        builder: (overlayContext) => _LoadingBarrier(message: _loading.value),
      );
      Overlay.of(context, rootOverlay: true).insert(_entry!);
    } else if (!visible && _entry != null) {
      _entry!.remove();
      _entry!.dispose();
      _entry = null;
    } else if (visible) {
      _entry!.markNeedsBuild();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _LoadingBarrier extends StatelessWidget {
  const _LoadingBarrier({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final text = message;
    return Directionality(
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: m.Material(
        type: m.MaterialType.transparency,
        child: GestureDetector(
          onTap: () {},
          child: ColoredBox(
            color: colorScheme.scrim.withValues(alpha: 0.35),
            child: Center(
              child: p.Surface(
                color: p.SurfaceLevel.block.colorOf(colorScheme),
                shape: p.AppShape.all(p.AppCorner.lg),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const p.ActivityIndicator(),
                      if (text != null && text.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          text,
                          style: p.AppTextStyle.subheadline.of(context),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
