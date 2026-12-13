import 'package:flutter/material.dart';

/// Opaque input surfaces remain readable even inside legacy light panels.
const darkInputDecorationTheme = InputDecorationTheme(
  filled: true,
  fillColor: Color(0xff111111),
  hintStyle: TextStyle(color: Color(0xffaaaaaa)),
  labelStyle: TextStyle(color: Color(0xffcccccc)),
  floatingLabelStyle: TextStyle(color: Color(0xff00e5df)),
  helperStyle: TextStyle(color: Color(0xffbbbbbb)),
  errorStyle: TextStyle(color: Color(0xffff9b9b)),
  prefixIconColor: Color(0xffcccccc),
  suffixIconColor: Color(0xffcccccc),
  border: OutlineInputBorder(borderSide: BorderSide(color: Color(0xff555555))),
  enabledBorder:
      OutlineInputBorder(borderSide: BorderSide(color: Color(0xff555555))),
  focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xff00e5df), width: 2)),
  errorBorder:
      OutlineInputBorder(borderSide: BorderSide(color: Color(0xffff9b9b))),
  focusedErrorBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xffff9b9b), width: 2)),
);

const darkTextSelectionTheme = TextSelectionThemeData(
  cursorColor: Color(0xff00e5df),
  selectionColor: Color(0x6600e5df),
  selectionHandleColor: Color(0xff00e5df),
);
