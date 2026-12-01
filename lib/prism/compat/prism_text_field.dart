// Material TextField/TextFormField 的 Prism 兼容层；保留 Material 形状 API，兼容 codemod 产物。
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/prism_ui.dart' as p;

// 未支持的 Material 参数占位类型（codemod 产物可直接传入，运行时忽略）。
typedef PrismTextFieldGroupId = Object?;
typedef PrismTextFieldToolbarOptions = Object?;
typedef PrismTextFieldStatesController = Object?;
typedef PrismTextFieldAppPrivateCommandCallback = Object?;
typedef PrismTextFieldSpellCheckConfiguration = Object?;
typedef PrismTextFieldContentInsertionConfiguration = Object?;

/// 供 codemod 迁移使用的 TextField 替身。
///
/// 渲染走 [p.TextField]，样式默认取 Prism `context.colorScheme` 与 [p.AppTextStyle]；
/// [decoration] 是 Material 的 [m.InputDecoration]，会被翻译成 Prism 的 [p.InputDecoration]。
/// 未支持的 Material 参数保留在构造函数中以兼容 codemod 产物，但会被忽略。
class PrismTextField extends StatelessWidget {
  const PrismTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.undoController,
    this.decoration,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = m.TextCapitalization.none,
    this.style,
    this.strutStyle,
    this.textAlign = m.TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    this.readOnly = false,
    this.showCursor,
    this.autofocus = false,
    this.obscuringCharacter = '•',
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onTap,
    this.inputFormatters,
    this.enabled,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorColor,
    this.keyboardAppearance,
    this.scrollPadding = const m.EdgeInsets.all(20),
    this.dragStartBehavior = DragStartBehavior.start,
    this.enableInteractiveSelection,
    this.onTapAlwaysCalled = false,
    this.onTapOutside,
    this.mouseCursor,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints = const <String>[],
    this.clipBehavior = m.Clip.hardEdge,
    this.contextMenuBuilder,
    this.canRequestFocus = true,
    this.enableIMEPersonalizedLearning = true,
    this.selectionControls,
    this.magnifierConfiguration,
    this.smartDashesType,
    this.smartQuotesType,
    this.maxLengthEnforcement,
    this.buildCounter,
    this.onAppPrivateCommand,
    this.ignorePointers,
    this.onTapUpOutside,
    this.selectionHeightStyle,
    this.selectionWidthStyle,
    this.cursorOpacityAnimates,
    this.cursorErrorColor,
    this.selectAllOnFocus,
    this.contentInsertionConfiguration,
    this.restorationId,
    this.scribbleEnabled,
    this.stylusHandwritingEnabled,
    this.enableInlinePrediction,
    this.spellCheckConfiguration,
    this.hintLocales,
    this.groupId,
    this.toolbarOptions,
    this.statesController,
    this.appPrivateCommand,
    this.spellCheckConfig,
    this.contentInsertionConfig,
  });

  final m.TextEditingController? controller;
  final m.FocusNode? focusNode;
  final m.UndoHistoryController? undoController;
  final m.InputDecoration? decoration;
  final m.TextInputType? keyboardType;
  final m.TextInputAction? textInputAction;
  final m.TextCapitalization textCapitalization;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign textAlign;
  final m.TextAlignVertical? textAlignVertical;
  final m.TextDirection? textDirection;
  final bool readOnly;
  final bool? showCursor;
  final bool autofocus;
  final String obscuringCharacter;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final int? maxLines;
  final int? minLines;
  final bool expands;
  final int? maxLength;
  final m.ValueChanged<String>? onChanged;
  final m.VoidCallback? onEditingComplete;
  final m.ValueChanged<String>? onSubmitted;
  final m.GestureTapCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final bool? enabled;
  final double cursorWidth;
  final double? cursorHeight;
  final m.Radius? cursorRadius;
  final m.Color? cursorColor;
  final m.Brightness? keyboardAppearance;
  final m.EdgeInsets scrollPadding;
  final DragStartBehavior dragStartBehavior;
  final bool? enableInteractiveSelection;
  final bool onTapAlwaysCalled;
  final m.TapRegionCallback? onTapOutside;
  final m.MouseCursor? mouseCursor;
  final m.ScrollController? scrollController;
  final m.ScrollPhysics? scrollPhysics;
  final Iterable<String>? autofillHints;
  final m.Clip clipBehavior;
  final m.EditableTextContextMenuBuilder? contextMenuBuilder;
  final bool canRequestFocus;
  final bool enableIMEPersonalizedLearning;
  final m.TextSelectionControls? selectionControls;
  final Object? magnifierConfiguration;
  final Object? smartDashesType;
  final Object? smartQuotesType;
  final Object? maxLengthEnforcement;
  final Object? buildCounter;
  final Object? onAppPrivateCommand;
  final Object? ignorePointers;
  final Object? onTapUpOutside;
  final Object? selectionHeightStyle;
  final Object? selectionWidthStyle;
  final Object? cursorOpacityAnimates;
  final Object? cursorErrorColor;
  final Object? selectAllOnFocus;
  final Object? contentInsertionConfiguration;
  final Object? restorationId;
  final Object? scribbleEnabled;
  final Object? stylusHandwritingEnabled;
  final Object? enableInlinePrediction;
  final Object? spellCheckConfiguration;
  final Object? hintLocales;
  final PrismTextFieldGroupId groupId;
  final PrismTextFieldToolbarOptions toolbarOptions;
  final PrismTextFieldStatesController statesController;
  final PrismTextFieldAppPrivateCommandCallback appPrivateCommand;
  final PrismTextFieldSpellCheckConfiguration spellCheckConfig;
  final PrismTextFieldContentInsertionConfiguration contentInsertionConfig;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final baseStyle = p.AppTextStyle.body.of(context).copyWith(
      color: enabled == false
          ? colorScheme.onSurface.withValues(alpha: 0.38)
          : colorScheme.onSurface,
    );
    return p.TextField(
      controller: controller,
      focusNode: focusNode,
      undoController: undoController,
      decoration: translateDecoration(decoration, context),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: baseStyle.merge(style),
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      readOnly: readOnly,
      showCursor: showCursor,
      autofocus: autofocus,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
      enabled: enabled,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      cursorRadius: cursorRadius,
      cursorColor: cursorColor,
      keyboardAppearance: keyboardAppearance,
      scrollPadding: scrollPadding,
      dragStartBehavior: dragStartBehavior,
      enableInteractiveSelection:
          enableInteractiveSelection ?? (!readOnly || !obscureText),
      onTap: onTap,
      onTapAlwaysCalled: onTapAlwaysCalled,
      onTapOutside: onTapOutside,
      mouseCursor: mouseCursor,
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      clipBehavior: clipBehavior,
      canRequestFocus: canRequestFocus,
      enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
      contextMenuBuilder: contextMenuBuilder,
      // selectionControls/magnifierConfiguration 交由 Prism 的平台默认实现。
    );
  }
}

/// 将 Material [m.InputDecoration] 的常用字段翻译为 Prism [p.InputDecoration]。
/// 缺失的字段以 Prism 主题默认值呈现。
p.InputDecoration translateDecoration(
  m.InputDecoration? decoration,
  BuildContext context,
) {
  if (decoration == null) return const p.InputDecoration();
  final label = _labelText(decoration);
  final hint =
      decoration.hintText ??
      (decoration.hint is m.Text ? (decoration.hint! as m.Text).data : null);
  final helper =
      decoration.helperText ??
      (decoration.helper is m.Text ? (decoration.helper! as m.Text).data : null);
  final error =
      decoration.errorText ??
      (decoration.error is m.Text ? (decoration.error! as m.Text).data : null);
  return p.InputDecoration(
    hintText: hint ?? label,
    hintStyle: decoration.hintStyle,
    hintMaxLines: decoration.hintMaxLines,
    helperText: helper,
    errorText: error,
    errorStyle: decoration.errorStyle,
    errorMaxLines: decoration.errorMaxLines,
    counterText: decoration.counterText,
    counterStyle: decoration.counterStyle,
    prefixText: decoration.prefixText,
    prefixStyle: decoration.prefixStyle,
    suffixText: decoration.suffixText,
    suffixStyle: decoration.suffixStyle,
    prefixIcon: decoration.prefixIcon,
    suffixIcon: decoration.suffixIcon,
    prefixIconConstraints: decoration.prefixIconConstraints,
    suffixIconConstraints: decoration.suffixIconConstraints,
    contentPadding: decoration.contentPadding,
    isDense: decoration.isDense,
    isCollapsed: decoration.isCollapsed,
    filled: decoration.filled,
    fillColor: decoration.fillColor,
    hoverColor: decoration.hoverColor,
    border: _translateBorder(decoration.border),
    enabledBorder: _translateBorder(decoration.enabledBorder),
    disabledBorder: _translateBorder(decoration.disabledBorder),
    focusedBorder: _translateBorder(decoration.focusedBorder),
    errorBorder: _translateBorder(decoration.errorBorder),
    focusedErrorBorder: _translateBorder(decoration.focusedErrorBorder),
    constraints: decoration.constraints,
    enabled: decoration.enabled,
    hint: hint == null && label == null ? decoration.hint : null,
  );
}

String? _labelText(m.InputDecoration decoration) {
  final labelText =
      decoration.labelText ??
      (decoration.label is m.Text ? (decoration.label! as m.Text).data : null);
  if (labelText == null) return null;
  final behavior = decoration.floatingLabelBehavior ?? m.FloatingLabelBehavior.auto;
  if (behavior == m.FloatingLabelBehavior.never &&
      decoration.hintText != null) {
    return null;
  }
  return labelText;
}

p.InputBorder? _translateBorder(Object? border) {
  if (border == null || border == m.InputBorder.none) {
    return const p.NoInputBorder();
  }
  if (border is p.InputBorder) return border;
  if (border is m.UnderlineInputBorder) {
    return const p.NoInputBorder();
  }
  if (border is m.OutlineInputBorder) {
    return p.AppInputBorder(
      borderSide: border.borderSide,
      borderRadius: border.borderRadius,
    );
  }
  if (border is m.InputBorder) {
    return p.AppInputBorder(
      borderSide: border.borderSide,
      borderRadius: p.AppRadius.md,
    );
  }
  return null;
}

/// 供 codemod 迁移使用的 TextFormField 替身。
///
/// 基于 [m.FormField<String>] 组装 [PrismTextField]，不使用 Material TextField。
/// 校验/保存/自动校验等表单语义与 Material 一致。
class PrismTextFormField extends m.FormField<String> {
  PrismTextFormField({
    super.key,
    this.controller,
    String? initialValue,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.autovalidateMode,
    this.onFieldSubmitted,
    this.decoration,
    this.focusNode,
    this.undoController,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = m.TextCapitalization.none,
    this.style,
    this.strutStyle,
    this.textAlign = m.TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    this.autofocus = false,
    this.readOnly = false,
    this.showCursor,
    this.obscuringCharacter = '•',
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.maxLengthEnforcement,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.onChanged,
    this.onTap,
    this.onTapAlwaysCalled = false,
    this.onTapOutside,
    this.onEditingComplete,
    this.inputFormatters,
    bool? enabled,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorColor,
    this.keyboardAppearance,
    this.scrollPadding = const m.EdgeInsets.all(20),
    this.enableInteractiveSelection,
    this.buildCounter,
    this.scrollPhysics,
    this.autofillHints,
    this.scrollController,
    this.mouseCursor,
    this.contextMenuBuilder,
    this.enableIMEPersonalizedLearning = true,
    this.canRequestFocus = true,
    this.selectionControls,
    this.magnifierConfiguration,
    this.smartDashesType,
    this.smartQuotesType,
    this.onAppPrivateCommand,
    this.ignorePointers,
    this.onTapUpOutside,
    this.selectionHeightStyle,
    this.selectionWidthStyle,
    this.cursorOpacityAnimates,
    this.cursorErrorColor,
    this.selectAllOnFocus,
    this.contentInsertionConfiguration,
    super.restorationId,
    this.scribbleEnabled,
    this.stylusHandwritingEnabled,
    this.enableInlinePrediction,
    this.spellCheckConfiguration,
    this.hintLocales,
    this.groupId,
    this.toolbarOptions,
    this.statesController,
    this.appPrivateCommand,
    this.spellCheckConfig,
    this.contentInsertionConfig,
  }) : _initialValue = initialValue,
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         enabled: enabled ?? decoration?.enabled ?? true,
         builder: _build,
       );

  final m.TextEditingController? controller;
  final m.ValueChanged<String>? onFieldSubmitted;
  final m.InputDecoration? decoration;
  final String? _initialValue;
  final m.FocusNode? focusNode;
  final m.UndoHistoryController? undoController;
  final m.TextInputType? keyboardType;
  final m.TextInputAction? textInputAction;
  final m.TextCapitalization textCapitalization;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign textAlign;
  final m.TextAlignVertical? textAlignVertical;
  final m.TextDirection? textDirection;
  final bool autofocus;
  final bool readOnly;
  final bool? showCursor;
  final String obscuringCharacter;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final Object? maxLengthEnforcement;
  final int? maxLines;
  final int? minLines;
  final bool expands;
  final int? maxLength;
  final m.ValueChanged<String>? onChanged;
  final m.GestureTapCallback? onTap;
  final bool onTapAlwaysCalled;
  final m.TapRegionCallback? onTapOutside;
  final m.VoidCallback? onEditingComplete;
  final List<TextInputFormatter>? inputFormatters;
  final double cursorWidth;
  final double? cursorHeight;
  final m.Radius? cursorRadius;
  final m.Color? cursorColor;
  final m.Brightness? keyboardAppearance;
  final m.EdgeInsets scrollPadding;
  final bool? enableInteractiveSelection;
  final Object? buildCounter;
  final m.ScrollPhysics? scrollPhysics;
  final Iterable<String>? autofillHints;
  final m.ScrollController? scrollController;
  final m.MouseCursor? mouseCursor;
  final m.EditableTextContextMenuBuilder? contextMenuBuilder;
  final bool enableIMEPersonalizedLearning;
  final bool canRequestFocus;
  final m.TextSelectionControls? selectionControls;
  final Object? magnifierConfiguration;
  final Object? smartDashesType;
  final Object? smartQuotesType;
  final Object? onAppPrivateCommand;
  final Object? ignorePointers;
  final Object? onTapUpOutside;
  final Object? selectionHeightStyle;
  final Object? selectionWidthStyle;
  final Object? cursorOpacityAnimates;
  final Object? cursorErrorColor;
  final Object? selectAllOnFocus;
  final Object? contentInsertionConfiguration;
  final Object? scribbleEnabled;
  final Object? stylusHandwritingEnabled;
  final Object? enableInlinePrediction;
  final Object? spellCheckConfiguration;
  final Object? hintLocales;
  final PrismTextFieldGroupId groupId;
  final PrismTextFieldToolbarOptions toolbarOptions;
  final PrismTextFieldStatesController statesController;
  final PrismTextFieldAppPrivateCommandCallback appPrivateCommand;
  final PrismTextFieldSpellCheckConfiguration spellCheckConfig;
  final PrismTextFieldContentInsertionConfiguration contentInsertionConfig;

  static Widget _build(m.FormFieldState<String> field) {
    final widget = field.widget as PrismTextFormField;
    return _EffectiveControllerScope(
      controller: widget.controller,
      initialValue: widget._initialValue,
      child: Builder(
        builder: (context) {
          final controller = _EffectiveControllerScope.of(context);
          var decoration = widget.decoration;
          final errorText = field.errorText;
          if (errorText != null) {
            final errorBuilder = widget.errorBuilder;
            decoration = (decoration ?? const m.InputDecoration()).copyWith(
              errorText: errorBuilder == null ? errorText : null,
              error: errorBuilder == null
                  ? null
                  : errorBuilder(context, errorText),
            );
          }
          return PrismTextField(
            decoration: decoration,
            controller: controller,
            focusNode: widget.focusNode,
            undoController: widget.undoController,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            style: widget.style,
            strutStyle: widget.strutStyle,
            textAlign: widget.textAlign,
            textAlignVertical: widget.textAlignVertical,
            textDirection: widget.textDirection,
            autofocus: widget.autofocus,
            readOnly: widget.readOnly,
            showCursor: widget.showCursor,
            obscuringCharacter: widget.obscuringCharacter,
            obscureText: widget.obscureText,
            autocorrect: widget.autocorrect,
            enableSuggestions: widget.enableSuggestions,
            maxLengthEnforcement: widget.maxLengthEnforcement,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            expands: widget.expands,
            maxLength: widget.maxLength,
            onChanged: (value) {
              field.didChange(value);
              widget.onChanged?.call(value);
            },
            onTap: widget.onTap,
            onTapAlwaysCalled: widget.onTapAlwaysCalled,
            onTapOutside: widget.onTapOutside,
            onEditingComplete: widget.onEditingComplete,
            onSubmitted: (value) {
              field.didChange(value);
              widget.onFieldSubmitted?.call(value);
            },
            inputFormatters: widget.inputFormatters,
            enabled: widget.enabled,
            cursorWidth: widget.cursorWidth,
            cursorHeight: widget.cursorHeight,
            cursorRadius: widget.cursorRadius,
            cursorColor: widget.cursorColor,
            keyboardAppearance: widget.keyboardAppearance,
            scrollPadding: widget.scrollPadding,
            scrollPhysics: widget.scrollPhysics,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            buildCounter: widget.buildCounter,
            autofillHints: widget.autofillHints,
            scrollController: widget.scrollController,
            enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
            mouseCursor: widget.mouseCursor,
            contextMenuBuilder: widget.contextMenuBuilder,
            selectionControls: widget.selectionControls,
            magnifierConfiguration: widget.magnifierConfiguration,
            canRequestFocus: widget.canRequestFocus,
          );
        },
      ),
    );
  }
}

/// 让 FormField 在无 controller 时也能持有并监听 TextEditingController。
class _EffectiveControllerScope extends StatefulWidget {
  const _EffectiveControllerScope({
    required this.controller,
    required this.initialValue,
    required this.child,
  });

  final m.TextEditingController? controller;
  final String? initialValue;
  final Widget child;

  static m.TextEditingController of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_EffectiveControllerData>()!
          .controller;

  @override
  State<_EffectiveControllerScope> createState() =>
      _EffectiveControllerScopeState();
}

class _EffectiveControllerScopeState extends State<_EffectiveControllerScope> {
  late final m.TextEditingController? _owned;

  m.TextEditingController get _controller => widget.controller ?? _owned!;

  @override
  void initState() {
    super.initState();
    _owned = widget.controller == null
        ? m.TextEditingController(text: widget.initialValue ?? '')
        : null;
    _controller.addListener(_handleChanged);
  }

  @override
  void didUpdateWidget(covariant _EffectiveControllerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _controller.removeListener(_handleChanged);
    if (oldWidget.controller == null && widget.controller != null) {
      _owned?.dispose();
    }
    _controller.addListener(_handleChanged);
  }

  void _handleChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleChanged);
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _EffectiveControllerData(
      controller: _controller,
      child: widget.child,
    );
  }
}

class _EffectiveControllerData extends InheritedWidget {
  const _EffectiveControllerData({
    required this.controller,
    required super.child,
  });

  final m.TextEditingController controller;

  @override
  bool updateShouldNotify(_EffectiveControllerData oldWidget) =>
      oldWidget.controller != controller;
}
