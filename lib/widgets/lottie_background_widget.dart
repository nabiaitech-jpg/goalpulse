import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Reusable Lottie animated background widget.
/// Renders a Lottie animation from a network URL as a decorative background layer.
class LottieBackgroundWidget extends StatelessWidget {
  final String animationUrl;
  final double opacity;
  final BoxFit fit;
  final bool repeat;
  final double? width;
  final double? height;

  const LottieBackgroundWidget({
    super.key,
    required this.animationUrl,
    this.opacity = 0.12,
    this.fit = BoxFit.cover,
    this.repeat = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Lottie.network(
        animationUrl,
        width: width,
        height: height,
        fit: fit,
        repeat: repeat,
        animate: true,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Lottie animation URLs — free public animations from LottieFiles CDN
class LottieAnimations {
  LottieAnimations._();

  /// Floating particles / abstract background
  static const String particles =
      'https://assets10.lottiefiles.com/packages/lf20_uwR49r.json';

  /// Calendar / schedule themed animation
  static const String calendar =
      'https://assets9.lottiefiles.com/packages/lf20_fcfjwiyb.json';

  /// Stars / sparkle celebration
  static const String stars =
      'https://assets4.lottiefiles.com/packages/lf20_touohxv0.json';

  /// Productivity / goal achievement
  static const String productivity =
      'https://assets2.lottiefiles.com/packages/lf20_kkflmtur.json';

  /// Gradient wave / ambient background
  static const String wave =
      'https://assets3.lottiefiles.com/packages/lf20_qp1q7mct.json';

  /// Confetti / success celebration
  static const String confetti =
      'https://assets4.lottiefiles.com/packages/lf20_u4yrau.json';

  /// Abstract circles / ambient
  static const String circles =
      'https://assets5.lottiefiles.com/packages/lf20_qm8eqzse.json';

  /// Pulse / heartbeat energy
  static const String pulse =
      'https://assets6.lottiefiles.com/packages/lf20_xlmz9xwm.json';
}
