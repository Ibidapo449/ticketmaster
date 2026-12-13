import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/screens/widgets/event_heading_visibility.dart';
import 'package:ticketmaster/screens/widgets/my_event_card.dart';

void main() {
  testWidgets('double tap switches to compact event and persists both layouts',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    int opened = 0;
    const data = {
      'artistName': 'Orchestra',
      'date': 'NOV 17, 2026',
      'location': 'Concert Hall'
    };
    Widget page() => MaterialApp(
            home: Scaffold(
                body: SingleChildScrollView(
          child: EventHeadingVisibility(
            child: Column(children: [
              const Row(children: [
                Text('Enjoy Your Event'),
                Icon(Icons.event_available_outlined)
              ]),
              MyEventCard(
                  data: data, featured: true, onViewTickets: () => opened++),
            ]),
            compactChild:
                MyEventCard(data: data, onViewTickets: () => opened++),
          ),
        )));
    Future<void> doubleTap(Finder finder) async {
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    await doubleTap(find.text('Enjoy Your Event'));
    expect(find.text('Enjoy Your Event'), findsNothing);
    expect(find.byIcon(Icons.event_available_outlined), findsNothing);
    expect(find.text('View Tickets'), findsNothing);
    expect(find.text('ORCHESTRA'), findsOneWidget);
    expect(
        tester.widget<MyEventCard>(find.byType(MyEventCard)).featured, false);
    expect(
        (await SharedPreferences.getInstance())
            .getBool('my_events.heading_hidden'),
        true);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('Enjoy Your Event'), findsNothing);
    await doubleTap(find.text('ORCHESTRA'));
    expect(opened, 0);
    expect(find.text('Enjoy Your Event'), findsOneWidget);
    expect(find.byIcon(Icons.event_available_outlined), findsOneWidget);
    expect(find.text('View Tickets'), findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getBool('my_events.heading_hidden'),
        false);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('Enjoy Your Event'), findsOneWidget);
    await tester.tap(find.text('ORCHESTRA'));
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });
}
