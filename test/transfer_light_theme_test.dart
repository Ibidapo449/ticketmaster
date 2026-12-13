import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketmaster/screens/my_tickets.dart';
import 'package:ticketmaster/theme/input_theme.dart';
import 'package:ticketmaster/theme/transfer_light_theme.dart';

void main() {
  testWidgets('transfer recipient input stays readable inside the dark app',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark().copyWith(
        inputDecorationTheme: darkInputDecorationTheme,
        textSelectionTheme: darkTextSelectionTheme,
      ),
      home: TransferLightTheme(
        child: Scaffold(body: Builder(builder: (context) {
          return transferTicketContainer(context,
              text: 'First Name', height: 48);
        })),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'Alex');
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    final decoration =
        tester.widget<InputDecorator>(find.byType(InputDecorator)).decoration;
    expect(editable.style.color, const Color(0xff171717));
    expect(editable.cursorColor, const Color(0xff0361cb));
    expect(decoration.fillColor, Colors.white);
    expect(decoration.hintStyle?.color, Colors.black54);
    expect(Theme.of(tester.element(find.byType(TextField))).brightness,
        Brightness.light);
    expect(tester.takeException(), isNull);
  });
}
