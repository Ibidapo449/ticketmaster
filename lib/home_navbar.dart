import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/home.dart';
import 'package:ticketmaster/providers/event_providers.dart';
import 'package:ticketmaster/features/discovery/discovery_data.dart';
import 'package:ticketmaster/features/discovery/discovery_page.dart';
import 'package:ticketmaster/screens/account.dart';
import 'package:ticketmaster/screens/login_screen.dart';

class HomeNavBar extends StatefulWidget {
  const HomeNavBar({super.key});

  @override
  State<HomeNavBar> createState() => _HomeNavBarState();
}

class _HomeNavBarState extends State<HomeNavBar> {
  int _currentIndex = 0;
  final discovery = DiscoveryController();
  late final tabs = [
    DiscoveryPage(controller: discovery),
    WatchlistPage(controller: discovery),
    const HomePage(),
    Account(discovery: discovery),
  ];
  Timer? _usageTimer;

  bool _fiveMinutesElapsed = false;
  Duration _elapsedTime = Duration.zero;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _startUsageTimer();
    discovery.initialize();
    context.read<EventProvider>().getCountry();
    context.read<EventProvider>().getSwitch();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().loadSavedData();
    });
  }

  void _startUsageTimer() {
    _usageTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // setState(() {
      _elapsedTime += const Duration(seconds: 10);
      if (_elapsedTime >= const Duration(seconds: 11) && !_fiveMinutesElapsed) {
        _fiveMinutesElapsed = true;
        _onFiveMinutesElapsed();
      }
      // });
    });
  }

  Future<DateTime?> getTime() async {
    final pref = await SharedPreferences.getInstance();
    final accessString = pref.getString('accesstime');
    return accessString == null ? null : DateTime.tryParse(accessString);
  }

  void compareDates(DateTime date2) async {
    final storedTime = await getTime();
    if (!mounted || storedTime == null) return;
    if (storedTime.isAfter(date2)) {
      print("storedTime is more recent than date2");
    } else if (storedTime.isBefore(date2)) {
      final pref = await SharedPreferences.getInstance();
      await pref.remove('accesstime');
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => SignIn(),
        ),
        (Route<dynamic> route) => false,
      );
      print("storedTime is earlier than date2");
    } else if (storedTime.isAtSameMomentAs(date2)) {
      print("storedTime and date2 are the same");
    }
  }

  void _onFiveMinutesElapsed() async {
    print("5 minutes of app usage has elapsed!");

    // setState(() {
    _fiveMinutesElapsed = false;
    _elapsedTime = Duration.zero;
    // });
    compareDates(DateTime.now());
  }

  @override
  void dispose() {
    _usageTimer?.cancel();
    discovery.dispose();
    super.dispose();
  }

  Widget _buildNavItem(
      {String? asset,
      String? svgAsset,
      IconData? icon,
      required String label,
      required int index}) {
    final selected = _currentIndex == index;
    return Expanded(
        child: Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
          onTap: () => setState(() => _currentIndex = index),
          child: SizedBox(
            height: 64,
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              ExcludeSemantics(
                  child: svgAsset != null
                      ? SvgPicture.asset(
                          'assets/images/$svgAsset-${selected ? 'active' : 'inactive'}.svg',
                          height: 25,
                          width: 25,
                          fit: BoxFit.contain,
                          colorFilter: ColorFilter.mode(
                            selected
                                ? (index == 1 ? watchlistPurple : Colors.white)
                                : const Color(0xffbfbfbf),
                            BlendMode.srcIn,
                          ),
                        )
                      : asset != null
                          ? Image.asset(
                              'assets/images/$asset-${selected ? 'active' : 'inactive'}.PNG',
                              height: 28,
                              width: 28,
                              fit: BoxFit.contain)
                          : index == 3 && selected
                              ? const CircleAvatar(
                                  radius: 14,
                                  backgroundColor: Color(0xff0755df),
                                  child: Icon(Icons.person,
                                      color: Colors.white, size: 25))
                              : Icon(icon,
                                  size: 28,
                                  color: selected
                                      ? (index == 1
                                          ? watchlistPurple
                                          : Colors.white)
                                      : const Color(0xffbfbfbf))),
              const SizedBox(height: 5),
              ExcludeSemantics(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 10,
                          color:
                              selected ? Colors.white : const Color(0xff888888),
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w400))),
            ]),
          )),
    ));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: tabs),
        bottomNavigationBar: Material(
            color: Colors.black,
            child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(children: [
                    _buildNavItem(asset: 'home', label: 'Home', index: 0),
                    _buildNavItem(
                        svgAsset: 'bookmark',
                        label: 'Watchlist',
                        index: 1),
                    _buildNavItem(
                        asset: 'ticket', label: 'My Tickets', index: 2),
                    _buildNavItem(
                        icon: _currentIndex == 3
                            ? Icons.account_circle
                            : Icons.account_circle_outlined,
                        label: 'Account',
                        index: 3),
                  ]),
                ))),
      ));
}
