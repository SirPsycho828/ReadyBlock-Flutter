import 'package:flutter/material.dart';
import 'readyblock_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final String type; // safe, alert, caution, neutral

  const StatusBadge({super.key, required this.label, this.type = 'neutral'});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (type) {
      'safe' => (ReadyBlockColors.teal100, ReadyBlockColors.blockTeal),
      'alert' => (const Color(0xFFFEE2E2), ReadyBlockColors.coral),
      'caution' => (const Color(0xFFFEF3C7), ReadyBlockColors.amber500),
      _ => (const Color(0xFFF3F4F6), ReadyBlockColors.statusNeutral),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
