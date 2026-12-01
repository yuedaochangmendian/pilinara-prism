import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:prism_ui/prism_ui.dart' as p;

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final color = colorScheme.primaryContainer.withValues(alpha: toastOpacity);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom + 30,
      ),
      child: p.Surface(
        color: color,
        shape: p.AppShape.all(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
          child: Text(
            msg,
            style: p.AppTextStyle.footnote.of(context).copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    return p.Surface(
      color: p.SurfaceLevel.block.colorOf(colorScheme),
      shape: p.AppShape.all(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          spacing: 20,
          mainAxisSize: MainAxisSize.min,
          children: [
            //loading animation
            p.ActivityIndicator(color: onSurfaceVariant),
            //msg
            Text(
              msg,
              style: p.AppTextStyle.subheadline.of(
                context,
              ).copyWith(color: onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    return p.Surface(
      color: p.SurfaceLevel.block.colorOf(colorScheme),
      shape: p.AppShape.all(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          spacing: 5,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 22,
              color: onSurfaceVariant,
            ),
            Text(
              msg,
              style: p.AppTextStyle.subheadline.of(
                context,
              ).copyWith(color: onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
