import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketmaster/screens/widgets/my_event_card.dart';

void main() {
  test('countdown supports stored date formats and calendar-day boundaries',
      () {
    final now = DateTime(2026, 9, 12, 23, 50);
    expect(nextEventLabel('FRI • SEP 18, 2026', now: now), '6 days');
    expect(nextEventLabel('18-09-2026', now: now), '6 days');
    expect(nextEventLabel('2026-09-13', now: now), '1 day');
    expect(nextEventLabel('2026-09-12', now: now), 'Today');
    expect(nextEventLabel('2026-09-11', now: now), 'Event ended');
    expect(nextEventLabel('TBA', now: now), 'Date to be confirmed');
    expect(ticketEventDate('31-02-2026'), isNull);
  });

  testWidgets('featured card opens tickets and fits a narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var opened = false;
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
            body: SingleChildScrollView(
                child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: MyEventCard(
                        featured: true,
                        data: const {
                          'artistName': 'USF Symphony Orchestra',
                          'date': 'FRI • SEP 18, 2026',
                          'time': '7:30 PM',
                          'location':
                              'Peter and Cynthia Zinober Concert Hall - Tampa, FL'
                        },
                        onViewTickets: () => opened = true))))));
    expect(find.text('USF SYMPHONY ORCHESTRA'), findsOneWidget);
    expect(find.text('View Tickets'), findsOneWidget);
    await tester.tap(find.text('View Tickets'));
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });
}
