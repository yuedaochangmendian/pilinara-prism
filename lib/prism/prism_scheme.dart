import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// 把 PiliNara 现有的 Material ColorScheme 1:1 映射成 Prism ColorScheme。
///
/// 使用角色映射而不是重新 seed，保证未迁移的插件/平台弹层与 Prism 页面
/// 颜色完全一致，同时保留动态取色、纯黑、自定义色。
abstract final class PrismScheme {
  static p.ColorScheme fromMaterial(
    m.ColorScheme s, {
    bool pureBlack = false,
  }) {
    final scheme = p.ColorScheme(
      brightness: s.brightness,
      primary: s.primary,
      onPrimary: s.onPrimary,
      primaryContainer: s.primaryContainer,
      onPrimaryContainer: s.onPrimaryContainer,
      primaryFixed: s.primaryFixed,
      primaryFixedDim: s.primaryFixedDim,
      onPrimaryFixed: s.onPrimaryFixed,
      onPrimaryFixedVariant: s.onPrimaryFixedVariant,
      secondary: s.secondary,
      onSecondary: s.onSecondary,
      secondaryContainer: s.secondaryContainer,
      onSecondaryContainer: s.onSecondaryContainer,
      secondaryFixed: s.secondaryFixed,
      secondaryFixedDim: s.secondaryFixedDim,
      onSecondaryFixed: s.onSecondaryFixed,
      onSecondaryFixedVariant: s.onSecondaryFixedVariant,
      tertiary: s.tertiary,
      onTertiary: s.onTertiary,
      tertiaryContainer: s.tertiaryContainer,
      onTertiaryContainer: s.onTertiaryContainer,
      tertiaryFixed: s.tertiaryFixed,
      tertiaryFixedDim: s.tertiaryFixedDim,
      onTertiaryFixed: s.onTertiaryFixed,
      onTertiaryFixedVariant: s.onTertiaryFixedVariant,
      error: s.error,
      onError: s.onError,
      errorContainer: s.errorContainer,
      onErrorContainer: s.onErrorContainer,
      surface: s.surface,
      onSurface: s.onSurface,
      surfaceDim: s.surfaceDim,
      surfaceBright: s.surfaceBright,
      surfaceContainerLowest: s.surfaceContainerLowest,
      surfaceContainerLow: s.surfaceContainerLow,
      surfaceContainer: s.surfaceContainer,
      surfaceContainerHigh: s.surfaceContainerHigh,
      surfaceContainerHighest: s.surfaceContainerHighest,
      onSurfaceVariant: s.onSurfaceVariant,
      outline: s.outline,
      outlineVariant: s.outlineVariant,
      shadow: s.shadow,
      scrim: s.scrim,
      inverseSurface: s.inverseSurface,
      onInverseSurface: s.onInverseSurface,
      inversePrimary: s.inversePrimary,
      surfaceTint: s.surfaceTint,
    );
    return scheme.toPureBlack(pureBlack);
  }
}
