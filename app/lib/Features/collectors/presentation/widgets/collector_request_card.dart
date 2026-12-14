import 'package:flutter/material.dart';
import 'package:kito/Features/collectors/presentation/widgets/sent_label.dart';
import 'package:kito/core/app_colors.dart';

/// A request to approve or decline: either to be someone's trusted collector,
/// or, when [childName] is given, to collect their child. Makes no API calls.
class CollectorRequestCard extends StatefulWidget {
  const new({
    super.key,
    required this.requesterName,
    required this.sentAt,
    required this.onApprove,
    required this.onDecline,
    this.childName,
    this.isBusy = false,
  });

  final String requesterName;
  final DateTime sentAt; // UTC, shown in South African time

  /// The child to collect. Null for a trusted collector request.
  final String? childName;

  /// Null disables the button.
  final VoidCallback? onApprove;
  final VoidCallback? onDecline;

  /// True while the answer is being sent.
  final bool isBusy;

  @override
  State<CollectorRequestCard> createState() => _CollectorRequestCardState();
}

class _CollectorRequestCardState extends State<CollectorRequestCard> {
  // Remembers which button was pressed, to put the spinner in it.
  bool _approvePressed = false;

  VoidCallback? _press(VoidCallback? action, {required bool approve}) {
    if (widget.isBusy || action == null) return null;
    return () {
      setState(() => _approvePressed = approve);
      action();
    };
  }

  Widget _label(String text, {required bool spinning}) {
    if (!spinning) return Text(text, textAlign: TextAlign.center);
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: AppColors.gatePurple,
        semanticsLabel: '$text in progress',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const minSize = Size.fromHeight(46);
    final child = widget.childName;
    final message = child == null
        ? 'wants to add you as a trusted collector'
        : 'asks you to collect $child';
    final semanticsLabel = child == null
        ? 'Request from ${widget.requesterName} to be a trusted collector'
        : 'Request from ${widget.requesterName} to collect $child';

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.mist,
                  foregroundColor: AppColors.muted,
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: widget.requesterName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(text: ' $message'),
                          ],
                        ),
                        style: const TextStyle(color: AppColors.night),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sentLabel(widget.sentAt, DateTime.now()),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _press(widget.onApprove, approve: true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gatePurple,
                      foregroundColor: AppColors.white,
                      minimumSize: minSize,
                      shape: const StadiumBorder(),
                    ),
                    child: _label(
                      'Approve',
                      spinning: widget.isBusy && _approvePressed,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _press(widget.onDecline, approve: false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.night,
                      side: const BorderSide(color: AppColors.night),
                      minimumSize: minSize,
                      shape: const StadiumBorder(),
                    ),
                    child: _label(
                      'Decline',
                      spinning: widget.isBusy && !_approvePressed,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
