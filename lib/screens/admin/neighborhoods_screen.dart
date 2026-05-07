import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/readyblock_theme.dart';

class AdminNeighborhoodsScreen extends StatefulWidget {
  const AdminNeighborhoodsScreen({super.key});

  @override
  State<AdminNeighborhoodsScreen> createState() => _AdminNeighborhoodsScreenState();
}

class _AdminNeighborhoodsScreenState extends State<AdminNeighborhoodsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final neighborhoods = context.watch<NeighborhoodProvider>().allNeighborhoods;
    final filtered = _search.isEmpty
        ? neighborhoods
        : neighborhoods.where((n) =>
            n.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: locale.t('coordinator.searchByAddress'),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(locale.t('profile.name'))),
                DataColumn(label: Text(locale.t('dashboard.households')), numeric: true),
                DataColumn(label: Text(locale.t('dashboard.members')), numeric: true),
                DataColumn(label: Text(locale.t('dashboard.readiness'))),
                DataColumn(label: Text(locale.t('emergency.active'))),
              ],
              rows: filtered.map((n) => DataRow(
                color: n.emergencyMode
                    ? WidgetStateProperty.all(ReadyBlockColors.coral.withValues(alpha: 0.1))
                    : null,
                cells: [
                  DataCell(Text(n.name)),
                  DataCell(Text('${n.householdCount}')),
                  DataCell(Text('${n.registeredCount}')),
                  DataCell(StatusBadge(
                    label: '${n.preparednessScore.round()}%',
                    type: n.preparednessScore >= 70 ? 'safe' : n.preparednessScore >= 40 ? 'caution' : 'alert',
                  )),
                  DataCell(n.emergencyMode
                      ? StatusBadge(label: locale.t('emergency.active').toUpperCase(), type: 'alert')
                      : StatusBadge(label: locale.t('coordinator.noEmergency'), type: 'safe')),
                ],
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
