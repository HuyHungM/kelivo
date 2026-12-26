import 'dart:math' as math;

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderFlow;
import 'package:provider/provider.dart';

import '../../../core/providers/update_provider.dart';
import '../widgets/update_detail_body.dart';
import '../widgets/update_controls.dart';

Future<void> showUpdateDetails(BuildContext context, {bool whatsNew = false}) {
  final update = context.read<UpdateProvider>();
  final box = context.findRenderObject() as RenderBox?;
  final anchor = !whatsNew && box != null && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return showGeneralDialog<void>(
    context: context,
    anchorPoint: anchor?.center,
    routeSettings: const RouteSettings(name: updateDetailsRouteName),
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: dark ? .5 : .28),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 350),
    // Flow listens to the route animation at paint time. Keep its delegate and
    // child in the cached route page throughout the flight.
    pageBuilder: (_, animation, _) {
      final panel = ChangeNotifierProvider.value(
        value: update,
        child: _UpdatePanel(whatsNew: whatsNew),
      );
      return SafeArea(
        bottom: false,
        child: _PanelFlow(
          delegate: _PanelTransition(animation, anchor),
          children: [
            if (anchor == null)
              FadeScaleTransition(animation: animation, child: panel)
            else
              panel,
          ],
        ),
      );
    },
    transitionBuilder: (_, _, _, child) => child,
  );
}

class _PanelFlow extends Flow {
  _PanelFlow({required super.delegate, required super.children});

  @override
  RenderFlow createRenderObject(BuildContext context) =>
      _PanelRenderFlow(delegate: delegate);
}

class _PanelRenderFlow extends RenderFlow {
  _PanelRenderFlow({required super.delegate});

  // The paint transform also moves the hit targets used by screen readers.
  @override
  void markNeedsPaint() {
    super.markNeedsPaint();
    markNeedsSemanticsUpdate();
  }
}

class _PanelTransition extends FlowDelegate {
  _PanelTransition(this.animation, this.anchor) : super(repaint: animation);
  final Animation<double> animation;
  final Rect? anchor;
  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: math.max(0, constraints.maxHeight - 8),
      );
  @override
  void paintChildren(covariant _PanelRenderFlow context) {
    final size = context.getChildSize(0)!;
    if (size.isEmpty) return;
    final end = Alignment.bottomCenter.inscribe(
      size,
      Offset.zero & context.size,
    );
    var rect = end;
    if (anchor case final origin? when animation.value < 1) {
      // The card uses screen coordinates. The flow starts inside the safe
      // area of the display pane selected by the dialog's anchor point.
      final start = context.globalToLocal(origin.topLeft) & origin.size;
      rect = Rect.lerp(
        start,
        end,
        Curves.easeOutCubic.transform(animation.value),
      )!;
    }
    context.paintChild(
      0,
      opacity: anchor == null
          ? 1
          : const Interval(0, .3).transform(animation.value),
      transform: Matrix4.translationValues(rect.left, rect.top, 0)
        ..scaleByDouble(
          rect.width / size.width,
          rect.height / size.height,
          1,
          1,
        ),
    );
  }

  @override
  bool shouldRelayout(_PanelTransition old) => false;
  @override
  bool shouldRepaint(_PanelTransition old) =>
      old.anchor != anchor || old.animation != animation;
}

class _UpdatePanel extends StatelessWidget {
  const _UpdatePanel({required this.whatsNew});
  final bool whatsNew;
  @override
  Widget build(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) == false) {
      return const SizedBox.shrink();
    }
    if (!whatsNew && !context.select((UpdateProvider u) => u.release != null)) {
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted &&
            route?.isCurrent == true &&
            context.read<UpdateProvider>().release == null) {
          Navigator.of(context).pop();
        }
      });
      return const SizedBox.shrink();
    }
    return Material(
      color: updatePanelSurface(context),
      borderRadius: updateSheetRadius,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(top: false, child: UpdateDetailBody(whatsNew: whatsNew)),
    );
  }
}
