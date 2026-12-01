import 'package:prism_ui/prism_ui.dart' as p;

/// Android 适配常量。全量迁移期间保持集中，页面不直接写死。
abstract final class PrismConfig {
  /// 页面栏高度：Prism 默认 72，Android 适配为 56。
  static const double pageToolbarHeight = 56;

  /// 弹层栏高度。
  static const double sheetToolbarHeight = 48;

  /// Liquid Glass 默认关闭；需要时在设置里开启。
  static const bool liquidGlass = false;

  /// 关闭玻璃时的质量档位。
  static const p.LiquidGlassQuality glassQuality = p.LiquidGlassQuality.standard;

  /// 是否启用触感反馈（Dock/开关/长按）。
  static const bool haptics = true;
}
