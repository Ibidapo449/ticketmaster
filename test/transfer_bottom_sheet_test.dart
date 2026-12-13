import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketmaster/model/EventInfo.dart';
import 'package:ticketmaster/screens/widgets/transerButtomSheet.dart';

const event = EventInfo(
    artistName: 'Orchestra',
    eventName: '',
    section: 'GENADM',
    row: 'GA',
    seat: '',
    date: '',
    location: '',
    time: '',
    imageUrl: '',
    ticketType: '',
    level: '',
    ticketCount: 2);

void main() {
  testWidgets(
      'transfer steps preserve selection, validate input and support keyboard',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    int submissions = 0;
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: Builder(
              builder: (context) => TextButton(
                  onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => TransferBottomSheet(
                            event: event,
                            onTransferSubmitted: () async {
                              submissions++;
                            }),
                      ),
                  child: const Text('Open'))),
        )));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('SELECT TICKETS TO TRANSFER'), findsOneWidget);
    expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'TRANSFER TO'))
            .onPressed,
        isNull);
    for (int i = 0; i < 2; i++) {
      await tester.tap(find.byKey(ValueKey('transfer-ticket-$i')));
      await tester.pump();
    }
    expect(find.text('2 Selected'), findsOneWidget);
    await tester.tap(find.text('TRANSFER TO'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Select From Contacts'), findsOneWidget);
    await tester.tap(find.text('Manually Enter A Recipient'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('2 Tickets Selected'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.enterText(find.byType(TextField).at(0), 'Alex');
    await tester.enterText(find.byType(TextField).at(1), 'Smith');
    await tester.enterText(find.byType(TextField).at(2), 'alex@example.com');
    await tester.pump();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull);
    expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .style
            .color,
        const Color(0xff171717));
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manually Enter A Recipient'));
    await tester.pumpAndSettle();
    expect(find.text('alex@example.com'), findsOneWidget);
    await tester.ensureVisible(find.text('Use Mobile Number Instead'));
    await tester.tap(find.text('Use Mobile Number Instead'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    await tester.enterText(find.byType(TextField).at(2), '5551234567');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(find.text('Transfer 2 Tickets').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer 2 Tickets'));
    await tester.pump(const Duration(seconds: 4));
    expect(submissions, 1);
    expect(tester.takeException(), isNull);
  });
}
