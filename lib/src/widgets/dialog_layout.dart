import "package:flutter/material.dart";

/// Maximum width of the compact (default) picker dialog.
const double kCompactDialogMaxWidth = 400;

/// Maximum height of the compact (default) picker dialog.
const double kCompactDialogMaxHeight = 500;

/// Whether [showDialog] should reserve safe-area padding for the given
/// [dialogSize].
///
/// When a custom [dialogSize] is requested we let the dialog reach the screen
/// edges (so full screen is possible), so the safe area is disabled. When no
/// size is provided the default (compact) behavior keeps the safe area.
bool useSafeAreaForDialog(Size? dialogSize) => dialogSize == null;

/// Wraps the picker [child] with the layout matching the requested
/// [dialogSize].
///
/// * When [dialogSize] is null the dialog keeps its compact, centered layout
///   capped at [kCompactDialogMaxWidth] x [kCompactDialogMaxHeight]. This is
///   the default/web behavior and must not change.
/// * When a [dialogSize] is provided the dialog is allowed to grow up to that
///   size. The fixed cap and the default [Dialog] insets are removed so the
///   requested size is honored, up to full screen on mobile. When the size
///   covers the whole screen a [Dialog.fullscreen] is used for a true
///   edge-to-edge render.
Widget buildPickerDialog({
  required BuildContext context,
  required Size? dialogSize,
  required Widget child,
}) {
  if (dialogSize == null) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(
          maxHeight: kCompactDialogMaxHeight,
          maxWidth: kCompactDialogMaxWidth,
        ),
        child: Dialog(child: child),
      ),
    );
  }

  final Size screenSize = MediaQuery.sizeOf(context);
  final bool coversScreen = dialogSize.width >= screenSize.width &&
      dialogSize.height >= screenSize.height;

  if (coversScreen) {
    return Dialog.fullscreen(
        child: Padding(
      padding: EdgeInsetsGeometry.only(top: 20, bottom: 40),
      child: child,
    ));
  }

  return Dialog(
    insetPadding: EdgeInsets.zero,
    child: child,
  );
}
