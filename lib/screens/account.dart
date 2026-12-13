import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticketmaster/features/discovery/discovery_data.dart';
import 'package:ticketmaster/features/discovery/discovery_page.dart';
import 'package:ticketmaster/screens/admin.dart';
import 'package:ticketmaster/screens/login_screen.dart';
import 'package:ticketmaster/screens/ticket_transfer_page.dart';

class Account extends StatefulWidget {
  final DiscoveryController? discovery;
  const Account({super.key, this.discovery});

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  String _name = 'Yosiris';
  String _email = 'Yosirissantos20@gmail.com';
  bool _locationContent = false;
  bool _notifications = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString('saved_text1') ?? _name;
      _email = prefs.getString('saved_text') ?? _email;
      _locationContent = prefs.getBool('account.locationContent') ?? false;
      _notifications = prefs.getBool('account.notifications') ?? false;
    });
  }

  String get _initials {
    final words =
        _name.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    return (words.first.characters.first +
            (words.length > 1 ? words.last.characters.first : ''))
        .toUpperCase();
  }

  Future<void> _preference(String key, bool value) async {
    setState(() {
      if (key == 'account.locationContent') {
        _locationContent = value;
      } else {
        _notifications = value;
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    if (mounted && value) {
      _info(
          key == 'account.locationContent'
              ? 'Location Content'
              : 'Notifications',
          'Your preference is saved. Device permission and ${key == 'account.locationContent' ? 'automatic location' : 'push notification'} services are not connected yet.');
    }
  }

  void _info(String title, String message) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'))
            ]),
      );

  Future<void> _editDetails() async {
    final name = TextEditingController(text: _name);
    final email = TextEditingController(text: _email);
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Edit Details'),
              content: Form(
                  key: form,
                  child: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextFormField(
                        controller: name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Name'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Enter your name'
                                : null),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (value) => value == null ||
                                !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                    .hasMatch(value.trim())
                            ? 'Enter a valid email'
                            : null),
                  ]))),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      if (form.currentState!.validate()) {
                        Navigator.pop(context, true);
                      }
                    },
                    child: const Text('Save'))
              ],
            ));
    if (saved == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_text1', name.text.trim());
      await prefs.setString('saved_text', email.text.trim());
      if (mounted) {
        setState(() {
          _name = name.text.trim();
          _email = email.text.trim();
        });
      }
    }
    // Let the dialog's closing animation release the fields before disposal.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    email.dispose();
  }

  Future<void> _admin() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted &&
        prefs.getString('accessAccount') == 'caleboruta.co@gmail.com') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage()));
    }
  }

  Future<void> _signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessAccount');
    await prefs.remove('accesstime');
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => SignIn()), (_) => false);
  }

  void _favorites() {
    final controller = widget.discovery;
    if (controller == null) return;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Favorites')),
                  body: WatchlistPage(
                      controller: controller, initialFavorites: true),
                )));
  }

  void _location() {
    final controller = widget.discovery;
    if (controller == null) return;
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xff242424),
        builder: (_) => LocationSheet(controller: controller));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xff111111),
        body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                GestureDetector(
                    onLongPress: _admin,
                    onTap: _editDetails,
                    child: Row(children: [
                      Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xff3975e8), width: 3)),
                          child: Text(_initials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold))),
                      const SizedBox(width: 15),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(_name,
                                style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            const SizedBox(height: 2),
                            Text(_email,
                                style: const TextStyle(
                                    fontSize: 15, color: Color(0xffc3c3c3))),
                          ])),
                    ])),
                const SizedBox(height: 26),
                _group('Personalization', [
                  _row('My Inbox', Icons.mail_outline,
                      () => _info('My Inbox', 'You have no messages.')),
                  _row('Favorites', Icons.favorite_border, _favorites),
                  _row('Location', Icons.location_on_outlined, _location),
                ]),
                _group('Permissions', [
                  _toggle('Location Content', Icons.near_me, _locationContent,
                      (value) => _preference('account.locationContent', value)),
                  _toggle(
                      'Notifications',
                      Icons.notifications_none,
                      _notifications,
                      (value) => _preference('account.notifications', value)),
                ]),
                _group('Account', [
                  _row('Edit Details', Icons.manage_accounts_outlined,
                      _editDetails),
                  _row(
                      'Security',
                      Icons.verified_user_outlined,
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TransferTicketPage()))),
                  _row(
                      'Saved Payment Methods',
                      Icons.payments_outlined,
                      () => _info('Saved Payment Methods',
                          'No payment methods are saved. Payment management is not available in this app yet.')),
                ]),
                _group('Help & Guidance', [
                  _row(
                      'Need Help?',
                      Icons.help_outline,
                      () => _info('Need Help?',
                          'Find your events in My Tickets, then select an event to view its tickets or transfer options.')),
                  _row(
                      'Give Us Feedback',
                      Icons.forum_outlined,
                      () => _info('Give Us Feedback',
                          'Feedback submission is not available in this app yet.')),
                  _row(
                      'Privacy',
                      Icons.visibility_outlined,
                      () => _info('Privacy',
                          'A privacy policy has not been configured for this app yet.')),
                  _row(
                      'Legal',
                      Icons.description_outlined,
                      () => _info('Legal',
                          'Legal information has not been configured for this app yet.')),
                ]),
                _row('Sign Out', Icons.logout, _signOut),
              ],
            )),
      );

  Widget _group(String title, List<Widget> rows) => Padding(
        padding: const EdgeInsets.only(bottom: 25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 13),
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              const Divider(height: 1, thickness: 1, color: Color(0xff111111)),
          ],
        ]),
      );

  Widget _row(String label, IconData icon, VoidCallback onTap) => Material(
        color: const Color(0xff242424),
        child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  Icon(icon, color: const Color(0xffeeeeee), size: 19),
                  const SizedBox(width: 13),
                  Expanded(
                      child: Text(label,
                          style: const TextStyle(
                              fontSize: 15, color: Color(0xffeeeeee)))),
                  const Icon(Icons.chevron_right,
                      color: Color(0xffdddddd), size: 22)
                ],
              ),
            )),
      );

  Widget _toggle(String label, IconData icon, bool value,
          ValueChanged<bool> onChanged) =>
      Material(
        color: const Color(0xff242424),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              Icon(icon, color: const Color(0xffeeeeee), size: 19),
              const SizedBox(width: 13),
              Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          fontSize: 15, color: Color(0xffeeeeee)))),
              Semantics(
                  label: label,
                  child: CupertinoSwitch(
                      value: value,
                      onChanged: onChanged,
                      activeTrackColor: const Color(0xff3975e8),
                      inactiveTrackColor: const Color(0xff606060))),
            ])),
      );
}
