import 'package:flutter/material.dart';

/// Extension methods on [BuildContext].
extension ContextExtension on BuildContext {
  // ─── Media Query ──────────────────────────────────────────────────────────────
  double get screenWidth  => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  double get statusBarHeight => MediaQuery.paddingOf(this).top;
  double get bottomPadding   => MediaQuery.paddingOf(this).bottom;
  double get keyboardHeight  => MediaQuery.viewInsetsOf(this).bottom;

  bool get isKeyboardOpen => keyboardHeight > 0;

  // ─── Theme ────────────────────────────────────────────────────────────────────
  ThemeData get theme            => Theme.of(this);
  ColorScheme get colorScheme    => Theme.of(this).colorScheme;
  TextTheme get textTheme        => Theme.of(this).textTheme;
  bool get isDarkMode            => Theme.of(this).brightness == Brightness.dark;

  // ─── Navigation ───────────────────────────────────────────────────────────────
  NavigatorState get navigator   => Navigator.of(this);
  void pop<T>([T? result])       => Navigator.of(this).pop(result);

  Future<T?> push<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));

  Future<T?> pushReplacement<T>(Widget page) =>
      Navigator.of(this).pushReplacement<T, void>(
        MaterialPageRoute(builder: (_) => page),
      );

  Future<T?> pushAndRemoveAll<T>(Widget page) =>
      Navigator.of(this).pushAndRemoveUntil<T>(
        MaterialPageRoute(builder: (_) => page),
        (_) => false,
      );

  // ─── SnackBar ─────────────────────────────────────────────────────────────────
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
        ),
      );
  }

  // ─── Hide Keyboard ────────────────────────────────────────────────────────────
  void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
}
