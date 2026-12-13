import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/features/discovery/discovery_data.dart';
import 'package:ticketmaster/features/discovery/discovery_page.dart';
import 'widget_test.dart' as fixtures;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('watchlist switches tabs and preserves separate favorites',
      (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = DiscoveryController(service: fixtures.fakeService());
    await controller.initialize();
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(), home: WatchlistPage(controller: controller)));
    expect(find.text('No Events Added'), findsOneWidget);
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('No Favorites Added'), findsOneWidget);
    await controller.toggleFavorite(controller.featured.first);
    await tester.pumpAndSettle();
    expect(find.text('Artist 0'), findsOneWidget);
    expect(controller.saved, isEmpty);
    final restored = DiscoveryController(service: fixtures.fakeService());
    await restored.initialize();
    expect(restored.favorites.single.performerId,
        controller.favorites.single.performerId);
    await tester.tap(find.byTooltip('Remove favorite'));
    await tester.pumpAndSettle();
    expect(find.text('No Favorites Added'), findsOneWidget);
    await tester.tap(find.text('Enable Push Notifications'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Push notifications aren’t available'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    restored.dispose();
  });
}
