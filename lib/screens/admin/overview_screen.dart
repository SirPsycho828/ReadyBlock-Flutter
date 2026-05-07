import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final neighborhoods = context.watch<NeighborhoodProvider>().allNeighborhoods;
    final totalHouseholds = neighborhoods.fold<int>(0, (s, n) => s + n.householdCount);
    final avgReadiness = neighborhoods.isEmpty
        ? 0.0
        : neighborhoods.fold<double>(0, (s, n) => s + n.preparednessScore) / neighborhoods.length;
    final activeEmergencies = neighborhoods.where((n) => n.emergencyMode).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.location_city, label: locale.t('admin.totalNeighborhoods'), value: '${neighborhoods.length}'),
            ))),
            const SizedBox(width: 8),
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.home, label: locale.t('admin.totalHouseholds'), value: '$totalHouseholds'),
            ))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(icon: Icons.verified_user, label: locale.t('admin.avgReadiness'), value: '${avgReadiness.round()}%'),
            ))),
            const SizedBox(width: 8),
            Expanded(child: Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatCard(
                icon: Icons.warning_amber,
                label: locale.t('admin.emergencies'),
                value: '$activeEmergencies',
                iconColor: activeEmergencies > 0 ? Colors.red : null,
              ),
            ))),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeader(title: locale.t('admin.neighborhoods')),
        const SizedBox(height: 8),
        ...neighborhoods.map((n) => Card(
              child: ListTile(
                title: Text(n.name),
                subtitle: Text('${n.householdCount} ${locale.t('dashboard.households').toLowerCase()}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusBadge(
                      label: '${n.preparednessScore.round()}%',
                      type: n.preparednessScore >= 70 ? 'safe' : n.preparednessScore >= 40 ? 'caution' : 'alert',
                    ),
                    if (n.emergencyMode) ...[
                      const SizedBox(width: 8),
                      StatusBadge(label: locale.t('emergency.active').toUpperCase(), type: 'alert'),
                    ],
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
