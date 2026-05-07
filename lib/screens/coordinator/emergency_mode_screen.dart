import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/neighborhood.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';

class EmergencyModeScreen extends StatefulWidget {
  const EmergencyModeScreen({super.key});

  @override
  State<EmergencyModeScreen> createState() => _EmergencyModeScreenState();
}

class _EmergencyModeScreenState extends State<EmergencyModeScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final isActive = neighborhood?.emergencyMode ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(locale.t('coordinator.emergencyMode'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isActive ? _buildActive(context, neighborhood!) : _buildInactive(context),
      ),
    );
  }

  Widget _buildActive(BuildContext context, Neighborhood neighborhood) {
    final locale = context.watch<LocaleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: ReadyBlockColors.coral,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.warning_amber, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                Text(locale.t('coordinator.emergencyActive'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text(neighborhood.emergencyEventName ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _loading ? null : () => _toggleEmergency(false),
          icon: const Icon(Icons.cancel),
          label: Text(locale.t('coordinator.endEmergency')),
          style: OutlinedButton.styleFrom(
            foregroundColor: ReadyBlockColors.coral,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildInactive(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.shield, size: 64, color: ReadyBlockColors.statusSafe),
        const SizedBox(height: 16),
        Text(locale.t('coordinator.noActiveEmergency'),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center),
        const SizedBox(height: 32),
        TextField(
          controller: _nameCtrl,
          decoration: InputDecoration(
            labelText: locale.t('coordinator.eventName'),
            hintText: locale.t('coordinator.eventNameHint'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _loading || _nameCtrl.text.isEmpty ? null : () => _toggleEmergency(true),
          icon: const Icon(Icons.warning_amber),
          label: Text(locale.t('coordinator.activateEmergency')),
          style: FilledButton.styleFrom(
            backgroundColor: ReadyBlockColors.coral,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleEmergency(bool activate) async {
    setState(() => _loading = true);
    final uid = context.read<AuthProvider>().user?.uid;
    await context.read<NeighborhoodProvider>().toggleEmergency(
          activate: activate,
          eventName: _nameCtrl.text,
          activatedBy: uid,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pop(context);
  }
}
