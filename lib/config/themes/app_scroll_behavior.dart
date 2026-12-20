import 'package:flutter/material.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _BottomBouncePhysics(parent: super.getScrollPhysics(context));

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Android's stretch effect can move the header even when pixels are clamped.
    if (axisDirectionToAxis(details.direction) == Axis.vertical) return child;
    return super.buildOverscrollIndicator(context, child, details);
  }
}

class _BottomBouncePhysics extends ScrollPhysics {
  const _BottomBouncePhysics({super.parent});

  static const _bounce = BouncingScrollPhysics();

  @override
  _BottomBouncePhysics applyTo(ScrollPhysics? ancestor) =>
      _BottomBouncePhysics(parent: buildParent(ancestor));

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (position.axis == Axis.horizontal) {
      return super.applyBoundaryConditions(position, value);
    }
    // Returning the rejected distance keeps pull-to-refresh notifications alive.
    final pastTop = position.axisDirection == AxisDirection.up
        ? value > position.maxScrollExtent
        : value < position.minScrollExtent;
    return pastTop
        ? const ClampingScrollPhysics().applyBoundaryConditions(position, value)
        : 0;
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      position.axis == Axis.vertical
      ? _bounce.applyPhysicsToUserOffset(position, offset)
      : super.applyPhysicsToUserOffset(position, offset);

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => position.axis == Axis.vertical
      ? _bounce.createBallisticSimulation(position, velocity)
      : super.createBallisticSimulation(position, velocity);
}
