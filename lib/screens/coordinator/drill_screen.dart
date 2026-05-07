import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/locale_provider.dart';

class DrillScreen extends StatefulWidget {
  const DrillScreen({super.key});

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final emergency = context.watch<EmergencyProvider>();
    final isEmergency = neighborhood?.emergencyMode ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(locale.t('coordinator.drillMode'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isEmergency
            ? Center(
                child: Text(locale.t('coordinator.drillsDisabled'),
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center),
              )
            : emergency.isDrillActive
                ? _buildActive(context, emergency)
                : _buildInactive(context),
      ),
    );
  }

  Widget _buildActive(BuildContext context, EmergencyProvider emergency) {
    final locale = context.watch<LocaleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Theme.of(context).colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text(locale.t('coordinator.drillActive'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(emergency.activeDrill?.name ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _loading ? null : _endDrill,
          icon: const Icon(Icons.stop),
          label: Text(locale.t('coordinator.endDrill')),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ],
    );
  }

  Widget _buildInactive(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text(locale.t('coordinator.startDrill'),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center),
        const SizedBox(height: 32),
        TextField(
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: locale.t('coordinator.drillName'),
            hintText: locale.t('coordinator.drillNameHint'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading ? null : _startDrill,
          icon: const Icon(Icons.play_arrow),
          label: Text(locale.t('coordinator.startDrillButton')),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
        ),
      ],
    );
  }

  Future<void> _startDrill() async {
    if (_nameCtrl.text.isEmpty) return;
    final user = context.read<AuthProvider>().user;
    if (user?.neighborhoodId == null) return;
    setState(() => _loading = true);
    await context.read<EmergencyProvider>().startDrill(
          neighborhoodId: user!.neighborhoodId!,
          name: _nameCtrl.text,
          startedBy: user.uid,
        );
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _endDrill() async {
    setState(() => _loading = true);
    await context.read<EmergencyProvider>().endDrill();
    if (mounted) setState(() => _loading = false);
  }
}
