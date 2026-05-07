import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/locale_provider.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final households = context.watch<HouseholdProvider>().neighborhoodHouseholds;
    final filtered = _search.isEmpty
        ? households
        : households.where((h) =>
            (h.address ?? '').toLowerCase().contains(_search.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: Text(locale.t('coordinator.members'))),
      body: Column(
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
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final h = filtered[i];
                return ListTile(
                  leading: const Icon(Icons.home),
                  title: Text(h.address ?? locale.t('coordinator.noAddress')),
                  subtitle: Text('${h.memberCount} ${locale.t("dashboard.members")}'),
                  trailing: h.hasVulnerableMembers
                      ? const Icon(Icons.priority_high, color: Colors.amber)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
