// Material Switch/Checkbox/Radio/Slider 的 Prism 兼容层；未支持字段以 Object? 吞掉。
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

/// Material Switch 的 Prism 版本。
class PrismSwitch extends StatelessWidget {
  const PrismSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.activeColor,
    this.activeThumbColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    this.thumbColor,
    this.trackColor,
    this.trackOutlineColor,
    this.trackOutlineWidth,
    this.thumbIcon,
    this.materialTapTargetSize,
    this.dragStartBehavior,
    this.mouseCursor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.focusNode,
    this.onFocusChange,
    this.autofocus = false,
    this.padding,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final Object? activeColor;
  final Object? activeThumbColor;
  final Object? activeTrackColor;
  final Object? inactiveThumbColor;
  final Object? inactiveTrackColor;
  final Object? thumbColor;
  final Object? trackColor;
  final Object? trackOutlineColor;
  final Object? trackOutlineWidth;
  final Object? thumbIcon;
  final Object? materialTapTargetSize;
  final Object? dragStartBehavior;
  final Object? mouseCursor;
  final Object? focusColor;
  final Object? hoverColor;
  final Object? overlayColor;
  final Object? splashRadius;
  final FocusNode? focusNode;
  final Object? onFocusChange;
  final bool autofocus;
  final Object? padding;

  @override
  Widget build(BuildContext context) => p.Switch(
    value: value,
    onChanged: onChanged,
    semanticLabel: semanticLabel,
  );
}

/// Material Checkbox 的 Prism 版本。
class PrismCheckbox extends StatelessWidget {
  const PrismCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.activeColor,
    this.fillColor,
    this.checkColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.onFocusChange,
    this.autofocus = false,
    this.shape,
    this.side,
    this.semanticLabel,
    this.isError,
    this.mouseCursor,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
  final Object? activeColor;
  final Object? fillColor;
  final Object? checkColor;
  final Object? hoverColor;
  final Object? overlayColor;
  final Object? splashRadius;
  final m.MaterialTapTargetSize? materialTapTargetSize;
  final m.VisualDensity? visualDensity;
  final FocusNode? focusNode;
  final Object? onFocusChange;
  final bool autofocus;
  final Object? shape;
  final Object? side;
  final String? semanticLabel;
  final Object? isError;
  final Object? mouseCursor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: p.Checkbox(value: value, onChanged: onChanged),
  );
}

/// Material Radio 的 Prism 版本。
///
/// Prism 没有 Radio，用 p.Checkbox(isCircle: true) 模拟单选：
/// 选中即 value == groupValue，点击回调把 [value] 交给 onChanged。
/// toggleable 时允许再次点击取消选中。
class PrismRadio<T> extends StatelessWidget {
  const PrismRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.toggleable = false,
    this.activeColor,
    this.fillColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.onFocusChange,
    this.autofocus = false,
    this.semanticLabel,
    this.mouseCursor,
    this.title,
    this.subtitle,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final bool toggleable;
  final Object? activeColor;
  final Object? fillColor;
  final Object? hoverColor;
  final Object? overlayColor;
  final Object? splashRadius;
  final m.MaterialTapTargetSize? materialTapTargetSize;
  final m.VisualDensity? visualDensity;
  final FocusNode? focusNode;
  final Object? onFocusChange;
  final bool autofocus;
  final String? semanticLabel;
  final Object? mouseCursor;
  final Object? title;
  final Object? subtitle;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final onChange = onChanged;
    return Semantics(
      label: semanticLabel,
      selected: selected,
      enabled: onChange != null,
      child: p.Checkbox(
        value: selected,
        isCircle: true,
        onChanged: onChange == null
            ? null
            : (_) {
                if (selected && !toggleable) return;
                onChange(toggleable && selected ? null : value);
              },
      ),
    );
  }
}

/// Material Slider 的 Prism 版本。
class PrismSlider extends StatelessWidget {
  const PrismSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.label,
    this.activeColor,
    this.inactiveColor,
    this.secondaryActiveColor,
    this.thumbColor,
    this.overlayColor,
    this.mouseCursor,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.allowedInteraction,
    this.padding,
    this.showValueIndicator,
    this.secondaryTrackValue,
    this.year2023,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final Object? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final Object? activeColor;
  final Object? inactiveColor;
  final Object? secondaryActiveColor;
  final Object? thumbColor;
  final Object? overlayColor;
  final Object? mouseCursor;
  final Object? semanticFormatterCallback;
  final FocusNode? focusNode;
  final bool autofocus;
  final Object? allowedInteraction;
  final EdgeInsetsGeometry? padding;
  final Object? showValueIndicator;
  final double? secondaryTrackValue;
  final bool? year2023;

  @override
  Widget build(BuildContext context) => p.Slider(
    value: value,
    onChanged: onChanged,
    onChangeEnd: onChangeEnd,
    min: min,
    max: max,
    divisions: divisions,
    label: label,
  );
}
