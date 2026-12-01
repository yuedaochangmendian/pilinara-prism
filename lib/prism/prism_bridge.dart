import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

import 'package:PiliPlus/prism/prism_config.dart';
import 'package:PiliPlus/prism/prism_scheme.dart';
import 'package:PiliPlus/utils/storage_pref.dart';

/// 在 GetMaterialApp.builder 内注入 Prism 必需的作用域。
///
/// Prism 组件不是 Material 组件，它们依赖自己的 Theme/Measure/View/本地化
/// 作用域；这里把它们放在 Navigator 之上，保证页面、对话框、弹层都能取到。
class PrismBridge extends StatelessWidget {
  const PrismBridge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final materialTheme = m.Theme.of(context);
    final scheme = PrismScheme.fromMaterial(
      materialTheme.colorScheme,
      pureBlack:
          Pref.isPureBlackTheme && materialTheme.brightness == m.Brightness.dark,
    );
    final mediaQuery = MediaQuery.of(context);

    return p.ViewScope(
      size: mediaQuery.size,
      isMobile: true,
      child: p.Theme(
        data: p.ThemeData(
          colorScheme: scheme,
          fontFamily: Pref.appFont,
        ),
        child: Builder(
          // 必须在 prism.Theme 之下创建 Measure，才能量到 Prism 的文本样式。
          builder: (context) => p.MeasureScope(
            measure: p.Measure.of(context, Pref.defaultTextScale),
            child: DefaultSelectionStyle(
              selectionColor: scheme.primary.withValues(alpha: 0.3),
              cursorColor: scheme.primary,
              child: p.LiquidGlassScope(
                enabled: PrismConfig.liquidGlass,
                quality: PrismConfig.glassQuality,
                child: p.LiquidGlassHost(
                  enabled: PrismConfig.liquidGlass,
                  child: p.BannerHost(
                    stacked: false,
                    topInset: 0,
                    child: child,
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
