import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'pages/landing_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  bool get _shouldUseMobilePreview {
    return kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xff070B1A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff7C4DFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const LandingPage(),
      builder: (context, child) {
        if (!_shouldUseMobilePreview) {
          return child ?? const SizedBox();
        }

        return _MobilePreview(
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}

class _MobilePreview extends StatelessWidget {
  final Widget child;

  const _MobilePreview({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableHeight = constraints.maxHeight;

        final double frameHeight = (availableHeight - 36)
            .clamp(640.0, 820.0)
            .toDouble();

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xff020617),
                Color(0xff10172A),
                Color(0xff1E1B4B),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Container(
              width: 390,
              height: frameHeight,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(38),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 35,
                    offset: Offset(0, 18),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}