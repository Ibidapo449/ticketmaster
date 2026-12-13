import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ticketmaster/model/EventInfo.dart';
import 'package:ticketmaster/screens/widgets/ticket_pending_modal.dart';
import 'package:ticketmaster/screens/widgets/ticket_successful_modal.dart';
import 'package:ticketmaster/theme/transfer_light_theme.dart';
import 'package:ticketmaster/utils/general_admission_utils.dart';

const _transferBlue = Color(0xff0755df);

class TransferBottomSheet extends StatefulWidget {
  final EventInfo event;
  final Future<void> Function()? onTransferSubmitted;

  const TransferBottomSheet(
      {super.key, required this.event, this.onTransferSubmitted});

  @override
  State<TransferBottomSheet> createState() => _TransferBottomSheetState();
}

class _TransferBottomSheetState extends State<TransferBottomSheet> {
  int _stage = 1;
  late final List<bool> _selected;
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  bool _useEmail = true;
  bool _isSubmittingTransfer = false;

  @override
  void initState() {
    super.initState();
    _selected = List.filled(widget.event.ticketCount, false);
    for (final controller in [_first, _last, _email, _phone]) {
      controller.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final controller in [_first, _last, _email, _phone, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _selectedCount => _selected.where((value) => value).length;
  bool get _generalAdmission => hasGeneralAdmissionRule(
      section: widget.event.section, row: widget.event.row);
  bool get _canSubmit =>
      !_isSubmittingTransfer &&
      _selectedCount > 0 &&
      _first.text.trim().isNotEmpty &&
      _last.text.trim().isNotEmpty &&
      (_useEmail
          ? RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())
          : _phone.text.replaceAll(RegExp(r'\D'), '').length >= 7);

  String _ticketLabel(int index) {
    if (_generalAdmission) return '${index + 1}';
    final firstSeat = int.tryParse(widget.event.seat);
    return firstSeat == null ? widget.event.seat : '${firstSeat + index}';
  }

  String get _selectionDescription {
    final indices = [
      for (int i = 0; i < _selected.length; i++)
        if (_selected[i]) i
    ];
    final consecutive = indices.length > 1 &&
        indices.last - indices.first + 1 == indices.length;
    return consecutive
        ? '${_ticketLabel(indices.first)}-${_ticketLabel(indices.last)}'
        : indices.map(_ticketLabel).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return TransferLightTheme(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .65,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Material(
              color: Colors.white,
              child: Column(children: [
                _header(),
                Expanded(
                    child: _stage == 1
                        ? _selection()
                        : _stage == 2
                            ? _recipientChoice()
                            : _recipientForm()),
                _footer(),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Column(children: [
        const SizedBox(height: 5),
        Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(
                color: const Color(0xffc7c7c7),
                borderRadius: BorderRadius.circular(8))),
        SizedBox(
            height: 47,
            child: Center(
                child: Text(
              _stage == 1
                  ? 'SELECT TICKETS TO TRANSFER'
                  : _stage == 2
                      ? 'TRANSFER TO'
                      : 'TRANSFER TICKETS',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ))),
        const Divider(height: 1, thickness: 1, color: Color(0xffe8e8e8)),
      ]);

  Widget _selection() => ListView(padding: EdgeInsets.zero, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(children: [
                        const TextSpan(
                            text: 'Section ',
                            style: TextStyle(color: Color(0xff717171))),
                        TextSpan(
                            text: widget.event.section,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        if (!_generalAdmission) ...[
                          const TextSpan(
                              text: '   Row ',
                              style: TextStyle(color: Color(0xff717171))),
                          TextSpan(
                              text: widget.event.row,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ]),
                      maxLines: 1,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  if (_generalAdmission) ...[
                    const SizedBox(height: 4),
                    const Text('General Admission',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ])),
            Image.asset('assets/images/ticket-inactive.PNG',
                width: 25, height: 25, color: const Color(0xff666666)),
            const SizedBox(width: 8),
            Text(
                '${widget.event.ticketCount} ${widget.event.ticketCount == 1 ? 'ticket' : 'tickets'}',
                style: const TextStyle(fontSize: 17, color: Color(0xff666666))),
          ]),
        ),
        SizedBox(
            height: 94,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _selected.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Semantics(
                  label:
                      '${_generalAdmission ? 'Ticket' : 'Seat'} ${_ticketLabel(index)}',
                  selected: _selected[index],
                  button: true,
                  child: InkWell(
                    key: ValueKey('transfer-ticket-$index'),
                    onTap: () =>
                        setState(() => _selected[index] = !_selected[index]),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      width: 82,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x10000000),
                                blurRadius: 8,
                                offset: Offset(0, 5))
                          ]),
                      child: Column(children: [
                        Container(
                            height: 31,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                                color: _transferBlue,
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(11))),
                            child: Text(
                                '${_generalAdmission ? 'TICKET' : 'SEAT'} ${_ticketLabel(index)}',
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.white))),
                        Expanded(
                            child: Center(
                                child: Icon(
                                    _selected[index]
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: _selected[index]
                                        ? _transferBlue
                                        : const Color(0xff666666),
                                    size: 28))),
                      ]),
                    ),
                  ),
                ),
              ),
            )),
        const SizedBox(height: 4),
        const Divider(height: 1, color: Color(0xffe8e8e8)),
      ]);

  Widget _recipientChoice() => LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _choice('Select From Contacts', Icons.contacts_outlined,
                        () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Contact selection is not available yet. Please enter a recipient manually.')));
                    }),
                    const SizedBox(height: 15),
                    _choice(
                        'Manually Enter A Recipient',
                        Icons.add_circle_outline,
                        () => setState(() => _stage = 3)),
                    const SizedBox(height: 48),
                    Container(
                        width: 82,
                        height: 82,
                        padding: const EdgeInsets.all(22),
                        decoration: const BoxDecoration(
                            color: Color(0xfff8f8f8), shape: BoxShape.circle),
                        child: SvgPicture.asset('assets/images/send-paper.svg',
                            colorFilter: const ColorFilter.mode(
                                Color(0xff858d91), BlendMode.srcIn))),
                    const SizedBox(height: 18),
                    const Text('Transfer Tickets Via Email or Text Message',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff626262))),
                    const SizedBox(height: 18),
                    const Text(
                        'Select Email or mobile number to transfer tickets to\nyour recipient.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.6,
                            color: Color(0xff717171))),
                  ]),
                )),
          ));

  Widget _choice(String title, IconData icon, VoidCallback onTap) => SizedBox(
        width: double.infinity,
        height: 46,
        child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff171717),
              side: const BorderSide(color: Color(0xff333333)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              Icon(icon, size: 26),
            ])),
      );

  Widget _recipientForm() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Text(
              '$_selectedCount ${_selectedCount == 1 ? 'Ticket' : 'Tickets'} Selected',
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 5),
          Text.rich(
              TextSpan(children: [
                const TextSpan(
                    text: 'Section ',
                    style: TextStyle(color: Color(0xff717171))),
                TextSpan(
                    text:
                        '${widget.event.section}, ${_generalAdmission ? 'General Admission' : 'Row ${widget.event.row}'}, ',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                TextSpan(
                    text: _generalAdmission ? 'TICKET ' : 'SEAT ',
                    style: const TextStyle(color: Color(0xff717171))),
                TextSpan(
                    text: _selectionDescription,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 18),
          _field('First Name*', 'Enter First Name', _first, TextInputType.name),
          _field('Last Name*', 'Enter Last Name', _last, TextInputType.name),
          _useEmail
              ? _field('Email*', 'Enter Email Address', _email,
                  TextInputType.emailAddress)
              : _field('Mobile Number*', 'Enter Mobile Number', _phone,
                  TextInputType.phone),
          Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => setState(() => _useEmail = !_useEmail),
                child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _useEmail
                          ? 'Use Mobile Number Instead'
                          : 'Use Email Instead',
                      style: const TextStyle(
                          fontSize: 14, decoration: TextDecoration.underline),
                    )),
              )),
          const SizedBox(height: 20),
          _field('Note', '', _note, TextInputType.multiline, lines: 3),
        ],
      );

  Widget _field(String label, String hint, TextEditingController controller,
          TextInputType keyboard,
          {int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xff717171))),
          const SizedBox(height: 6),
          TextField(
              controller: controller,
              keyboardType: keyboard,
              maxLines: lines,
              textCapitalization: keyboard == TextInputType.name
                  ? TextCapitalization.words
                  : TextCapitalization.none,
              style: const TextStyle(fontSize: 14, color: Color(0xff171717)),
              decoration: InputDecoration(
                hintText: hint,
                isDense: true,
                hintStyle:
                    const TextStyle(fontSize: 14, color: Color(0xff999999)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide:
                        BorderSide(color: Color(0xffd4d4d4), width: 1.5)),
                focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: _transferBlue, width: 1.5)),
              )),
        ]),
      );

  Widget _footer() => Container(
        color: const Color(0xfff7f7f7),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SafeArea(
            top: false,
            child: SizedBox(
                height: 50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_stage == 1)
                      Text('$_selectedCount Selected',
                          style: const TextStyle(
                              fontSize: 14, color: Color(0xff717171)))
                    else
                      TextButton(
                          onPressed: _isSubmittingTransfer
                              ? null
                              : () => setState(() => _stage--),
                          style: TextButton.styleFrom(
                              foregroundColor: const Color(0xff0050b6),
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 48)),
                          child: const Row(children: [
                            Icon(Icons.chevron_left, size: 20),
                            SizedBox(width: 2),
                            Text('Back',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600))
                          ])),
                    if (_stage == 1)
                      TextButton(
                          onPressed: _selectedCount == 0
                              ? null
                              : () => setState(() => _stage = 2),
                          style: TextButton.styleFrom(
                              foregroundColor: _transferBlue,
                              disabledForegroundColor: const Color(0xffb6b6b6),
                              padding: EdgeInsets.zero),
                          child: const Row(children: [
                            Text('TRANSFER TO',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                            Icon(Icons.chevron_right, size: 20)
                          ])),
                    if (_stage == 3)
                      Flexible(
                          child: GestureDetector(
                        onDoubleTap: !_canSubmit ? null : _showPending,
                        onLongPress: !_canSubmit
                            ? null
                            : () async {
                                if (await _showTransferConfirmationDialog() &&
                                    mounted) {
                                  await _handleTransferSubmission();
                                }
                              },
                        child: SizedBox(
                            height: 50,
                            child: FilledButton(
                              onPressed:
                                  _canSubmit ? _handleTransferSubmission : null,
                              style: FilledButton.styleFrom(
                                  backgroundColor: _transferBlue,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      const Color(0xffb9ccef),
                                  disabledForegroundColor:
                                      const Color(0xffdce4f4),
                                  shape: const RoundedRectangleBorder(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16)),
                              child: _isSubmittingTransfer
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white))
                                  : Text(
                                      'Transfer $_selectedCount ${_selectedCount == 1 ? 'Ticket' : 'Tickets'}',
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600)),
                            )),
                      )),
                  ],
                ))),
      );

  void _showPending() {
    final navigatorContext = Navigator.of(context).context;
    Navigator.of(context).pop();
    AwesomeDialog(
            context: navigatorContext,
            headerAnimationLoop: false,
            animType: AnimType.bottomSlide,
            dialogType: DialogType.noHeader,
            body: const TicketTransferPendinglModal())
        .show();
  }

  Future<void> _handleTransferSubmission() async {
    if (_isSubmittingTransfer) {
      return;
    }

    setState(() {
      _isSubmittingTransfer = true;
    });

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) {
      return;
    }

    if (widget.onTransferSubmitted != null) {
      await widget.onTransferSubmitted!();
      return;
    }

    final navigatorContext = Navigator.of(context).context;
    Navigator.of(context).pop();
    if (!navigatorContext.mounted) return;
    AwesomeDialog(
      context: navigatorContext,
      headerAnimationLoop: false,
      animType: AnimType.bottomSlide,
      dialogType: DialogType.noHeader,
      body: const TicketTransferSuccessfullModal(),
    ).show();
  }

  Future<bool> _showTransferConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return TransferLightTheme(
            child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            width: 330,
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2B72E5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 38,
                    color: Color(0xFF2B72E5),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Do you really want to transfer the ticket(s) to this recipient?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A4A4A),
                    height: 1.32,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 1, 91, 194),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
      },
    );

    return result ?? false;
  }
}
