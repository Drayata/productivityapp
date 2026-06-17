import 'package:flutter/material.dart';

/// Extension methods on [BuildContext] for convenient access to theme data.
extension ContextExtensions on BuildContext {
  /// Access the current [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// Access the current [ColorScheme].
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Access the current [TextTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Whether the current theme is dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Access [MediaQueryData].
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Screen width.
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height.
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Bottom padding (safe area).
  double get bottomPadding => MediaQuery.of(this).padding.bottom;

  /// Top padding (status bar).
  double get topPadding => MediaQuery.of(this).padding.top;

  /// Show a [SnackBar] with a message.
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show a [SnackBar] with an undo action.
  void showUndoSnackBar(
    String message, {
    required VoidCallback onUndo,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: onUndo,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
