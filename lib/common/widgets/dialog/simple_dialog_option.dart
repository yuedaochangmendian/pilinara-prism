import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

final EdgeInsets _padding = PlatformUtils.isMobile
    ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
    : const EdgeInsets.symmetric(horizontal: 16, vertical: 10);

class DialogOption extends StatelessWidget {
  const DialogOption({
    super.key,
    this.onPressed,
    this.child,
  });

  final VoidCallback? onPressed;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return p.PressSurface(
      fill: context.colorScheme.onSurface.withValues(alpha: 0.05),
      shape: p.AppShape.none,
      onPressed: onPressed,
      padding: _padding,
      child: child ?? const SizedBox.shrink(),
    );
  }
}
