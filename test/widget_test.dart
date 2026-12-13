import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/features/discovery/discovery_data.dart';
import 'package:ticketmaster/features/discovery/discovery_page.dart';

Map<String, dynamic> eventJson(String id) => {
      'id': id,
      'name': 'Artist $id — Live',
      'images': [],
      'dates': {
        'start': {'localDate': '2026-10-31', 'localTime': '20:00:00'}
      },
      '_embedded': {
        'attractions': [
          {'id': 'artist-$id', 'name': 'Artist $id'}
        ],
        'venues': [
          {
            'name': 'United Center',
            'city': {'name': 'Chicago'},
            'country': {'countryCode': 'US'}
          }
        ]
      },
      'classifications': [
        {
          'genre': {'name': 'Hip-Hop/Rap'}
        }
      ],
    };

Widget host(Widget child) => MaterialApp(
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: homeBackground),
    home: child);
DiscoveryService fakeService() => DiscoveryService(
    client: MockClient((_) async => http.Response(
        jsonEncode({
          '_embedded': {'events': List.generate(9, (i) => eventJson('$i'))}
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'})));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('requests encode location, keywords and the last-minute date window',
      () async {
    final calls = <Uri>[];
    final service = DiscoveryService(client: MockClient((request) async {
      calls.add(request.url);
      return http.Response('{}', 200);
    }));
    expect(
        await service.events(
            city: const EventCity('New York', 'New York', 'US'),
            keyword: 'R&B + live',
            soon: true),
        isEmpty);
    expect(calls.single.queryParameters['keyword'], 'R&B + live');
    expect(calls.single.queryParameters['city'], 'New York');
    expect(calls.single.queryParameters['sort'], 'date,asc');
    final start =
        DateTime.parse(calls.single.queryParameters['startDateTime']!);
    final end = DateTime.parse(calls.single.queryParameters['endDateTime']!);
    expect(end.difference(start).inDays, 7);
    service.dispose();
  });

  test('handles sparse events and preserves watchlist and selected city',
      () async {
    expect(DiscoveryEvent({}).date, isNull);
    expect(DiscoveryEvent({}).image, '');
    expect(DiscoveryEvent({}).time, 'Time TBA');
    final controller = DiscoveryController(service: fakeService());
    await controller.initialize();
    await controller.toggleSaved(controller.featured.first);
    await controller.selectCity(EventCity.popular[2]);
    final restored = DiscoveryController(service: fakeService());
    await restored.initialize();
    expect(restored.city.name, 'Chicago');
    expect(restored.saved.single.id, '0');
    expect(restored.recent.single.name, 'Chicago');
    controller.dispose();
    restored.dispose();
  });

  testWidgets('home renders, opens location and persists a watchlist selection',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = DiscoveryController(service: fakeService());
    await controller.initialize();
    await tester.pumpWidget(host(DiscoveryPage(controller: controller)));
    expect(find.text('For You'), findsOneWidget);
    expect(find.text('Trending In The United States'), findsOneWidget);
    expect(find.text('Last Minute'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Add to Watchlist').first);
    await tester.pump();
    expect(controller.saved, hasLength(1));
    await tester.tap(find.text('Find Events Near You'));
    await tester.pumpAndSettle();
    expect(find.text('Change Location'), findsOneWidget);
    await tester.tap(find.text('Chicago'));
    await tester.pumpAndSettle();
    expect(controller.city.name, 'Chicago');
    expect(find.text('Find Events Near You'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('home shows a retry state when Ticketmaster fails',
      (tester) async {
    final controller = DiscoveryController(
        service: DiscoveryService(
            client: MockClient((_) async => http.Response('{}', 429))));
    await controller.initialize();
    await tester.pumpWidget(host(DiscoveryPage(controller: controller)));
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('couldn’t load events'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('home fits a narrow screen with larger text', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = DiscoveryController(service: fakeService());
    await controller.initialize();
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: MediaQuery(
            data: const MediaQueryData(
                size: Size(320, 740), textScaler: TextScaler.linear(1.4)),
            child: DiscoveryPage(controller: controller))));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
