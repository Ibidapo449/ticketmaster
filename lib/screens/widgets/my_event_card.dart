import 'package:flutter/material.dart';

const myEventsBackground = Color(0xff111111);

DateTime? ticketEventDate(String value) {
  final iso = RegExp(r'^\d{4}-\d{2}-\d{2}').firstMatch(value.trim());
  if (iso != null) return DateTime.tryParse(iso.group(0)!);
  final numeric =
      RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(value.trim());
  if (numeric != null) {
    final day = int.parse(numeric[1]!);
    final month = int.parse(numeric[2]!);
    final date = DateTime(int.parse(numeric[3]!), month, day);
    return date.day == day && date.month == month ? date : null;
  }
  const months = [
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec'
  ];
  final text = RegExp(r'([a-z]+)\s+(\d{1,2}),?\s+(\d{4})', caseSensitive: false)
      .firstMatch(value);
  if (text == null || text[1]!.length < 3) return null;
  final month = months.indexOf(text[1]!.substring(0, 3).toLowerCase()) + 1;
  if (month == 0) return null;
  final day = int.parse(text[2]!);
  final date = DateTime(int.parse(text[3]!), month, day);
  return date.day == day && date.month == month ? date : null;
}

String nextEventLabel(String value, {DateTime? now}) {
  final date = ticketEventDate(value);
  if (date == null) return 'Date to be confirmed';
  final today = now ?? DateTime.now();
  final days = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
  if (days < 0) return 'Event ended';
  if (days == 0) return 'Today';
  return '$days ${days == 1 ? 'day' : 'days'}';
}

class MyEventImage extends StatelessWidget {
  final String url;
  const MyEventImage({super.key, required this.url});
  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
        color: Color(0xff242424),
        child: Center(
            child: Icon(Icons.confirmation_number_outlined,
                size: 42, color: Colors.white38)));
    return url.isEmpty
        ? placeholder
        : Image.network(url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => placeholder);
  }
}

class MyEventCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool featured;
  final VoidCallback onViewTickets;
  const MyEventCard(
      {super.key,
      required this.data,
      required this.onViewTickets,
      this.featured = false});
  @override
  Widget build(BuildContext context) {
    final panel = featured ? myEventsBackground : const Color(0xff232323);
    final title = (data['eventName']?.toString().trim().isNotEmpty == true
                ? data['eventName']
                : data['artistName'])
            ?.toString()
            .toUpperCase() ??
        'LIVE EVENT';
    return Material(
        color: panel,
        child: InkWell(
            onTap: onViewTickets,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                AspectRatio(
                    aspectRatio: 1.78,
                    child: MyEventImage(url: data['image']?.toString() ?? '')),
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                            color: panel,
                            padding: const EdgeInsets.fromLTRB(15, 9, 15, 5),
                            child: Text(
                                '${data['date'] ?? 'Date TBA'} • ${data['time'] ?? 'Time TBA'}'
                                    .toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis)))),
              ]),
              Padding(
                  padding: EdgeInsets.fromLTRB(15, 8, 15, featured ? 40 : 44),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: TextStyle(
                                fontSize: featured ? 36 : 26,
                                fontWeight: FontWeight.w800,
                                height: 1.16,
                                color: Colors.white),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 12),
                        FractionallySizedBox(
                            widthFactor: .68,
                            child: Container(
                                height: 4, color: const Color(0xff3b2a21))),
                        const SizedBox(height: 13),
                        Text(data['location']?.toString() ?? '',
                            style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Color(0xffeeeeee))),
                      ])),
              if (featured)
                SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xff0050df),
                            foregroundColor: Colors.white,
                            shape: const RoundedRectangleBorder(),
                            textStyle: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700)),
                        onPressed: onViewTickets,
                        child: const Text('View Tickets'))),
            ])));
  }
}
