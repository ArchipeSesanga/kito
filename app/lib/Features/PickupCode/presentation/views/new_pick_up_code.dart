import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/PickupCode/data/pickup_code_repository.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/add/providers/my_delegates_provider.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// Asks who collects, and when.
///
/// The screen opens when you tap a child under "My children". You choose a
/// person, a day and a time window, and the API makes a pickup code for them.
class NewPickupCode extends ConsumerStatefulWidget {
  const new({super.key, required this.childId});

  /// Which child the code is for. The router takes it from the URL.
  final String childId;

  @override
  ConsumerState<NewPickupCode> createState() => _NewPickupCodeState();
}

class _NewPickupCodeState extends ConsumerState<NewPickupCode> {
  // What the person has chosen so far
  String? _collectorId; // null means "me". "String?" may hold null
  // "late" means: no value yet, but initState sets it before it is used
  late final DateTime _today; // "final": set once, never changed
  late DateTime _date;
  // The window starts as 15:00 to 18:00
  TimeOfDay _from = const TimeOfDay(hour: 15, minute: 0);
  TimeOfDay _until = const TimeOfDay(hour: 18, minute: 0);

  // Runs once, when the screen is first opened
  @override
  void initState() {
    super.initState();
    //request new delegate list every time the screen opens
    ref.invalidate(myDelegatesProvider);

    // Today in South Africa, whatever the phone's time zone says
    final now = toSaTime(ref.read(clockProvider)());
    _today = DateTime(now.year, now.month, now.day);
    _date = _today;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 30)),
    );
    // "picked" is null if the calendar was closed without choosing.
    // "mounted" is false if this screen was closed while we waited.
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<TimeOfDay> _pickTime(TimeOfDay current) async =>
      await showTimePicker(context: context, initialTime: current) ?? current;

    // True while the API is creating the code
    bool _isLoading = false;

  /// Runs when "Create code" is tapped: check the times, call the API, then
  /// show the new code.
  Future<void> _create() async {
    // Turns a time into minutes since midnight, so two times can be compared
    int minutes(TimeOfDay time) => time.hour * 60 + time.minute;
    // Shows the small message bar. Fetched now, before any waiting
    final messenger = ScaffoldMessenger.of(context);
    if (minutes(_until) <= minutes(_from)) {
      messenger.showSnackBar(
        SnackBar(content: Text(t.pickupCode.endAfterStart)),
      );
      return;
    }

    final end = fromSaTime(
      _date.year,
      _date.month,
      _date.day,
      _until.hour,
      _until.minute,
    );
    if (!end.isAfter(ref.read(clockProvider)())) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t.pickupCode.timePassed,
          ),
        ),
      );
      return;
    }

    // The API wants text such as "09:05", so add the leading zero
    String two(int n) => n.toString().padLeft(2, '0');
    String clock(TimeOfDay time) => '${two(time.hour)}:${two(time.minute)}';

    setState(() => _isLoading = true); // stops a second tap making a second code
    // try: the normal path. catch: the API failed. finally: runs either way
    try {
      // ref.read gets a value once. Use it in taps, and ref.watch in build
      final code = await ref
          .read(pickupCodeRepositoryProvider)
          .create(
            CreatePickupCodeRequest(
              childId: widget.childId,
              collectorId: _collectorId,
              date: '${_date.year}-${two(_date.month)}-${two(_date.day)}',
              from: clock(_from),
              until: clock(_until),
            ),
          );
      if (!mounted) return;
      // The API has saved the code, so load the "To fetch" list again
      ref.invalidate(myPickupCodesProvider);

      // Temporary, until step 5 saves the code
      // Finds this child in my profile, to show their name on the code.
      // "?." stops early and gives null if the thing before it is null
      final child = ref
          .read(meProvider)
          .value
          ?.children
          .where((c) => c.id == widget.childId)
          .firstOrNull;
      // Opens the code on top of this screen, so "back" returns to the form
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PickUpCodeView(
            childName: child?.firstName ?? '',
            qrData: code.qrToken,
            backupCode: code.backupCode,
            validUntil: saClock(code.validUntil),
          ),
        ),
      );
    } on ApiError catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            apiErrorText(
              e,
              messages: {
                400: t.pickupCode.checkTimes,
                404: t.pickupCode.notFound,
                409: t.pickupCode.notAccepted,
              },
              fallback: t.pickupCode.createFailed,
            ),
          ),
        ),
      );
    } finally {
      // Turns the spinner off, whether it worked or not
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    // Only people who are allowed to receive a code: they accepted the
    // request, or they have no Kito account and get it by email
    final collectors = [
      for (final c
          in ref.watch(myDelegatesProvider).value ?? const <MyCollector>[])
        if (c.status == 'Accepted' || c.status == 'EmailOnly') c,
    ];

    return Scaffold(
      backgroundColor: white,
      appBar: const KitoAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            t.pickupCode.newCode,
            style: const TextStyle(
              color: night,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // The list of who can collect. "Me" comes first
          DropdownButtonFormField<String?>(
            initialValue: _collectorId,
            decoration: InputDecoration(labelText: t.pickupCode.whoCollects),
            items: [
              DropdownMenuItem(value: null, child: Text(t.pickupCode.me)),
              for (final c in collectors)
                DropdownMenuItem(
                  value: c.id,
                  child: Text('${c.firstName} ${c.lastName}'),
                ),
            ],
            onChanged: (id) => setState(() => _collectorId = id),
          ),
          // Three tappable rows. Each shows the choice and opens a picker
          ListTile(
            title: Text(t.pickupCode.day),
            subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(_date)),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickDate,
          ),
          ListTile(
            title: Text(t.pickupCode.from),
            subtitle: Text(_from.format(context)),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final time = await _pickTime(_from);
              if (mounted) setState(() => _from = time);
            },
          ),
          ListTile(
            title: Text(t.pickupCode.until),
            subtitle: Text(_until.format(context)),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final time = await _pickTime(_until);
              if (mounted) setState(() => _until = time);
            },
          ),
          const SizedBox(height: 24),
          // Shows a spinner while _isLoading is true
         KitoButton(label: t.pickupCode.create, isLoading: _isLoading, onPressed: _create),
        ],
      ),
    );
  }
}