import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketmaster/theme/input_theme.dart';

void main() {
  testWidgets('inputs retain dark contrast inside a light legacy panel',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark().copyWith(
        inputDecorationTheme: darkInputDecorationTheme,
        textSelectionTheme: darkTextSelectionTheme,
        textTheme: ThemeData.dark()
            .textTheme
            .copyWith(bodyLarge: const TextStyle(color: Colors.white)),
      ),
      home: const Scaffold(
          body: ColoredBox(
              color: Colors.white,
              child: TextField(
                  decoration: InputDecoration(
                      labelText: 'Email', hintText: 'Enter email')))),
    ));
    await tester.enterText(find.byType(TextField), 'example@test.com');
    final decorator =
        tester.widget<InputDecorator>(find.byType(InputDecorator));
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(decorator.decoration.filled, isTrue);
    expect(decorator.decoration.fillColor, const Color(0xff111111));
    expect(decorator.decoration.hintStyle?.color, const Color(0xffaaaaaa));
    expect(editable.style.color, Colors.white);
    expect(editable.cursorColor, const Color(0xff00e5df));
    expect(tester.takeException(), isNull);
  });
}
