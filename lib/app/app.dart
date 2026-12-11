import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../strings/ko.dart';
import '../tokens/tokens.dart';
import 'router.dart';

class JippickApp extends StatefulWidget {
  const JippickApp({super.key, this.router});

  /// 테스트에서 시작 화면을 바꿀 때 넣어요.
  final GoRouter? router;

  @override
  State<JippickApp> createState() => _JippickAppState();
}

class _JippickAppState extends State<JippickApp> {
  late final GoRouter _router = widget.router ?? buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: Ko.appName,
      debugShowCheckedModeBanner: false,
      theme: JippickTheme.light(),
      routerConfig: _router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: DefaultTextStyle(
          style: JippickText.bodyM.copyWith(color: context.colors.textPrimary),
          child: child!,
        ),
      ),
    );
  }
}
