import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/screens/account.dart';

void main() {
  testWidgets('account shows saved profile and persists edits and preferences',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'saved_text1': 'Gracey Lovgren', 'saved_text': 'gracey@example.com'});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
        MaterialApp(theme: ThemeData.dark(), home: const Account()));
    await tester.pumpAndSettle();
    expect(find.text('GL'), findsOneWidget);
    expect(find.text('Gracey Lovgren'), findsOneWidget);
    expect(find.text('Personalization'), findsOneWidget);
    await tester.tap(find.byType(CupertinoSwitch).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getBool('account.locationContent'),
        true);
    await tester.ensureVisible(find.text('Edit Details'));
    await tester.tap(find.text('Edit Details'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Alex Smith');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    expect((await SharedPreferences.getInstance()).getString('saved_text1'),
        'Alex Smith');
    await tester.scrollUntilVisible(find.text('Sign Out'), 250);
    expect(find.text('Sign Out').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
