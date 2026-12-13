import 'package:flutter/material.dart';

/// The transfer flow intentionally remains light inside the dark app.
class TransferLightTheme extends StatelessWidget {
  final Widget child;
  const TransferLightTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Theme(
        data: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff0361cb), brightness: Brightness.light),
          textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Color(0xff171717)),
              bodyMedium: TextStyle(color: Color(0xff171717))),
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            hintStyle: TextStyle(color: Color(0xff666666)),
            labelStyle: TextStyle(color: Color(0xff444444)),
            border: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xff999999))),
          ),
          textSelectionTheme: const TextSelectionThemeData(
              cursorColor: Color(0xff0361cb),
              selectionColor: Color(0x440361cb),
              selectionHandleColor: Color(0xff0361cb)),
          bottomSheetTheme:
              const BottomSheetThemeData(backgroundColor: Colors.white),
        ),
        child: child,
      );
}
