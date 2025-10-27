import 'package:flutter/material.dart';
import 'package:animations/animations.dart';

/// A widget that provides animated transitions between screens
class AnimatedScreenTransition extends StatelessWidget {
  final Widget child;

  const AnimatedScreenTransition({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return PageTransitionSwitcher(
      duration: const Duration(milliseconds: 300),
      reverse: false,
      transitionBuilder:
          (
            Widget child,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            );
          },
      child: child,
    );
  }
}

/// Extension on PageRouteBuilder to add common transitions
extension PageRouteTransitionExtension on MaterialPageRoute {
  static Route<T> fadeTransition<T>({
    required Widget Function(BuildContext, Animation<double>, Animation<double>)
    pageBuilder,
    RouteSettings? settings,
    Duration transitionDuration = const Duration(milliseconds: 300),
    Duration reverseTransitionDuration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: pageBuilder,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            return FadeTransition(opacity: animation, child: child);
          },
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      settings: settings,
    );
  }

  static Route<T> slideTransition<T>({
    required Widget Function(BuildContext, Animation<double>, Animation<double>)
    pageBuilder,
    RouteSettings? settings,
    Duration transitionDuration = const Duration(milliseconds: 300),
    Duration reverseTransitionDuration = const Duration(milliseconds: 300),
    Offset beginOffset = const Offset(1.0, 0.0),
    Offset endOffset = Offset.zero,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: pageBuilder,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final slideAnimation = Tween<Offset>(
              begin: beginOffset,
              end: endOffset,
            ).animate(animation);

            return SlideTransition(position: slideAnimation, child: child);
          },
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      settings: settings,
    );
  }

  static Route<T> scaleTransition<T>({
    required Widget Function(BuildContext, Animation<double>, Animation<double>)
    pageBuilder,
    RouteSettings? settings,
    Duration transitionDuration = const Duration(milliseconds: 300),
    Duration reverseTransitionDuration = const Duration(milliseconds: 300),
    double beginScale = 0.0,
    double endScale = 1.0,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: pageBuilder,
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            final scaleAnimation = Tween<double>(
              begin: beginScale,
              end: endScale,
            ).animate(animation);

            return ScaleTransition(scale: scaleAnimation, child: child);
          },
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      settings: settings,
    );
  }
}
