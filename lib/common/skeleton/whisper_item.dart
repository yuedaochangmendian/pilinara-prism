import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/prism/compat.dart' as pc;
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

class WhisperItemSkeleton extends StatelessWidget {
  const WhisperItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.onInverseSurface;
    return Skeleton(
      child: pc.PrismListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        title: UnconstrainedBox(
          alignment: .centerLeft,
          child: Container(width: 100, height: 11, color: color),
        ),
        subtitle: Container(width: 125, height: 11, color: color),
        trailing: Container(width: 50, height: 11, color: color),
      ),
    );
  }
}
