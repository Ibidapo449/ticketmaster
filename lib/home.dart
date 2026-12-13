// ignore_for_file: prefer_interpolation_to_compose_strings, unused_local_variable

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/model/event_model.dart';
import 'package:ticketmaster/providers/event_providers.dart';
import 'package:ticketmaster/screens/TabbarPage/past.dart';
import 'package:ticketmaster/screens/TabbarPage/upcoming.dart';
import 'package:ticketmaster/screens/form_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  int visibleContainerIndex1 = 1;
  int pastEventsCount = 0; // Default value for past events count

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    _loadVisibleContainerIndex();
    _loadPastEventsCount();
  }

  Future<void> _loadVisibleContainerIndex() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final savedIndex = prefs.getInt('visibleContainerIndex1') ?? 1;
    setState(() {
      visibleContainerIndex1 = savedIndex;
    });
  }

  Future<void> _saveVisibleContainerIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('visibleContainerIndex1', index);
  }

  Future<void> _loadPastEventsCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      pastEventsCount = prefs.getInt('pastEventsCount') ?? 0;
    });
  }

  Future<void> _savePastEventsCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pastEventsCount', count);
    setState(() {
      pastEventsCount = count;
    });
  }

  void _showEditPastEventsDialog() {
    TextEditingController countController =
        TextEditingController(text: pastEventsCount.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Past Events Count'),
          content: TextField(
            controller: countController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Number of past events',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                int? newCount = int.tryParse(countController.text);
                if (newCount != null && newCount >= 0) {
                  _savePastEventsCount(newCount);
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter a valid number')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void switchContainer1() {
    final newIndex = (visibleContainerIndex1 + 1) % 4;
    setState(() {
      visibleContainerIndex1 = newIndex;
    });
    _saveVisibleContainerIndex(newIndex);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventprovider = context.watch<EventProvider>();
    return Scaffold(
      backgroundColor: const Color(0xff111111),
      appBar: AppBar(
        backgroundColor: const Color(0xff111111),
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: GestureDetector(
          onTap: switchContainer1,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Text('My Events',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600)),
            if (visibleContainerIndex1 != 0) ...[
              const SizedBox(width: 8),
              Container(
                  width: 23,
                  height: 23,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54)),
                  child: ClipOval(
                      child: Image.asset(
                          [
                            'assets/images/usa-icon.png',
                            'assets/images/usa-icon.png',
                            'assets/images/Ellipse 2.png',
                            'assets/images/Ellipse 3.png'
                          ][visibleContainerIndex1.clamp(0, 3)],
                          fit: BoxFit.cover))),
            ],
          ]),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              FormData newdata = FormData(
                  artistName: '',
                  eventName: '',
                  section: '',
                  row: '',
                  seat: '',
                  date: '',
                  location: '',
                  time: '',
                  ticketType: '',
                  address: '',
                  level: '',
                  numberOfTicket: 1);
              context.read<FormDataProvider>().updateFormData(newdata);
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const FormScreen(),
              ));
            },
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.only(right: 10),
                height: 30,
                width: 60,
                child: const Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Help',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      decorationColor: Colors.white,
                      decorationThickness: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Column(
          children: [
            Container(
                width: MediaQuery.of(context).size.height,
                decoration: const BoxDecoration(
                  color: Color(0xff111111),
                ),
                child: Column(
                  children: [
                    TabBar(
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white60,
                        labelPadding: EdgeInsets.zero,
                        unselectedLabelStyle: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w400),
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicatorColor: Colors.white,
                        indicatorWeight: 3,
                        controller: tabController,
                        tabs: [
                          Tab(text: "UPCOMING (${eventprovider.datalength})"),
                          GestureDetector(
                            onLongPress: () {
                              _showEditPastEventsDialog();
                            },
                            child: Tab(
                              text: "PAST ($pastEventsCount)",
                            ),
                          )
                        ])
                  ],
                )),
            Expanded(
                child: TabBarView(
              controller: tabController,
              children: const [Upcoming(), Past()],
            ))
          ],
        ),
      ),
    );
  }

  Container myContainer({
    required String image,
  }) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        image: DecorationImage(
            image: AssetImage(
              image,
            ),
            fit: BoxFit.cover),
      ),
    );
  }
}
