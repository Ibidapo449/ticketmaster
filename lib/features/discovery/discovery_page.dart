import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'discovery_data.dart';

const homeBackground = Color(0xff111111);
const homeSurface = Color(0xff242224);
const homeMint = Color(0xff00e5df);
const homeBlue = Color(0xff0054ed);
const homeMuted = Color(0xffaaaaad);

class SearchGlyph extends StatelessWidget {
  final double size;
  const SearchGlyph({super.key, required this.size});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/images/search1.svg',
        width: size,
        height: size,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        excludeFromSemantics: true,
      );
}

const _months = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC'
];
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday'
];

class DiscoveryPage extends StatelessWidget {
  final DiscoveryController controller;
  const DiscoveryPage({super.key, required this.controller});
  void _location(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: homeSurface,
      useSafeArea: true,
      builder: (_) => LocationSheet(controller: controller));
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (context, _) => Scaffold(
          backgroundColor: homeBackground,
          body: SafeArea(
              bottom: false,
              child: Stack(children: [
                RefreshIndicator(
                    onRefresh: controller.refresh,
                    color: homeMint,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 12, bottom: 112),
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: InkWell(
                              onTap: () => _location(context),
                              child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(children: [
                                    const Icon(Icons.location_on,
                                        color: homeMint, size: 19),
                                    const SizedBox(width: 9),
                                    Flexible(
                                        child: Text(controller.city.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700))),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.chevron_right, size: 21),
                                  ])),
                            )),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(40),
                              onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                      builder: (_) => EventSearchPage(
                                          controller: controller))),
                              child: Container(
                                  height: 54,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: homeSurface,
                                      borderRadius: BorderRadius.circular(40)),
                                  child: const Row(children: [
                                    CircleAvatar(
                                        radius: 19,
                                        backgroundColor: homeBlue,
                                        child: SearchGlyph(size: 24)),
                                    SizedBox(width: 12),
                                    RotatingSearchLabel(),
                                  ])),
                            )),
                        if (controller.loading)
                          const HomeSkeleton()
                        else if (controller.error != null)
                          Padding(
                              padding: const EdgeInsets.all(24),
                              child: StatusMessage(
                                  message: controller.error!,
                                  onRetry: controller.refresh))
                        else ...[
                          const SectionHeading('For You'),
                          EventCarousel(
                              events: controller.featured,
                              controller: controller),
                          SectionHeading(
                              'Trending In ${controller.city.country == 'US' ? 'The United States' : controller.city.country == 'CA' ? 'Canada' : controller.city.country == 'GB' ? 'The United Kingdom' : controller.city.country}',
                              onViewAll: () => _viewAll(context, 'Trending',
                                  controller.trending, controller)),
                          TrendingRows(controller: controller),
                          SectionHeading('Last Minute',
                              onViewAll: () => _viewAll(context, 'Last Minute',
                                  controller.lastMinute, controller)),
                          EventCarousel(
                              events: controller.lastMinute,
                              controller: controller,
                              emptyMessage:
                                  'No events in the next 7 days. Try another city.'),
                        ],
                      ],
                    )),
                Positioned(
                    left: 16,
                    right: 16,
                    bottom: 10,
                    child: Material(
                      color: homeSurface,
                      borderRadius: BorderRadius.circular(50),
                      elevation: 6,
                      child: InkWell(
                          borderRadius: BorderRadius.circular(50),
                          onTap: () => _location(context),
                          child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Row(children: [
                                CircleAvatar(
                                    backgroundColor: homeMint,
                                    radius: 23,
                                    child: Icon(Icons.location_on,
                                        color: Colors.black, size: 25)),
                                SizedBox(width: 10),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text('Find Events Near You',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13)),
                                      Text('Set your location',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 13)),
                                    ])),
                                Padding(
                                    padding: EdgeInsets.only(right: 14),
                                    child: Icon(Icons.arrow_forward,
                                        color: Colors.white)),
                              ]))),
                    )),
              ])),
        ),
      );
}

class RotatingSearchLabel extends StatefulWidget {
  const RotatingSearchLabel({super.key});
  @override
  State<RotatingSearchLabel> createState() => _RotatingSearchLabelState();
}

class _RotatingSearchLabelState extends State<RotatingSearchLabel> {
  int index = 0;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => index = (index + 1) % 3);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Flexible(
      child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text('Search for ${['Performers', 'Venues', 'Teams'][index]}',
              key: ValueKey(index),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14,
                  color: homeMuted,
                  fontWeight: FontWeight.w700))));
}

class SectionHeading extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  const SectionHeading(this.title, {super.key, this.onViewAll});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700))),
        if (onViewAll != null)
          TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(54, 32)),
              child: const Text('View All', style: TextStyle(fontSize: 12))),
      ]));
}

class EventPicture extends StatelessWidget {
  final DiscoveryEvent event;
  const EventPicture({super.key, required this.event});
  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
        color: homeSurface,
        child: Center(
            child:
                Icon(Icons.music_note_outlined, size: 36, color: homeMuted)));
    return event.image.isEmpty
        ? fallback
        : Image.network(event.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => fallback);
  }
}

class EventCarousel extends StatelessWidget {
  final List<DiscoveryEvent> events;
  final DiscoveryController controller;
  final String emptyMessage;
  const EventCarousel(
      {super.key,
      required this.events,
      required this.controller,
      this.emptyMessage = 'No events here yet. Try another city.'});
  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Padding(
          padding: const EdgeInsets.all(20),
          child: Text(emptyMessage, style: const TextStyle(color: homeMuted)));
    }
    final width = math.min(MediaQuery.sizeOf(context).width * .68, 360.0);
    final height = width * .56 +
        82 +
        math.max(0, MediaQuery.textScalerOf(context).scale(16) - 16) * 3;
    return SizedBox(
        height: height,
        child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, index) => SizedBox(
                width: width,
                child:
                    EventCard(event: events[index], controller: controller))));
  }
}

class EventCard extends StatelessWidget {
  final DiscoveryEvent event;
  final DiscoveryController controller;
  const EventCard({super.key, required this.event, required this.controller});
  @override
  Widget build(BuildContext context) => Material(
      color: homeSurface,
      child: InkWell(
          onTap: () => showEvent(context, event, controller),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Stack(fit: StackFit.expand, children: [
              EventPicture(event: event),
              Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                      color: homeSurface,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      child: Text(event.performer.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800))))
            ])),
            Padding(
                padding: const EdgeInsets.fromLTRB(9, 8, 2, 8),
                child: Row(children: [
                  SizedBox(
                      width: 38,
                      child: Column(children: [
                        Text(
                            event.date == null
                                ? 'DATE'
                                : _months[event.date!.month - 1],
                            style: const TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w700)),
                        Text(
                            event.date?.day.toString().padLeft(2, '0') ?? 'TBA',
                            style: const TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w800)),
                        Container(
                            width: 21,
                            height: 2,
                            color: const Color(0xffb69064))
                      ])),
                  const SizedBox(width: 7),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            event.date == null
                                ? 'Date to be announced'
                                : '${_weekdays[event.date!.weekday - 1]} • ${event.time}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xffd0ced1), fontSize: 12)),
                        const SizedBox(height: 5),
                        Row(children: [
                          const Icon(Icons.location_on,
                              color: homeMint, size: 13),
                          const SizedBox(width: 3),
                          Expanded(
                              child: Text(event.place,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)))
                        ]),
                      ])),
                  IconButton(
                      tooltip: 'Event details',
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints(minWidth: 30, minHeight: 40),
                      padding: EdgeInsets.zero,
                      onPressed: () => showEvent(context, event, controller),
                      icon: const Icon(Icons.more_vert, size: 21)),
                ])),
          ])));
}

class TrendingRows extends StatelessWidget {
  final DiscoveryController controller;
  const TrendingRows({super.key, required this.controller});
  @override
  Widget build(BuildContext context) {
    final events = controller.trending;
    if (events.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(20),
          child: Text('No trending events available.',
              style: TextStyle(color: homeMuted)));
    }
    final rowHeight =
        math.max(66.0, MediaQuery.textScalerOf(context).scale(16) * 3.3);
    return SizedBox(
        height: rowHeight * math.min(3, events.length),
        child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: (events.length / 3).ceil(),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, page) => SizedBox(
                width: math.min(MediaQuery.sizeOf(context).width * .86, 460),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = page * 3;
                          i < math.min(page * 3 + 3, events.length);
                          i++)
                        SizedBox(
                            height: rowHeight,
                            child: Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  Positioned.fill(
                                      left: 25,
                                      bottom: 7,
                                      child: InkWell(
                                          onTap: () => showEvent(
                                              context, events[i], controller),
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: const Color(
                                                          0xff292929))),
                                              child: Row(children: [
                                                SizedBox(
                                                    width: 76,
                                                    child: EventPicture(
                                                        event: events[i])),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                    child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                      Text(events[i].performer,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  fontSize:
                                                                      14)),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                          '♬ ${events[i].genre}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                  color:
                                                                      homeMuted,
                                                                  fontSize: 12))
                                                    ])),
                                                SaveButton(
                                                    event: events[i],
                                                    controller: controller),
                                              ])))),
                                  IgnorePointer(
                                      child: Text('${i + 1}'.padLeft(2, '0'),
                                          style: TextStyle(
                                              fontSize: 29,
                                              fontWeight: FontWeight.w800,
                                              foreground: Paint()
                                                ..style = PaintingStyle.stroke
                                                ..strokeWidth = 1
                                                ..color =
                                                    const Color(0xffe4e94d)))),
                                ])),
                    ]))));
  }
}

class SaveButton extends StatelessWidget {
  final DiscoveryEvent event;
  final DiscoveryController controller;
  const SaveButton({super.key, required this.event, required this.controller});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: controller,
      builder: (_, __) => IconButton(
          tooltip: controller.isSaved(event)
              ? 'Remove from Watchlist'
              : 'Add to Watchlist',
          onPressed: () => controller.toggleSaved(event),
          icon: Icon(
              controller.isSaved(event)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: controller.isSaved(event) ? homeMint : Colors.white,
              size: 23)));
}

void showEvent(BuildContext context, DiscoveryEvent event,
    DiscoveryController controller) {
  showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: homeSurface,
      showDragHandle: true,
      builder: (context) => SafeArea(
          child: SingleChildScrollView(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                            aspectRatio: 16 / 9,
                            child: EventPicture(event: event)),
                        const SizedBox(height: 20),
                        Row(children: [
                          Expanded(
                              child: Text(event.name,
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold))),
                          SaveButton(event: event, controller: controller)
                        ]),
                        const SizedBox(height: 12),
                        Text(event.date == null
                            ? 'Date to be announced'
                            : '${_months[event.date!.month - 1]} ${event.date!.day}, ${event.date!.year} • ${event.time}'),
                        const SizedBox(height: 12),
                        Text(event.place,
                            style: const TextStyle(color: homeMint)),
                        AnimatedBuilder(
                            animation: controller,
                            builder: (context, _) => TextButton.icon(
                                  onPressed: () =>
                                      controller.toggleFavorite(event),
                                  icon: Icon(
                                      controller.isFavorite(event)
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: watchlistPurple),
                                  label: Text(
                                      controller.isFavorite(event)
                                          ? 'Remove favorite performer'
                                          : 'Favorite performer',
                                      style: const TextStyle(
                                          color: watchlistPurple)),
                                )),
                        if (event.data['info'] is String)
                          Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(event.data['info'] as String)),
                        if (event.data['url'] is String)
                          Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await Clipboard.setData(ClipboardData(
                                        text: event.data['url'] as String));
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Ticketmaster event link copied')));
                                    }
                                  },
                                  icon: const Icon(Icons.link),
                                  label: const Text(
                                      'Copy Ticketmaster event link'))),
                      ])))));
}

void _viewAll(BuildContext context, String title, List<DiscoveryEvent> events,
        DiscoveryController controller) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
            appBar: AppBar(title: Text(title)),
            body: EventList(events: events, controller: controller))));

class EventList extends StatelessWidget {
  final List<DiscoveryEvent> events;
  final DiscoveryController controller;
  const EventList({super.key, required this.events, required this.controller});
  @override
  Widget build(BuildContext context) => events.isEmpty
      ? const Center(
          child: Text('No events found.', style: TextStyle(color: homeMuted)))
      : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => SizedBox(
              height: 100,
              child: InkWell(
                  onTap: () => showEvent(context, events[i], controller),
                  child: Row(children: [
                    SizedBox(width: 100, child: EventPicture(event: events[i])),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(events[i].name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 7),
                          Text(events[i].place,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: homeMuted, fontSize: 12))
                        ])),
                    SaveButton(event: events[i], controller: controller)
                  ]))));
}

const watchlistPurple = Color(0xffba5cf4);

class WatchlistPage extends StatefulWidget {
  final DiscoveryController controller;
  final bool initialFavorites;
  const WatchlistPage(
      {super.key, required this.controller, this.initialFavorites = false});
  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  late bool favoritesSelected = widget.initialFavorites;

  void _notifications() {
    showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: homeSurface,
        builder: (context) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.notifications_outlined,
                      color: watchlistPurple, size: 32),
                  const SizedBox(height: 16),
                  const Text('Event notifications',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text(
                      'Push notifications aren’t available in this app yet. Your saved events and favorites will stay in your Watchlist.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: homeMuted, height: 1.5)),
                  const SizedBox(height: 18),
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it')),
                ]))));
  }

  Widget _segment(String label, IconData icon, bool favorites) {
    final selected = favoritesSelected == favorites;
    return Expanded(
        child: Semantics(
            selected: selected,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(28),
              onTap: () => setState(() => favoritesSelected = favorites),
              child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                      color: selected ? watchlistPurple : Colors.transparent,
                      borderRadius: BorderRadius.circular(28)),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon,
                            size: 20,
                            color: selected ? Colors.black : Colors.white),
                        const SizedBox(width: 7),
                        Flexible(
                            child: Text(label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: selected
                                        ? Colors.black
                                        : Colors.white))),
                      ])),
            )));
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final items = favoritesSelected
            ? widget.controller.favorites
            : widget.controller.saved;
        return Scaffold(
            backgroundColor: homeBackground,
            body: SafeArea(
                bottom: false,
                child: Column(children: [
                  const SizedBox(height: 14),
                  const Text('WATCHLIST',
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 3),
                  const Text('Keep track of what’s important',
                      style: TextStyle(fontSize: 14, color: Color(0xffc3c3c3))),
                  Container(
                      margin: const EdgeInsets.fromLTRB(16, 26, 16, 0),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                          border: Border.all(color: homeSurface),
                          borderRadius: BorderRadius.circular(32)),
                      child: Row(children: [
                        _segment('Events', Icons.bookmark, false),
                        _segment('Favorites', Icons.favorite_border, true),
                      ])),
                  Expanded(
                      child: items.isEmpty
                          ? ListView(
                              padding:
                                  const EdgeInsets.fromLTRB(32, 38, 32, 24),
                              children: [
                                  Icon(
                                      favoritesSelected
                                          ? Icons.favorite_border
                                          : Icons.bookmark_border,
                                      size: 34,
                                      color: Colors.white),
                                  Center(
                                      child: Container(
                                          width: 74,
                                          height: 2,
                                          margin: const EdgeInsets.only(
                                              top: 32, bottom: 18),
                                          color: watchlistPurple)),
                                  Text(
                                      favoritesSelected
                                          ? 'No Favorites Added'
                                          : 'No Events Added',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xffbcbcbc))),
                                  const SizedBox(height: 32),
                                  _WatchlistBenefit(
                                      icon: favoritesSelected
                                          ? Icons.favorite_border
                                          : Icons.event_available_outlined,
                                      title: favoritesSelected
                                          ? 'Follow Your Favorites'
                                          : 'Save Events',
                                      subtitle: favoritesSelected
                                          ? 'Add performers to your favorites from an event’s details.'
                                          : 'Easily jump back into events that you have an interest in going to'),
                                  const _WatchlistBenefit(
                                      icon: Icons.notifications_none,
                                      title: 'Never Miss A Presale',
                                      subtitle:
                                          'Keep your favorite events handy for upcoming presales'),
                                  const _WatchlistBenefit(
                                      icon: Icons.info_outline,
                                      title: 'Stay Informed',
                                      subtitle:
                                          'Check your saved events for key event information'),
                                ])
                          : favoritesSelected
                              ? ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 24),
                                  itemCount: items.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final event = items[index];
                                    return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        onTap: () => showEvent(
                                            context, event, widget.controller),
                                        leading: SizedBox(
                                            width: 58,
                                            height: 58,
                                            child: EventPicture(event: event)),
                                        title: Text(event.performer,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                        subtitle: Text(event.genre,
                                            style: const TextStyle(
                                                color: homeMuted)),
                                        trailing: IconButton(
                                            tooltip: 'Remove favorite',
                                            onPressed: () => widget.controller
                                                .toggleFavorite(event),
                                            icon: const Icon(Icons.favorite,
                                                color: watchlistPurple)));
                                  })
                              : EventList(
                                  events: items,
                                  controller: widget.controller)),
                  Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
                      child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(45),
                          child: InkWell(
                              borderRadius: BorderRadius.circular(45),
                              onTap: _notifications,
                              child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Row(children: [
                                    const CircleAvatar(
                                        radius: 21,
                                        backgroundColor: Color(0xffffc83d),
                                        child: Icon(Icons.warning_amber_rounded,
                                            color: Colors.black, size: 24)),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text('Enable Push Notifications',
                                              style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700)),
                                          Text('Keep up to date with events',
                                              style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 12))
                                        ])),
                                    const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10),
                                        child: Icon(Icons.arrow_forward,
                                            color: Colors.black, size: 22)),
                                  ]))))),
                ])));
      });
}

class _WatchlistBenefit extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _WatchlistBenefit(
      {required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: watchlistPurple, size: 21),
        const SizedBox(width: 16),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 3),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xffbcbcbc), height: 1.35))
        ])),
      ]));
}

class StatusMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const StatusMessage({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: homeMuted)),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Try again'))
      ]));
}

class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key});
  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);
  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Loading events',
      child: AnimatedBuilder(
          animation: animation,
          builder: (_, __) => Opacity(
              opacity: MediaQuery.disableAnimationsOf(context)
                  ? .7
                  : .35 + animation.value * .45,
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 80, height: 17, color: homeSurface),
                        const SizedBox(height: 20),
                        Row(children: [
                          Expanded(
                              flex: 3,
                              child:
                                  Container(height: 208, color: homeSurface)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Container(height: 208, color: homeSurface))
                        ]),
                        const SizedBox(height: 34),
                        Container(width: 230, height: 17, color: homeSurface),
                        const SizedBox(height: 20),
                        for (var i = 0; i < 3; i++)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(children: [
                                Container(
                                    width: 85, height: 58, color: homeSurface),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Container(height: 16, color: homeSurface),
                                      const SizedBox(height: 9),
                                      Container(
                                          height: 12,
                                          width: 130,
                                          color: homeSurface)
                                    ]))
                              ])),
                        const SizedBox(height: 26),
                        const Text('Last Minute',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ])))));
}

class LocationSheet extends StatefulWidget {
  final DiscoveryController controller;
  const LocationSheet({super.key, required this.controller});
  @override
  State<LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<LocationSheet> {
  final input = TextEditingController();
  Timer? debounce;
  List<EventCity> results = [];
  bool loading = false;
  String? error;
  int generation = 0;
  void search(String text) {
    debounce?.cancel();
    final token = ++generation;
    final query = text.trim();
    setState(() {
      error = null;
      results = EventCity.popular
          .where((c) => c.label.toLowerCase().contains(query.toLowerCase()))
          .toList();
      loading = query.length >= 2;
    });
    if (query.length < 2) return;
    debounce = Timer(const Duration(milliseconds: 450), () async {
      try {
        final remote = await widget.controller.service.cities(query);
        if (!mounted || token != generation) return;
        setState(() {
          final merged = {
            for (final c in [...results, ...remote]) c.label: c
          };
          results = merged.values.toList();
          loading = false;
        });
      } catch (_) {
        if (mounted && token == generation) {
          setState(() {
            loading = false;
            error = 'City search is unavailable. Try again.';
          });
        }
      }
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    input.dispose();
    super.dispose();
  }

  Widget cityRow(EventCity city) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Text(city.flag, style: const TextStyle(fontSize: 26)),
      title: Text(city.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      trailing: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .4),
          child: Text('${city.state}, ${city.country}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: homeMuted, fontSize: 14))),
      onTap: () {
        widget.controller.selectCity(city);
        Navigator.pop(context);
      });
  @override
  Widget build(BuildContext context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
          height: math.min(
              MediaQuery.sizeOf(context).height * .76,
              MediaQuery.sizeOf(context).height -
                  MediaQuery.viewInsetsOf(context).bottom -
                  70),
          child: Column(children: [
            Container(
                width: 48,
                height: 5,
                margin: const EdgeInsets.only(top: 9, bottom: 24),
                decoration: BoxDecoration(
                    color: const Color(0xff666467),
                    borderRadius: BorderRadius.circular(4))),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.location_on, size: 22),
              SizedBox(width: 10),
              Text('Change Location',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))
            ]),
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: TextField(
                    controller: input,
                    onChanged: search,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                        hintText: 'Search for Cities',
                        filled: true,
                        fillColor: homeBackground,
                        prefixIcon: const Padding(
                            padding: EdgeInsets.all(14),
                            child: SearchGlyph(size: 30)),
                        suffixIcon: input.text.isEmpty
                            ? const Icon(Icons.near_me, color: homeMint)
                            : IconButton(
                                tooltip: 'Clear city search',
                                onPressed: () {
                                  input.clear();
                                  search('');
                                },
                                icon: const Icon(Icons.close)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(50),
                            borderSide: BorderSide.none)))),
            Expanded(
                child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                  if (input.text.trim().isEmpty) ...[
                    if (widget.controller.recent.isNotEmpty) ...[
                      const SectionHeading('Recent Locations'),
                      ...widget.controller.recent.map(cityRow)
                    ],
                    const SectionHeading('Popular Locations'),
                    ...EventCity.popular.map(cityRow),
                  ] else ...[
                    const SectionHeading('Results'),
                    if (loading) const LinearProgressIndicator(color: homeMint),
                    ...results.map(cityRow),
                    if (error != null)
                      StatusMessage(
                          message: error!, onRetry: () => search(input.text)),
                    if (!loading && results.isEmpty && error == null)
                      const StatusMessage(
                          message: 'No cities found. Try a nearby city.'),
                  ],
                ])),
          ])));
}

class EventSearchPage extends StatefulWidget {
  final DiscoveryController controller;
  const EventSearchPage({super.key, required this.controller});
  @override
  State<EventSearchPage> createState() => _EventSearchPageState();
}

class _EventSearchPageState extends State<EventSearchPage> {
  Timer? debounce;
  int generation = 0;
  String query = '';
  List<DiscoveryEvent> results = [];
  bool loading = false;
  String? error;
  void search(String value) {
    debounce?.cancel();
    final token = ++generation;
    query = value.trim();
    setState(() {
      loading = query.isNotEmpty;
      error = null;
      results = [];
    });
    if (query.isEmpty) return;
    debounce = Timer(const Duration(milliseconds: 450), () async {
      try {
        final rows = await widget.controller.service
            .events(city: widget.controller.city, keyword: query);
        if (mounted && token == generation) {
          setState(() {
            results = rows;
            loading = false;
          });
        }
      } catch (_) {
        if (mounted && token == generation) {
          setState(() {
            error = 'Search is unavailable. Please try again.';
            loading = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Find your next event')),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
                autofocus: true,
                onChanged: search,
                decoration: InputDecoration(
                    hintText: 'Performers, venues or teams',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: SearchGlyph(size: 24),
                    ),
                    filled: true,
                    fillColor: homeSurface,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(40),
                        borderSide: BorderSide.none)))),
        Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(widget.controller.city.label,
                style: const TextStyle(color: homeMuted))),
        Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(color: homeMint))
                : error != null
                    ? StatusMessage(
                        message: error!, onRetry: () => search(query))
                    : query.isEmpty
                        ? const StatusMessage(
                            message: 'Search for live events near you.')
                        : EventList(
                            events: results, controller: widget.controller)),
      ]));
}
