import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/screens/event_detaila_screen_with_tabbar.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('dark ticket details render and retain tabs after collapsing',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: const EventDetailaScreenWithTabbar(
            artistName: 'USF Symphony Orchestra',
            eventName: '',
            section: 'GENADM',
            row: 'GA',
            seat: '',
            date: 'FRI • SEP 18, 2026',
            location: 'Peter and Cynthia Zinober Concert Hall - Tampa, FL',
            address: '',
            time: '7:30 PM',
            image: '',
            ticketType: 'Custom Complimentary',
            level: '',
            number_of_ticket: 2)));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('View Tickets'), findsOneWidget);
    expect(find.text('Custom Complimentary'), findsNWidgets(2));
    expect(find.text('GENERAL ADMISSION'), findsNWidgets(2));
    expect(find.text('Upgrade'), findsOneWidget);
    for (final label in ['Upgrade', 'Sell']) {
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 350));
    }
    final prefs = await SharedPreferences.getInstance();
    final actionKeys = prefs
        .getKeys()
        .where((key) => key.startsWith('event_tabbar_sell_active'))
        .toList();
    expect(actionKeys, hasLength(2));
    expect(actionKeys.every((key) => prefs.getBool(key) == false), isTrue);
    // Inactive controls still accept a double-tap to reactivate.
    await tester.tap(find.text('Upgrade'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.text('Upgrade'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(
        prefs
            .getBool(actionKeys.singleWhere((key) => key.endsWith('_upgrade'))),
        isTrue);

    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
        const Color(0xff111111));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Tickets').hitTestable(), findsOneWidget);
    expect(find.text('MORE OPTIONS'), findsOneWidget);
    await tester.tap(find.text('Extras'));
    await tester.pumpAndSettle();
    expect(find.text('No extras available for this event.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
