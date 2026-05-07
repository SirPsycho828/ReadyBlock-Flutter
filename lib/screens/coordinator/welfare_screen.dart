import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/welfare_provider.dart';
import '../../providers/locale_provider.dart';
import '../../models/welfare_check.dart';
import '../../widgets/readyblock_theme.dart';
import '../../widgets/status_badge.dart';

class WelfareScreen extends StatelessWidget {
  const WelfareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final welfare = context.watch<WelfareProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(locale.t('coordinator.welfareChecks'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _WelfareSection(title: locale.t('welfare.needsHelp'), checks: welfare.needHelp, type: 'alert'),
          _WelfareSection(title: locale.t('welfare.needsCheckIn'), checks: welfare.needCheckIn, type: 'caution'),
          _WelfareSection(title: locale.t('welfare.noStatus'), checks: welfare.noStatus, type: 'neutral'),
          _WelfareSection(title: locale.t('welfare.safe'), checks: welfare.safe, type: 'safe'),
        ],
      ),
    );
  }
}

class _WelfareSection extends StatelessWidget {
  final String title;
  final List<WelfareCheck> checks;
  final String type;

  const _WelfareSection({
    required this.title,
    required this.checks,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(
        children: [
          Text(title),
          const SizedBox(width: 8),
          StatusBadge(label: '${checks.length}', type: type),
        ],
      ),
      initiallyExpanded: type == 'alert' || type == 'caution',
      children: checks
          .map((c) => ListTile(
                leading: Icon(
                  c.hasVulnerableMembers ? Icons.priority_high : Icons.home,
                  color: c.hasVulnerableMembers ? ReadyBlockColors.statusCaution : null,
                ),
                title: Text(c.address ?? 'Unknown address'),
                subtitle: Text(c.statusLabel),
              ))
          .toList(),
    );
  }
}
