import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/api/generated/collectors/models/my_collector.dart';
import 'package:kito/api/generated/pickup_codes/models/create_pickup_code_request.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/sa_time.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/core/widgets/kito_button.dart';

/// Asks who collects, and when.
class NewPickupCode extends ConsumerStatefulWidget {
  const new({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<NewPickupCode> createState() => _NewPickupCodeState();
}

class _NewPickupCodeState extends ConsumerState<NewPickupCode> {
  String? _collectorId; // null means "me"
  late final DateTime _today;
  late DateTime _date;
  TimeOfDay _from = const TimeOfDay(hour: 15, minute: 0);
  TimeOfDay _until = const TimeOfDay(hour: 18, minute: 0);

  @override
  void initState() {
    super.initState();
    // Today in South Africa, whatever the phone's time zone says
    final now = toSaTime(DateTime.now());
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
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<TimeOfDay> _pickTime(TimeOfDay current) async =>
      await showTimePicker(context: context, initialTime: current) ?? current;

    bool _isLoading = false;

  Future<void> _create() async {
    int minutes(TimeOfDay t) => t.hour * 60 + t.minute;
    final messenger = ScaffoldMessenger.of(context);
    if (minutes(_until) <= minutes(_from)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('The window must end after it starts.')),
      );
      return;
    }

    String two(int n) => n.toString().padLeft(2, '0');
    String clock(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

    setState(() => _isLoading = true); // stops a second tap making a second code
    try {
      final code = await ApiClient(ref.read(dioProvider))
          .pickupCodes
          .postApiV1PickupCodes(
            body: CreatePickupCodeRequest(
              childId: widget.childId,
              collectorId: _collectorId,
              date: '${_date.year}-${two(_date.month)}-${two(_date.day)}',
              from: clock(_from),
              until: clock(_until),
            ),
          );
      if (!mounted) return;

      // Temporary, until step 5 saves the code
      final child = ref
          .read(meProvider)
          .value
          ?.children
          .where((c) => c.id == widget.childId)
          .firstOrNull;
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
    } on DioException catch (e) {
      final data = e.response?.data;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            data is Map ? '${data['detail']}' : 'Could not create the code',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only people who are allowed to receive a code
    final collectors = [
      for (final c
          in ref.watch(meProvider).value?.collectors ?? const <MyCollector>[])
        if (c.status == 'Accepted' || c.status == 'EmailOnly') c,
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const KitoAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'New pickup code',
            style: TextStyle(
              color: AppColors.night,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            initialValue: _collectorId,
            decoration: const InputDecoration(labelText: 'Who is collecting?'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Me')),
              for (final c in collectors)
                DropdownMenuItem(
                  value: c.id,
                  child: Text('${c.firstName} ${c.lastName}'),
                ),
            ],
            onChanged: (id) => setState(() => _collectorId = id),
          ),
          ListTile(
            title: const Text('Day'),
            subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(_date)),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickDate,
          ),
          ListTile(
            title: const Text('From'),
            subtitle: Text(_from.format(context)),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final time = await _pickTime(_from);
              if (mounted) setState(() => _from = time);
            },
          ),
          ListTile(
            title: const Text('Until'),
            subtitle: Text(_until.format(context)),
            trailing: const Icon(Icons.schedule),
            onTap: () async {
              final time = await _pickTime(_until);
              if (mounted) setState(() => _until = time);
            },
          ),
          const SizedBox(height: 24),
         KitoButton(label: 'Create code', isLoading: _isLoading, onPressed: _create),
        ],
      ),
    );
  }
}