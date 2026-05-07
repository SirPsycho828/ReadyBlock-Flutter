import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/household.dart';
import '../../models/neighborhood.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';
import '../resident/im_okay_screen.dart';

class ResidentDashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const ResidentDashboardScreen({super.key, this.onSwitchTab});

  @override
  State<ResidentDashboardScreen> createState() =>
      _ResidentDashboardScreenState();
}

class _ResidentDashboardScreenState extends State<ResidentDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;
  final Map<int, Animation<double>> _fadeAnims = {};
  final Map<int, Animation<Offset>> _slideAnims = {};

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  Animation<double> _fadeFor(int index) {
    return _fadeAnims.putIfAbsent(index, () {
      final start = (index * 0.08).clamp(0.0, 0.7);
      final end = (start + 0.35).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _staggerController,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
  }

  Animation<Offset> _slideFor(int index) {
    return _slideAnims.putIfAbsent(index, () {
      final start = (index * 0.08).clamp(0.0, 0.7);
      final end = (start + 0.35).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0, 0.06),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _staggerController,
        curve: Interval(start, end, curve: Curves.easeOut),
      ));
    });
  }

  Widget _animated(int index, Widget child) {
    return FadeTransition(
      opacity: _fadeFor(index),
      child: SlideTransition(position: _slideFor(index), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final householdProv = context.watch<HouseholdProvider>();
    final household = householdProv.current;
    final resources = householdProv.resources;
    final allResources = householdProv.allResources;
    final allSkills = householdProv.allSkills;
    final contacts = householdProv.contacts;
    final user = auth.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayName =
        user?.displayName ?? user?.email.split('@').first ?? '';

    if (neighborhood == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: isDark
                      ? ReadyBlockColors.signalTeal
                      : ReadyBlockColors.blockTeal,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                locale.t('general.loading'),
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Setup progress calculation
    final hasAddress = household?.address != null && household!.address!.isNotEmpty;
    final hasProfile = household?.profileComplete ?? false;
    final hasContacts = contacts.isNotEmpty;
    final hasResources = resources.isNotEmpty;
    final setupSteps = [hasAddress, hasProfile, hasContacts, hasResources];
    final completedSteps = setupSteps.where((s) => s).length;
    final setupComplete = completedSteps == setupSteps.length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _animated(0, _Header(
                displayName: displayName,
                neighborhoodName: neighborhood.name,
                isDark: isDark,
                locale: locale,
              )),
              const SizedBox(height: 24),
              _animated(1, neighborhood.emergencyMode
                  ? _EmergencyBanner(eventName: neighborhood.emergencyEventName, locale: locale)
                  : _ImOkayHero(locale: locale)),
              const SizedBox(height: 24),
              _animated(2, _ReadinessCard(
                score: neighborhood.preparednessScore,
                isDark: isDark,
                locale: locale,
              )),
              if (!setupComplete) ...[
                const SizedBox(height: 20),
                _animated(3, _SetupProgress(
                  completedSteps: completedSteps,
                  totalSteps: setupSteps.length,
                  hasAddress: hasAddress,
                  hasProfile: hasProfile,
                  hasContacts: hasContacts,
                  hasResources: hasResources,
                  isDark: isDark,
                  onSwitchTab: widget.onSwitchTab,
                  locale: locale,
                )),
              ],
              const SizedBox(height: 20),
              _animated(4, _QuickActionsGrid(
                household: household,
                isDark: isDark,
                onSwitchTab: widget.onSwitchTab,
                locale: locale,
              )),
              const SizedBox(height: 20),
              _animated(5, _NeighborhoodStats(
                neighborhood: neighborhood,
                resourceCount: allResources.length,
                skillCount: allSkills.length,
                isDark: isDark,
                locale: locale,
              )),
              const SizedBox(height: 20),
              _animated(6, _ResourceInventory(
                resources: resources,
                isDark: isDark,
                locale: locale,
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HEADER
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  final String displayName;
  final String neighborhoodName;
  final bool isDark;
  final LocaleProvider locale;

  const _Header({
    required this.displayName,
    required this.neighborhoodName,
    required this.isDark,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${locale.t('dashboard.welcome')} $displayName',
          style: GoogleFonts.dmSerifDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark
                ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
                : ReadyBlockColors.blockTeal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_rounded,
                  size: 14,
                  color: isDark
                      ? ReadyBlockColors.signalTeal
                      : ReadyBlockColors.blockTeal),
              const SizedBox(width: 4),
              Text(
                neighborhoodName,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? ReadyBlockColors.signalTeal
                      : ReadyBlockColors.blockTeal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// EMERGENCY BANNER
// ---------------------------------------------------------------------------
class _EmergencyBanner extends StatelessWidget {
  final String? eventName;
  final LocaleProvider locale;
  const _EmergencyBanner({this.eventName, required this.locale});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE05C3A), Color(0xFFD4432A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ReadyBlockColors.coral.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(locale.t('emergency.active'),
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    if (eventName != null) ...[
                      const SizedBox(height: 2),
                      Text(eventName!,
                          style: GoogleFonts.dmSans(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ImOkayScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ReadyBlockColors.coral,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
                textStyle: GoogleFonts.dmSans(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
              icon: const Icon(Icons.shield_rounded, size: 20),
              label: Text(locale.t('imOkay.button')),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// I'M OKAY HERO
// ---------------------------------------------------------------------------
class _ImOkayHero extends StatelessWidget {
  final LocaleProvider locale;
  const _ImOkayHero({required this.locale});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const ImOkayScreen())),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D9B83), Color(0xFF1D6B6B), Color(0xFF1D5C5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: ReadyBlockColors.blockTeal.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Text(locale.t('imOkay.button'),
                style: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                )),
            const Spacer(),
            Icon(Icons.arrow_forward_rounded,
                color: Colors.white.withValues(alpha: 0.7), size: 22),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BLOCK READINESS CARD
// ---------------------------------------------------------------------------
class _ReadinessCard extends StatelessWidget {
  final double score;
  final bool isDark;
  final LocaleProvider locale;

  const _ReadinessCard({required this.score, required this.isDark, required this.locale});

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.7)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.65);
    final scoreColor =
        isDark ? ReadyBlockColors.amber400 : ReadyBlockColors.blockTeal;
    final percentColor = isDark
        ? ReadyBlockColors.amber400.withValues(alpha: 0.5)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.5);
    final trackColor = isDark
        ? const Color(0xFF0A2626)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [Color(0xFF0F3D3D), Color(0xFF143F3A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  ReadyBlockColors.morningMist.withValues(alpha: 0.7),
                  ReadyBlockColors.teal50,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? ReadyBlockColors.signalTeal.withValues(alpha: 0.15)
              : ReadyBlockColors.blockTeal.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : ReadyBlockColors.blockTeal.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locale.t('dashboard.blockReadiness'),
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: labelColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _readinessLabel(score, locale),
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: labelColor.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${val.round()}',
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 44,
                        height: 1,
                        color: scoreColor,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '%',
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 20,
                          color: percentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (score / 100).clamp(0.02, 1.0)),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: val,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    ReadyBlockColors.signalTeal,
                                    ReadyBlockColors.amber400,
                                  ]
                                : [
                                    ReadyBlockColors.blockTeal,
                                    ReadyBlockColors.statusSafe,
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _readinessLabel(double score, LocaleProvider locale) {
    if (score >= 80) return locale.t('dashboard.excellent');
    if (score >= 60) return locale.t('dashboard.goodProgress');
    if (score >= 40) return locale.t('dashboard.gettingStarted');
    if (score >= 20) return locale.t('dashboard.needsAttention');
    return locale.t('dashboard.justBeginning');
  }
}

// ---------------------------------------------------------------------------
// SETUP PROGRESS
// ---------------------------------------------------------------------------
class _SetupProgress extends StatelessWidget {
  final int completedSteps;
  final int totalSteps;
  final bool hasAddress;
  final bool hasProfile;
  final bool hasContacts;
  final bool hasResources;
  final bool isDark;
  final ValueChanged<int>? onSwitchTab;
  final LocaleProvider locale;

  const _SetupProgress({
    required this.completedSteps,
    required this.totalSteps,
    required this.hasAddress,
    required this.hasProfile,
    required this.hasContacts,
    required this.hasResources,
    required this.isDark,
    this.onSwitchTab,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSteps > 0 ? completedSteps / totalSteps : 0.0;
    final cardBg = isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.4)
        : Colors.white;
    final borderColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);
    final labelColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.7)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.65);
    final accentColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;

    final steps = [
      (locale.t('dashboard.setupAddress'), hasAddress, Icons.home_rounded),
      (locale.t('dashboard.setupProfile'), hasProfile, Icons.person_rounded),
      (locale.t('dashboard.setupContacts'), hasContacts, Icons.contacts_rounded),
      (locale.t('dashboard.setupResources'), hasResources, Icons.inventory_2_rounded),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: ReadyBlockColors.blockTeal.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                locale.t('dashboard.setupProgress'),
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: labelColor,
                ),
              ),
              const Spacer(),
              Text(
                '$completedSteps/$totalSteps',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child: Stack(
                  children: [
                    Container(
                      color: isDark
                          ? const Color(0xFF0A2626)
                          : ReadyBlockColors.blockTeal.withValues(alpha: 0.08),
                    ),
                    FractionallySizedBox(
                      widthFactor: val.clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accentColor,
                              ReadyBlockColors.statusSafe,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...steps.map((step) {
            final (label, done, icon) = step;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: done
                          ? accentColor
                          : (isDark
                              ? const Color(0xFF0A2626)
                              : ReadyBlockColors.blockTeal
                                  .withValues(alpha: 0.08)),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : icon,
                      size: 14,
                      color: done
                          ? Colors.white
                          : (isDark
                              ? ReadyBlockColors.signalTeal
                                  .withValues(alpha: 0.4)
                              : ReadyBlockColors.blockTeal
                                  .withValues(alpha: 0.3)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: done ? FontWeight.w500 : FontWeight.w400,
                      color: done
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.45),
                      decoration:
                          done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// QUICK ACTIONS GRID
// ---------------------------------------------------------------------------
class _QuickActionsGrid extends StatelessWidget {
  final Household? household;
  final bool isDark;
  final ValueChanged<int>? onSwitchTab;
  final LocaleProvider locale;

  const _QuickActionsGrid({
    required this.household,
    required this.isDark,
    this.onSwitchTab,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.people_rounded, locale.t('dashboard.myHousehold'),
          household != null
              ? '${household!.memberCount} ${locale.t('dashboard.members')}'
              : locale.t('dashboard.notSetUp'),
          2),
      (Icons.inventory_2_rounded, locale.t('dashboard.resources'),
          locale.t('dashboard.manageSupplies'), 2),
      (Icons.map_rounded, locale.t('dashboard.map'),
          locale.t('dashboard.viewNeighborhood'), 1),
      (Icons.description_rounded, locale.t('dashboard.plans'),
          locale.t('dashboard.emergencyPlans'), 3),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.05,
      children: actions.map((action) {
        final (icon, label, description, tabIndex) = action;
        return _QuickActionCard(
          icon: icon,
          label: label,
          description: description,
          isDark: isDark,
          onTap: () => onSwitchTab?.call(tabIndex),
        );
      }).toList(),
    );
  }
}

class _QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String description;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.45)
        : Colors.white;
    final borderColor = widget.isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);
    final iconBg = widget.isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.07);
    final iconColor = widget.isDark
        ? ReadyBlockColors.signalTeal
        : ReadyBlockColors.blockTeal;
    final chevronColor = widget.isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.25)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.2);

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressController.reverse(),
        child: Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: widget.isDark
                ? []
                : [
                    BoxShadow(
                      color:
                          ReadyBlockColors.blockTeal.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 14),
              Text(
                widget.label,
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.description,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.45),
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.chevron_right_rounded,
                      size: 16, color: chevronColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// NEIGHBORHOOD STATS
// ---------------------------------------------------------------------------
class _NeighborhoodStats extends StatelessWidget {
  final Neighborhood neighborhood;
  final int resourceCount;
  final int skillCount;
  final bool isDark;
  final LocaleProvider locale;

  const _NeighborhoodStats({
    required this.neighborhood,
    required this.resourceCount,
    required this.skillCount,
    required this.isDark,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.4)
        : Colors.white;
    final borderColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);
    final labelColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.7)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.65);
    final tealColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final amberColor =
        isDark ? ReadyBlockColors.amber400 : ReadyBlockColors.statusCaution;

    final stats = [
      ('${neighborhood.registeredCount}', locale.t('dashboard.households'),
          Theme.of(context).colorScheme.onSurface, Icons.home_rounded),
      ('${neighborhood.preparednessScore.round()}%', locale.t('dashboard.readiness'),
          tealColor, Icons.shield_rounded),
      ('$resourceCount', locale.t('dashboard.resources'), amberColor, Icons.inventory_2_rounded),
      ('$skillCount', locale.t('dashboard.skills'),
          Theme.of(context).colorScheme.onSurface, Icons.psychology_rounded),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: ReadyBlockColors.blockTeal.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale.t('dashboard.neighborhoodStatus'),
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: stats.map((stat) {
              final (value, label, color, icon) = stat;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 18, color: color),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      value,
                      style: GoogleFonts.dmSerifDisplay(
                        fontSize: 24,
                        height: 1,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// RESOURCE INVENTORY
// ---------------------------------------------------------------------------
class _ResourceInventory extends StatelessWidget {
  final List resources;
  final bool isDark;
  final LocaleProvider locale;

  const _ResourceInventory({required this.resources, required this.isDark, required this.locale});

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.7)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.65);
    final cardBg = isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.4)
        : Colors.white;
    final borderColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);

    // Resource types matching web app
    final types = [
      ('medical', locale.t('resource.type.medical'), Icons.favorite_rounded, const Color(0xFFEF4444)),
      ('power', locale.t('resource.type.power'), Icons.bolt_rounded, const Color(0xFFF59E0B)),
      ('water', locale.t('resource.type.water'), Icons.water_drop_rounded, const Color(0xFF3B82F6)),
      ('food', locale.t('resource.type.food'), Icons.restaurant_rounded, const Color(0xFFF97316)),
      ('shelter', locale.t('resource.type.shelter'), Icons.home_rounded, ReadyBlockColors.blockTeal),
      ('tools', locale.t('resource.type.tools'), Icons.build_rounded, const Color(0xFF6B7280)),
      ('communications', locale.t('resource.type.communications'), Icons.radio_rounded, const Color(0xFF8B5CF6)),
    ];

    // Count resources by type
    final counts = <String, int>{};
    for (final r in resources) {
      final type = (r.type as String).toLowerCase();
      counts[type] = (counts[type] ?? 0) + 1;
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: ReadyBlockColors.blockTeal.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale.t('dashboard.resourceInventory'),
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 8,
            childAspectRatio: 0.72,
            children: types.map((type) {
              final (key, label, icon, color) = type;
              final count = counts[key] ?? 0;
              final hasItems = count > 0;
              final displayColor = hasItems
                  ? color
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.15)
                      : ReadyBlockColors.blockTeal.withValues(alpha: 0.15));
              final countColor = hasItems
                  ? (isDark ? ReadyBlockColors.amber400 : color)
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.25);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: displayColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 22, color: displayColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$count',
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 20,
                      height: 1,
                      color: countColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.4),
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
