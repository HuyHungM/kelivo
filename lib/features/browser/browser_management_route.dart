import 'package:flutter/material.dart';

PageRoute<T> browserManagementRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => BrowserManagementRoute<T>(builder: builder);

/// Keep the Android foreground transition, but do not scale the native WebView
/// and its backdrop filters behind it on every transition frame.
class BrowserManagementRoute<T> extends MaterialPageRoute<T> {
  BrowserManagementRoute({required super.builder, super.settings});

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;
}
