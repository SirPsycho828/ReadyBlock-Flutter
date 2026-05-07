import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rally_point.dart';
import '../providers/locale_provider.dart';
import 'section_header.dart';

class RallyPointCard extends StatelessWidget {
  final RallyPoint rallyPoint;
  final bool showSupplies;

  const RallyPointCard({
    super.key,
    required this.rallyPoint,
    this.showSupplies = true,
  });

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: locale.t('map.primaryRallyPoint')),
            const SizedBox(height: 8),
            Text(
              rallyPoint.name,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (rallyPoint.description != null) ...[
              const SizedBox(height: 4),
              Text(rallyPoint.description!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (showSupplies && rallyPoint.supplies.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: rallyPoint.supplies
                    .map((s) => Chip(
                          label: Text('${s.name}: ${s.quantity}',
                              style: const TextStyle(fontSize: 12)),
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
