import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/model/EventInfo.dart';
import 'package:ticketmaster/screens/ticket_details_screen.dart';

void main() {
  testWidgets(
      'dark ticket viewer opens notes and switches information sections',
      (tester) async {
    SharedPreferences.setMockInitialValues({'saved_text1': 'Alex Example'});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final event = EventInfo(
        artistName: 'Test Orchestra',
        eventName: '',
        section: 'GENADM',
        row: 'GA',
        seat: '',
        date: 'SEP 18, 2026',
        location: 'Concert Hall',
        time: '7:30 PM',
        imageUrl: '',
        ticketType: 'Complimentary',
        level: 'General Admission',
        ticketCount: 2);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: TicketDetails(event: event)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        const Color(0xff111111));
    await tester.tap(find.text('Ticket Info'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ticket Information'), findsOneWidget);
    expect(find.text('OFFERING_DELIVERY'), findsOneWidget);
    expect(find.text('Reference Number'), findsOneWidget);
    expect(find.text('Alex Example'), findsOneWidget);
    expect(find.text('Order Number'), findsNothing);
    await tester.tap(find.text('IMPORTANT NOTES').hitTestable());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Reference Number'), findsNothing);
    await tester.tap(find.text('ORDER DETAILS').hitTestable());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Order Number'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
