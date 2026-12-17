import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

/// Shows one of my pickup codes, looked up by its id.
class MyCodeView extends ConsumerWidget {
  const new({super.key, required this.codeId});

  final String codeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final codes = ref.watch(myPickupCodesProvider);
    final code = codes.value?.where((c) => c.id == codeId).firstOrNull;
    if (code != null) {
      return PickUpCodeView(
        childName: code.childFirstName,
        qrData: code.qrToken,
        backupCode: code.backupCode,
        validUntil: saClock(code.validUntil),
      );
    }

    return Scaffold(
      backgroundColor: night,
      appBar: const KitoAppBar(),
      body: Center(
        child: codes.isLoading
            ? const CircularProgressIndicator()
            : Text(
                codes.hasError
                    ? t.pickupCode.couldNotLoad
                    : t.pickupCode.noLongerUsable,
                style: const TextStyle(color: white),
              ),
      ),
    );
  }
}
