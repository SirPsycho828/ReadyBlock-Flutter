import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';
import '../../widgets/rally_point_card.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final locale = context.watch<LocaleProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tealColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final mutedColor = textColor.withValues(alpha: 0.55);
    final cardBg = isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.4)
        : Colors.white;
    final borderColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);

    final scenarios = [
      (locale.t('plans.fire'), Icons.local_fire_department_rounded, ReadyBlockColors.coral),
      (locale.t('plans.flood'), Icons.water_rounded, const Color(0xFF3B82F6)),
      (locale.t('plans.earthquake'), Icons.landscape_rounded, const Color(0xFFF59E0B)),
      (locale.t('plans.powerOutage'), Icons.power_off_rounded, const Color(0xFF6B7280)),
    ];

    final stepsMap = {
      locale.t('plans.fire'): [
        locale.t('plans.fire.1'), locale.t('plans.fire.2'), locale.t('plans.fire.3'),
        locale.t('plans.fire.4'), locale.t('plans.fire.5'),
      ],
      locale.t('plans.flood'): [
        locale.t('plans.flood.1'), locale.t('plans.flood.2'),
        locale.t('plans.flood.3'), locale.t('plans.flood.4'), locale.t('plans.flood.5'),
      ],
      locale.t('plans.earthquake'): [
        locale.t('plans.earthquake.1'), locale.t('plans.earthquake.2'),
        locale.t('plans.earthquake.3'), locale.t('plans.earthquake.4'),
        locale.t('plans.earthquake.5'),
      ],
      locale.t('plans.powerOutage'): [
        locale.t('plans.powerOutage.1'), locale.t('plans.powerOutage.2'),
        locale.t('plans.powerOutage.3'), locale.t('plans.powerOutage.4'),
        locale.t('plans.powerOutage.5'),
      ],
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            Text(
              locale.t('plans.title'),
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 28,
                fontWeight: FontWeight.w400,
                color: textColor,
              ),
            ),
            const SizedBox(height: 20),

            // Rally points
            if (neighborhood?.primaryRallyPoint != null) ...[
              RallyPointCard(rallyPoint: neighborhood!.primaryRallyPoint!),
              const SizedBox(height: 16),
            ],

            // Scenarios
            ...scenarios.map((s) {
              final (title, icon, color) = s;
              final steps = stepsMap[title] ?? [];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    title: Text(
                      title,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    iconColor: tealColor,
                    collapsedIconColor: mutedColor,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children: steps.asMap().entries.map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    color: tealColor.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${e.key + 1}',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: tealColor,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    e.value,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 14,
                                      color: mutedColor,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
