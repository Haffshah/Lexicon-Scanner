/// Global mutable state accessible across the app without BuildContext.
/// Keep this file lean — prefer scoped state (providers/controllers) where possible.
library;

import 'package:flutter/material.dart';

/// Global navigator key — use for navigation from non-widget contexts.
final GlobalKey<NavigatorState> globalNavigatorKey = GlobalKey<NavigatorState>();

/// Global scaffold messenger key — use to show SnackBars from controllers.
final GlobalKey<ScaffoldMessengerState> globalMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Whether the app is running in dark mode.
bool isAppDarkMode = true;
