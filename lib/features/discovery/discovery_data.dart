import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/event_services.dart';

class EventCity {
  final String name, state, country;
  const EventCity(this.name, this.state, this.country);
  String get label => '$name, $state, $country';
  String get flag => country
      .toUpperCase()
      .runes
      .map((c) => String.fromCharCode(c + 127397))
      .join();
  Map<String, dynamic> toJson() =>
      {'name': name, 'state': state, 'country': country};
  factory EventCity.fromJson(Map<String, dynamic> json) => EventCity(
      json['name'] as String,
      json['state'] as String,
      json['country'] as String);
  static const popular = [
    EventCity('New York', 'New York', 'US'),
    EventCity('Los Angeles', 'California', 'US'),
    EventCity('Chicago', 'Illinois', 'US'),
    EventCity('Toronto', 'Ontario', 'CA'),
    EventCity('London', 'England', 'GB'),
    EventCity('Atlanta', 'Georgia', 'US'),
    EventCity('Houston', 'Texas', 'US'),
    EventCity('Miami', 'Florida', 'US')
  ];
}

class DiscoveryEvent {
  final Map<String, dynamic> data;
  DiscoveryEvent(this.data);
  String get id => data['id'] as String? ?? '';
  String get name => data['name'] as String? ?? 'Event';
  Map<String, dynamic> get venue =>
      ((data['_embedded']?['venues'] as List?)?.firstOrNull
          as Map<String, dynamic>?) ??
      {};
  Map<String, dynamic> get attraction =>
      ((data['_embedded']?['attractions'] as List?)?.firstOrNull
          as Map<String, dynamic>?) ??
      {};
  String get performer => attraction['name'] as String? ?? name;
  String get performerId => attraction['id'] as String? ?? id;
  String get place => [
        venue['city']?['name'],
        venue['country']?['countryCode'],
        venue['name']
      ].whereType<String>().join(' • ');
  String get genre =>
      (data['classifications'] as List?)?.firstOrNull?['genre']?['name']
          as String? ??
      'Live event';
  DateTime? get date =>
      DateTime.tryParse(data['dates']?['start']?['localDate'] as String? ?? '');
  String get time {
    final start = data['dates']?['start'];
    if (start?['timeTBA'] == true || start?['noSpecificTime'] == true) {
      return 'Time TBA';
    }
    final value = start?['localTime'] as String?;
    if (value == null) return 'Time TBA';
    final parts = value.split(':');
    final hour = int.tryParse(parts.first) ?? 0;
    return '${hour % 12 == 0 ? 12 : hour % 12}:${parts.length > 1 ? parts[1] : '00'}${hour >= 12 ? 'PM' : 'AM'}';
  }

  String get image {
    final images = (data['images'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    images.sort((a, b) =>
        ((b['width'] as num?) ?? 0).compareTo((a['width'] as num?) ?? 0));
    return (images.where((i) => i['ratio'] == '16_9').firstOrNull ??
            images.firstOrNull)?['url'] as String? ??
        '';
  }
}

class DiscoveryService {
  final http.Client client;
  DiscoveryService({http.Client? client}) : client = client ?? http.Client();
  Future<List<Map<String, dynamic>>> _get(
      String resource, Map<String, String> query) async {
    final response = await client
        .get(Uri.https('app.ticketmaster.com', '/discovery/v2/$resource.json',
            {'apikey': EventService.apiKey, ...query}))
        .timeout(const Duration(seconds: 18));
    if (response.statusCode != 200) {
      throw Exception('Ticketmaster is unavailable (${response.statusCode}).');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return (json['_embedded']?[resource] as List? ?? [])
        .cast<Map<String, dynamic>>();
  }

  Future<List<DiscoveryEvent>> events(
      {EventCity? city,
      String country = 'US',
      String keyword = '',
      int size = 30,
      bool soon = false}) async {
    final now = DateTime.now().toUtc();
    String stamp(DateTime value) =>
        '${value.toIso8601String().split('.').first}Z';
    final rows = await _get('events', {
      'countryCode': city?.country ?? country,
      if (city != null) 'city': city.name,
      if (keyword.isNotEmpty) 'keyword': keyword,
      'size': size.toString(),
      'sort': soon ? 'date,asc' : 'relevance,desc',
      'startDateTime': stamp(now),
      if (soon) 'endDateTime': stamp(now.add(const Duration(days: 7))),
    });
    return rows.map(DiscoveryEvent.new).toList();
  }

  Future<List<EventCity>> cities(String query) async {
    final rows = await _get('venues', {'city': query, 'size': '100'});
    final cities = <String, EventCity>{};
    for (final row in rows) {
      final name = row['city']?['name'] as String?;
      final country = row['country']?['countryCode'] as String?;
      if (name == null || country == null) continue;
      final city =
          EventCity(name, row['state']?['name'] as String? ?? '', country);
      cities[city.label] = city;
    }
    return cities.values.toList();
  }

  void dispose() => client.close();
}

class DiscoveryController extends ChangeNotifier {
  final DiscoveryService service;
  DiscoveryController({DiscoveryService? service})
      : service = service ?? DiscoveryService();
  EventCity city = EventCity.popular[0];
  List<EventCity> recent = [];
  List<DiscoveryEvent> featured = [],
      trending = [],
      lastMinute = [],
      saved = [],
      favorites = [];
  bool loading = true, locationSelected = false;
  String? error;
  int _generation = 0;
  bool _disposed = false;
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    try {
      final location = prefs.getString('discovery.city');
      if (location != null) {
        city = EventCity.fromJson(jsonDecode(location));
        locationSelected = true;
      }
      recent = (prefs.getStringList('discovery.recent') ?? [])
          .map((s) => EventCity.fromJson(jsonDecode(s)))
          .toList();
      favorites = (prefs.getStringList('discovery.favorites') ?? [])
          .map((s) => DiscoveryEvent(jsonDecode(s)))
          .toList();
      saved = (prefs.getStringList('discovery.saved') ?? [])
          .map((s) => DiscoveryEvent(jsonDecode(s)))
          .toList();
    } catch (_) {/* Ignore outdated local cache. */}
    await refresh();
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await Future.wait([
        service.events(city: city),
        service.events(country: city.country, size: 100),
        service.events(city: city, soon: true)
      ]);
      if (_disposed || generation != _generation) return;
      featured = result[0];
      lastMinute = result[2];
      final seen = <String>{};
      trending =
          result[1].where((e) => seen.add(e.performerId)).take(18).toList();
    } catch (_) {
      if (_disposed || generation != _generation) return;
      error = 'We couldn’t load events. Check your connection and try again.';
    }
    if (_disposed || generation != _generation) return;
    loading = false;
    notifyListeners();
  }

  Future<void> selectCity(EventCity value) async {
    city = value;
    locationSelected = true;
    recent = [value, ...recent.where((c) => c.label != value.label)]
        .take(5)
        .toList();
    final refreshFuture = refresh();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('discovery.city', jsonEncode(value.toJson()));
    await prefs.setStringList(
        'discovery.recent', recent.map((c) => jsonEncode(c.toJson())).toList());
    await refreshFuture;
  }

  bool isSaved(DiscoveryEvent event) => saved.any((e) => e.id == event.id);
  Future<void> toggleSaved(DiscoveryEvent event) async {
    if (isSaved(event)) {
      saved.removeWhere((e) => e.id == event.id);
    } else {
      saved.add(event);
    }
    final snapshot = saved.map((e) => jsonEncode(e.data)).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('discovery.saved', snapshot);
  }

  bool isFavorite(DiscoveryEvent event) =>
      favorites.any((e) => e.performerId == event.performerId);

  Future<void> toggleFavorite(DiscoveryEvent event) async {
    if (isFavorite(event)) {
      favorites.removeWhere((e) => e.performerId == event.performerId);
    } else {
      favorites.add(event);
    }
    final snapshot = favorites.map((e) => jsonEncode(e.data)).toList();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('discovery.favorites', snapshot);
  }

  @override
  void dispose() {
    _disposed = true;
    service.dispose();
    super.dispose();
  }
}
