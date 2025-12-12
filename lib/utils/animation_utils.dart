import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:simple_animations/simple_animations.dart';

class AnimationUtils {
  // Fade in animation
  static Widget fadeIn(Widget child, {Duration? duration}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration ?? const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // Scale animation
  static Widget scale(Widget child, {Duration? duration}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.8, end: 1.0),
      duration: duration ?? const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // Slide animation
  static Widget slideIn(Widget child, {Duration? duration, Offset? beginOffset}) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(
        begin: beginOffset ?? const Offset(0.0, 50.0),
        end: Offset.zero,
      ),
      duration: duration ?? const Duration(milliseconds: 500),
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // Combined fade and slide animation
  static Widget fadeSlideIn(Widget child, {Duration? duration, Offset? beginOffset}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration ?? const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(
              begin: beginOffset ?? const Offset(0.0, 30.0),
              end: Offset.zero,
            ),
            duration: duration ?? const Duration(milliseconds: 500),
            curve: Curves.easeOutQuad,
            builder: (context, offset, child) {
              return Transform.translate(
                offset: offset,
                child: child,
              );
            },
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // Pulse animation
  static Widget pulse(Widget child, {Duration? duration}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1.0, end: 1.05),
      duration: duration ?? const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  // Bounce animation
  static Widget bounce(Widget child, {Duration? duration}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration ?? const Duration(milliseconds: 800),
      curve: Curves.bounceOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: child,
        );
      },
      child: child,
    );
  }
}

// Custom page route transition
class CustomPageRoute extends PageRouteBuilder {
  final Widget page;
  final RouteSettings settings;

  CustomPageRoute({required this.page, required this.settings})
      : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

// Scroll animation controller for ListView animations
class ScrollAnimationController extends StatefulWidget {
  final Widget child;
  final ScrollController? scrollController;
  final Axis scrollDirection;
  final bool reverse;

  const ScrollAnimationController({
    Key? key,
    required this.child,
    this.scrollController,
    this.scrollDirection = Axis.vertical,
    this.reverse = false,
  }) : super(key: key);

  @override
  ScrollAnimationControllerState createState() => ScrollAnimationControllerState();
}

class ScrollAnimationControllerState extends State<ScrollAnimationController> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: widget.scrollDirection == Axis.vertical
          ? const Offset(0, 0.2)
          : const Offset(0.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Add listener to scroll controller
    _scrollController.addListener(_scrollListener);

    // Start animation when widget is built
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  void _scrollListener() {
    // Reset animation when scrolling
    if (_scrollController.position.userScrollDirection != ScrollDirection.idle) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    if (widget.scrollController == null) {
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_scrollListener);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
