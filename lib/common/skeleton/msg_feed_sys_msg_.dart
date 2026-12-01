import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as p;

class MsgFeedSysMsgSkeleton extends StatelessWidget {
  const MsgFeedSysMsgSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.onInverseSurface;
    return Skeleton(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 125,
              height: 16,
              color: color,
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              height: 12,
              color: color,
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              height: 12,
              color: color,
            ),
            const SizedBox(height: 4),
            Container(
              width: 100,
              height: 12,
              color: color,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 100,
                height: 10,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
