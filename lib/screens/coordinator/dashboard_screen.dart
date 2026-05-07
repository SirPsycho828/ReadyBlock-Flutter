import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';
import 'emergency_mode_screen.dart';
import 'welfare_screen.dart';
import 'drill_screen.dart';

class CoordinatorDashboardScreen extends StatelessWidget {
  const CoordinatorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final emergency = context.watch<EmergencyProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(locale.t('coordinator.title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                neighborhood?.emergencyMode == true ? Icons.warning : Icons.shield,
                color: neighborhood?.emergencyMode == true
                    ? ReadyBlockColors.coral
                    : ReadyBlockColors.statusSafe,
              ),
              title: Text(neighborhood?.emergencyMode == true
                  ? locale.t('coordinator.emergencyActive')
                  : locale.t('coordinator.noEmergency')),
              subtitle: neighborhood?.emergencyMode == true
                  ? Text(neighborhood!.emergencyEventName ?? '')
                  : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EmergencyModeScreen())),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.health_and_safety),
              title: Text(locale.t('coordinator.welfareChecks')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const WelfareScreen())),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer),
              title: Text(emergency.isDrillActive ? locale.t('coordinator.drillActive') : locale.t('coordinator.runDrill')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DrillScreen())),
            ),
          ),
        ],
      ),
    );
  }
}
