import 'package:flutter/widgets.dart';
import 'breakpoints.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.tablet;
}
