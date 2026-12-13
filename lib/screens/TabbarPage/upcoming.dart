import 'package:ticketmaster/screens/widgets/event_heading_visibility.dart';
import 'dart:ui';
import 'package:ticketmaster/screens/widgets/my_event_card.dart';
// ignore_for_file: unused_local_variable, prefer_interpolation_to_compose_strings

import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ticketmaster/model/event_model.dart';
import 'package:ticketmaster/providers/event_providers.dart';
import 'package:ticketmaster/screens/event_detaila_screen_with_tabbar.dart';
import 'package:ticketmaster/screens/form_screen.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

class Upcoming extends StatefulWidget {
  const Upcoming({super.key});

  @override
  State<Upcoming> createState() => _UpcomingState();
}

class _UpcomingState extends State<Upcoming> {
  Stream<QuerySnapshot> getmessages(token) {
    final firestore = FirebaseFirestore.instance;
    return firestore
        .collection("ticket")
        .doc(token.toString())
        .collection("messages")
        .snapshots();
  }

  int dataIndex = 0;

  Widget listItem(
      {required List<QueryDocumentSnapshot> tickets,
      index,
      bool featured = false}) {
    final data = tickets[index].data() as Map<String, dynamic>;

    return GestureDetector(
      onLongPress: () {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          title: 'Delete Ticket',
          desc: 'Are you sure you want to delete ticket',
          btnCancelOnPress: () {
            FormData newdata = FormData(
                artistName: data['artistName'] ?? '',
                eventName: data['eventName'] ?? '',
                section: data['section'] ?? '',
                row: data['row'] ?? '',
                seat: data['seat'] ?? '',
                date: data['date'] ?? '',
                address: data['address'] ?? '',
                location: data['location'] ?? '',
                time: data['time'] ?? '',
                ticketType: data['ticketType'] ?? '',
                level: data['level'] ?? '',
                numberOfTicket: data['numberOfTicket'] ?? 1,
                imageUrl: data['image'] ?? '');
            context.read<FormDataProvider>().updateFormData(newdata);
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => const FormScreen(),
            ));
          },
          btnOkOnPress: () async {
            final eventprovider =
                Provider.of<EventProvider>(context, listen: false);
            final firestore = FirebaseFirestore.instance;
            List<Map> items = tickets.map((e) => {'id': e.id}).toList();

            await firestore
                .collection("ticket")
                .doc(eventprovider.token.toString())
                .collection('messages')
                .doc(items[index]['id'])
                .delete();
          },
        ).show();
      },
      onTap: () => openTicket(data),
      child: MyEventCard(
          data: data,
          featured: featured,
          onViewTickets: () => openTicket(data)),
    );
  }

  void openTicket(Map<String, dynamic> data) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => EventDetailaScreenWithTabbar(
            artistName: data['artistName'] ?? '',
            eventName: data['eventName'] ?? '',
            section: data['section'] ?? '',
            row: data['row'] ?? '',
            seat: data['seat'] ?? '',
            date: data['date'] ?? '',
            location: data['location'] ?? '',
            address: data['address'] ?? '',
            time: data['time'] ?? '',
            image: data['image'] ?? '',
            ticketType: data['ticketType'] ?? '',
            level: data['level'] ?? '',
            number_of_ticket: data['numberOfTicket'] ?? 1)));
  }

  @override
  Widget build(BuildContext context) {
    final eventprovider = context.watch<EventProvider>();
    dataIndex = 0;
    return Scaffold(
        backgroundColor: myEventsBackground,
        body: StreamBuilder(
          stream: getmessages(eventprovider.token),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('Unable to load your events. Please try again.'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            final count = snapshot.data?.docs.length ?? 0;
            if (eventprovider.datalength != count) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) eventprovider.getlength1(count);
              });
            }
            if (snapshot.data?.docs.isEmpty ?? true) {
              return Padding(
                padding: const EdgeInsets.all(15),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Center(child: Text("No event added yet !")),
                  // child: const Center(child: Text('Empty List')),
                ),
              );
            } else {
              final sortedDocs = snapshot.data!.docs.toList()
                ..sort((a, b) {
                  final first = ticketEventDate(
                      (a.data() as Map<String, dynamic>)['date']?.toString() ??
                          '');
                  final second = ticketEventDate(
                      (b.data() as Map<String, dynamic>)['date']?.toString() ??
                          '');
                  if (first == null) {
                    return second == null ? a.id.compareTo(b.id) : 1;
                  }
                  if (second == null) return -1;
                  final today = DateTime.now();
                  final cutoff = DateTime(today.year, today.month, today.day);
                  if (first.isBefore(cutoff) != second.isBefore(cutoff)) {
                    return first.isBefore(cutoff) ? 1 : -1;
                  }
                  return first.compareTo(second);
                });
              final next = sortedDocs.first.data() as Map<String, dynamic>;
              final countdown = nextEventLabel(next['date']?.toString() ?? '');
              return ListView(
                padding: const EdgeInsets.only(bottom: 22),
                children: [
                  EventHeadingVisibility(
                      compactChild: Padding(
                        padding: const EdgeInsets.fromLTRB(15, 8, 15, 20),
                        child: listItem(tickets: sortedDocs, index: 0),
                      ),
                      child: ClipRect(
                          child: Stack(children: [
                        Positioned.fill(
                            child: ImageFiltered(
                                imageFilter:
                                    ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                child: MyEventImage(
                                    url: next['image']?.toString() ?? ''))),
                        Positioned.fill(
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                              Colors.black.withValues(alpha: .55),
                              myEventsBackground
                            ])))),
                        Padding(
                            padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
                            child: Column(children: [
                              Row(children: [
                                Expanded(
                                    child: Text.rich(
                                        TextSpan(
                                            children: countdown == 'Today'
                                                ? [
                                                    const TextSpan(
                                                        text:
                                                            'Enjoy Your Event',
                                                        style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600)),
                                                  ]
                                                : [
                                                    const TextSpan(
                                                        text: 'Next Event:  '),
                                                    TextSpan(
                                                        text: countdown,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700))
                                                  ]),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15))),
                                IconButton(
                                    tooltip: 'Event date',
                                    onPressed: () => showDialog<void>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                                title: const Text(
                                                    'Your next event'),
                                                content: Text(
                                                    '${next['date'] ?? 'Date TBA'} • ${next['time'] ?? 'Time TBA'}\n${next['location'] ?? ''}'),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: const Text('Done'))
                                                ])),
                                    icon: const Icon(
                                        Icons.event_available_outlined,
                                        color: Colors.white,
                                        size: 23)),
                              ]),
                              const SizedBox(height: 6),
                              listItem(
                                  tickets: sortedDocs,
                                  index: 0,
                                  featured: true),
                            ])),
                      ]))),
                  if (sortedDocs.length > 1) ...[
                    const Padding(
                        padding: EdgeInsets.fromLTRB(15, 14, 15, 18),
                        child: Text('All Upcoming Events',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white))),
                    for (var i = 1; i < sortedDocs.length; i++)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
                          child: listItem(tickets: sortedDocs, index: i)),
                  ],
                ],
              );
            }
          },
        ));
  }
}
