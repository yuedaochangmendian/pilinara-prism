// Prism 兼容层 codemod。
//
// 只做「加 import + 标识符加 pc. 前缀」的语法级替换，不改布局结构。
// 用法：
//   dart run tool/migrate_to_prism.dart --dry-run lib/pages/setting
//   dart run tool/migrate_to_prism.dart lib/pages/setting
//
// 约束：只处理 lib/pages 下的 .dart；不动 lib/common（共享组件由组件轨道
// 单独处理），避免与页面批次互相踩文件。
import 'dart:io';

const _importLine = "import 'package:PiliPlus/prism/compat.dart' as pc;";

/// 先长后短，避免 SimpleScaffold 被 Scaffold 规则先吃掉。
const _widgets = <String, String>{
  'SimpleScaffold': 'PrismScaffold',
  'Scaffold': 'PrismScaffold',
  'AppBar': 'PrismAppBar',
  'ListTile': 'PrismListTile',
  'Card': 'PrismCard',
  'TextField': 'PrismTextField',
  'TextFormField': 'PrismTextFormField',
  'TextButton': 'PrismTextButton',
  'FilledButton': 'PrismFilledButton',
  'OutlinedButton': 'PrismOutlinedButton',
  'IconButton': 'PrismIconButton',
  'Switch': 'PrismSwitch',
  'Checkbox': 'PrismCheckbox',
  'Radio': 'PrismRadio',
  'Slider': 'PrismSlider',
  'Divider': 'PrismDivider',
  'TabBar': 'PrismTabBar',
  'TabBarView': 'PrismTabBarView',
  'RefreshIndicator': 'PrismRefresh',
  'SliverAppBar': 'PrismSliverAppBar',
  'AlertDialog': 'PrismAlertDialog',
  'SimpleDialog': 'PrismSimpleDialog',
  'FloatingActionButton': 'PrismFab',
  'Badge': 'PrismBadge',
};

const _functions = <String, String>{
  'showDialog': 'prismShowDialog',
  'showModalBottomSheet': 'prismShowSheet',
  'showMenu': 'prismShowMenu',
  'showDatePicker': 'prismShowDatePicker',
  'showTimePicker': 'prismShowTimePicker',
};

void main(List<String> args) {
  final dryRun = args.contains('--dry-run');
  final roots = args.where((arg) => !arg.startsWith('--')).toList();
  final targets = roots.isEmpty ? ['lib/pages'] : roots;
  var changed = 0;
  var scanned = 0;

  for (final target in targets) {
    final directory = Directory(target);
    if (!directory.existsSync()) {
      stderr.writeln('skip missing: $target');
      continue;
    }
    final normalized = directory.absolute.path.replaceAll('\\', '/');
    if (!normalized.contains('/lib/pages')) {
      stderr.writeln('skip outside lib/pages: $target');
      continue;
    }
    for (final entity in directory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      scanned++;
      final original = entity.readAsStringSync();
      if (original.contains("prism/compat.dart")) {
        continue;
      }
      var text = original;
      var replacements = 0;
      for (final entry in _widgets.entries) {
        final pattern = RegExp('(?<![\\w.])${RegExp.escape(entry.key)}\\s*\\(');
        text = text.replaceAllMapped(pattern, (match) {
          replacements++;
          return 'pc.${entry.value}(';
        });
      }
      for (final entry in _functions.entries) {
        final pattern = RegExp('(?<![\\w.])${RegExp.escape(entry.key)}\\s*\\(');
        text = text.replaceAllMapped(pattern, (match) {
          replacements++;
          return 'pc.${entry.value}(';
        });
      }
      if (!text.contains('SimpleScaffold(') &&
          !text.contains('SimpleScaffold ')) {
        text = text.replaceAll(
          RegExp(
            r"^import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';\r?\n",
            multiLine: true,
          ),
          '',
        );
      }
      if (replacements == 0) {
        continue;
      }
      final newline = text.contains('\r\n') ? '\r\n' : '\n';
      final importIndex = _lastImportEnd(text);
      if (importIndex == -1) {
        stderr.writeln('no import block: ${entity.path}');
        continue;
      }
      text = text.substring(0, importIndex) +
          _importLine +
          newline +
          text.substring(importIndex);
      changed++;
      if (!dryRun) {
        entity.writeAsStringSync(text);
      }
      stdout.writeln('${dryRun ? 'would change' : 'changed'}: '
          '${entity.path} ($replacements)');
    }
  }
  stdout.writeln('scanned=$scanned changed=$changed dryRun=$dryRun');
}

int _lastImportEnd(String text) {
  final matches = RegExp(r"^import .*?;\s*$", multiLine: true).allMatches(text);
  if (matches.isEmpty) {
    return -1;
  }
  return matches.last.end;
}
