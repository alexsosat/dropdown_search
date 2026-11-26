import 'package:material_ui/material_ui.dart';

class BottomSheetProps {
  final ShapeBorder? shape;
  final BoxConstraints? constraints;
  final Color? backgroundColor;
  final Clip clipBehavior;
  final AnimationController? transitionAnimationController;
  final bool enableDrag;
  final double? elevation;
  final bool? showDragHandle;
  final AnimationStyle? sheetAnimationStyle;

  const BottomSheetProps({
    this.elevation,
    this.shape,
    this.backgroundColor,
    this.transitionAnimationController,
    this.enableDrag = true,
    this.clipBehavior = Clip.none,
    this.constraints,
    this.showDragHandle,
    this.sheetAnimationStyle,
  });
}
