import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../components/components.dart';
import '../../tokens/tokens.dart';

/// 아직 만들지 않은 화면의 자리. 2차에서 실제 화면으로 바꿔요.
class PendingScreen extends StatelessWidget {
  const PendingScreen({
    super.key,
    required this.title,
    this.type = TopBarType.page,
  });

  final String title;
  final TopBarType type;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.bgSurface,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopBar(
              type: type,
              title: title,
              showMore: false,
              onBack: () => context.pop(),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
