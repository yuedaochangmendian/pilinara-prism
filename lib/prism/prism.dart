/// PiliNara 的 Prism UI 统一入口。
///
/// 页面只 import 这个文件；需要 Material 图标常量时用 `PIcons`，
/// 不要再直接 import material_ui 的页面组件。
library;

export 'package:flutter/widgets.dart';
export 'package:prism_ui/prism_ui.dart' hide PrismScaffold;

export 'icons.dart';
export 'prism_bridge.dart';
export 'prism_config.dart';
export 'prism_localizations.dart';
export 'prism_scaffold.dart';
export 'prism_scheme.dart';
