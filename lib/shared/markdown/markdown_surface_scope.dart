import 'package:flutter/widgets.dart';

enum MarkdownSurfaceKind { frosted, solid, tinted }

/// Describes the existing message surface without adding a render object.
class MarkdownSurfaceScope extends InheritedWidget {
  const MarkdownSurfaceScope({
    super.key,
    required this.kind,
    this.backgroundColor,
    this.hasCustomBackground = false,
    this.isDefaultTint = false,
    required super.child,
  }) : assert(!hasCustomBackground || backgroundColor != null);
  final MarkdownSurfaceKind kind;

  /// The tint painted behind the Markdown, including bubble opacity.
  final Color? backgroundColor;
  final bool hasCustomBackground;

  /// The built-in tinted card whose backdrop can be composited over the scaffold.
  final bool isDefaultTint;

  static MarkdownSurfaceScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MarkdownSurfaceScope>();

  @override
  bool updateShouldNotify(MarkdownSurfaceScope oldWidget) =>
      kind != oldWidget.kind ||
      backgroundColor != oldWidget.backgroundColor ||
      hasCustomBackground != oldWidget.hasCustomBackground ||
      isDefaultTint != oldWidget.isDefaultTint;
}
