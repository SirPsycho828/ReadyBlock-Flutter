import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/locale_provider.dart';
import '../../models/household.dart';
import '../../widgets/readyblock_theme.dart';

Map<String, String> _resourceTypeLabels(LocaleProvider locale) => {
  'medical': locale.t('resource.type.medical'),
  'power': locale.t('resource.type.power'),
  'water': locale.t('resource.type.water'),
  'food': locale.t('resource.type.food'),
  'shelter': locale.t('resource.type.shelter'),
  'tools': locale.t('resource.type.tools'),
  'communications': locale.t('resource.type.communications'),
};

Map<String, String> _skillCategoryLabels(LocaleProvider locale) => {
  'medical': locale.t('skill.category.medical'),
  'mechanical': locale.t('skill.category.mechanical'),
  'construction': locale.t('skill.category.construction'),
  'communications': locale.t('skill.category.communications'),
  'electrical': locale.t('skill.category.electrical'),
  'plumbing': locale.t('skill.category.plumbing'),
  'cooking': locale.t('skill.category.cooking'),
  'childcare': locale.t('skill.category.childcare'),
  'animalCare': locale.t('skill.category.animalCare'),
  'language': locale.t('skill.category.language'),
  'counseling': locale.t('skill.category.counseling'),
  'search_rescue': locale.t('skill.category.search_rescue'),
  'firefighting': locale.t('skill.category.firefighting'),
  'other': locale.t('skill.category.other'),
};

Map<String, String> _skillLevelLabels(LocaleProvider locale) => {
  'basic': locale.t('skill.level.basic'),
  'trained': locale.t('skill.level.trained'),
  'certified': locale.t('skill.level.certified'),
};

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = context.watch<LocaleProvider>();
    final user = context.watch<AuthProvider>().user;
    final householdProvider = context.watch<HouseholdProvider>();
    final household = householdProvider.current;
    final contacts = householdProvider.contacts;
    final resources = householdProvider.resources;
    final skills = householdProvider.skills;

    final primaryColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final bgColor =
        isDark ? ReadyBlockColors.stormDeep : ReadyBlockColors.paper;
    final cardBg = isDark ? const Color(0xFF1A3D3D) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final textPrimary = isDark ? Colors.white : ReadyBlockColors.teal900;
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : ReadyBlockColors.teal900.withValues(alpha: 0.55);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              locale.t('profile.title'),
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 28,
                fontWeight: FontWeight.w400,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // ── Household ──────────────────────────────────────────────
            _SectionCard(
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              icon: Icons.home_rounded,
              iconColor: primaryColor,
              title: locale.t('profile.household'),
              textPrimary: textPrimary,
              child: household != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          label: locale.t('profile.address'),
                          value: household.address ?? 'Not set',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: locale.t('profile.members'),
                          value:
                              '${household.adultCount} adults, ${household.childCount} children',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: locale.t('profile.pets'),
                          value: household.petCount > 0
                              ? '${household.petCount}${household.petType != null ? ' (${household.petType})' : ''}'
                              : 'None',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    )
                  : Text(
                      locale.t('profile.noHousehold'),
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: textSecondary,
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // ── Emergency Contacts ─────────────────────────────────────
            _SectionCard(
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              icon: Icons.phone_rounded,
              iconColor: primaryColor,
              title: locale.t('profile.emergencyContacts'),
              textPrimary: textPrimary,
              child: Column(
                children: [
                  ...contacts.map(
                    (contact) => _ListItem(
                      isDark: isDark,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      title: contact.name,
                      subtitle: contact.phone,
                      badges: const [],
                      onEdit: () => _showContactSheet(
                        context,
                        isDark: isDark,
                        existing: contact,
                      ),
                      onDelete: () {
                        if (user != null && contact.id != null) {
                          _confirmDelete(context, isDark, () {
                            context
                                .read<HouseholdProvider>()
                                .deleteContact(user.uid, contact.id!);
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DashedAddButton(
                    isDark: isDark,
                    primaryColor: primaryColor,
                    label: locale.t('profile.addContact'),
                    onTap: () =>
                        _showContactSheet(context, isDark: isDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Resources ──────────────────────────────────────────────
            _SectionCard(
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              icon: Icons.inventory_2_rounded,
              iconColor: primaryColor,
              title: locale.t('profile.resources'),
              textPrimary: textPrimary,
              child: Column(
                children: [
                  ...resources.map(
                    (resource) => _ListItem(
                      isDark: isDark,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      title: resource.name,
                      subtitle: null,
                      badges: [
                        _BadgeData(
                          label: _resourceTypeLabels(locale)[resource.type] ??
                              resource.type,
                          color: ReadyBlockColors.signalTeal,
                        ),
                        if (resource.shareable)
                          _BadgeData(
                            label: locale.t('general.shareable'),
                            color: ReadyBlockColors.statusSafe,
                          ),
                      ],
                      onEdit: () => _showResourceSheet(
                        context,
                        isDark: isDark,
                        existing: resource,
                      ),
                      onDelete: () {
                        if (resource.id != null) {
                          _confirmDelete(context, isDark, () {
                            context
                                .read<HouseholdProvider>()
                                .deleteResource(resource.id!);
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DashedAddButton(
                    isDark: isDark,
                    primaryColor: primaryColor,
                    label: locale.t('profile.addResource'),
                    onTap: () =>
                        _showResourceSheet(context, isDark: isDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Skills & Certifications ────────────────────────────────
            _SectionCard(
              isDark: isDark,
              cardBg: cardBg,
              borderColor: borderColor,
              icon: Icons.psychology_rounded,
              iconColor: primaryColor,
              title: locale.t('profile.skills'),
              textPrimary: textPrimary,
              child: Column(
                children: [
                  ...skills.map(
                    (skill) => _ListItem(
                      isDark: isDark,
                      borderColor: borderColor,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                      title: _skillCategoryLabels(locale)[skill.category] ??
                          skill.category,
                      subtitle: null,
                      badges: [
                        _BadgeData(
                          label: _skillLevelLabels(locale)[skill.level] ??
                              skill.level,
                          color: _skillLevelColor(skill.level),
                        ),
                      ],
                      onEdit: () => _showSkillSheet(
                        context,
                        isDark: isDark,
                        existing: skill,
                      ),
                      onDelete: () {
                        if (skill.id != null) {
                          _confirmDelete(context, isDark, () {
                            context
                                .read<HouseholdProvider>()
                                .deleteSkill(skill.id!);
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DashedAddButton(
                    isDark: isDark,
                    primaryColor: primaryColor,
                    label: locale.t('profile.addSkill'),
                    onTap: () =>
                        _showSkillSheet(context, isDark: isDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Confirm Delete
  // ═══════════════════════════════════════════════════════════════════════════

  void _confirmDelete(
    BuildContext context,
    bool isDark,
    VoidCallback onConfirm,
  ) {
    final locale = Provider.of<LocaleProvider>(context, listen: false);
    final textPrimary = isDark ? Colors.white : ReadyBlockColors.teal900;
    final sheetBg = isDark ? const Color(0xFF1A3D3D) : Colors.white;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.t('general.deleteConfirm'),
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              locale.t('general.deleteWarning'),
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: textPrimary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: textPrimary.withValues(alpha: 0.2),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      locale.t('general.cancel'),
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ReadyBlockColors.coral,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      locale.t('general.delete'),
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Contact Bottom Sheet
  // ═══════════════════════════════════════════════════════════════════════════

  void _showContactSheet(
    BuildContext context, {
    required bool isDark,
    EmergencyContact? existing,
  }) {
    final locale = Provider.of<LocaleProvider>(context, listen: false);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final isEditing = existing != null;

    final primaryColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final textPrimary = isDark ? Colors.white : ReadyBlockColors.teal900;
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : ReadyBlockColors.teal900.withValues(alpha: 0.55);
    final sheetBg = isDark ? const Color(0xFF1A3D3D) : Colors.white;
    final fieldFill = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : ReadyBlockColors.paper;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? locale.t('profile.editContact') : locale.t('profile.addContact'),
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            _buildSheetTextField(
              controller: nameCtrl,
              label: locale.t('profile.name'),
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              fillColor: fieldFill,
            ),
            const SizedBox(height: 14),
            _buildSheetTextField(
              controller: phoneCtrl,
              label: locale.t('profile.phone'),
              textPrimary: textPrimary,
              textSecondary: textSecondary,
              fillColor: fieldFill,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final phone = phoneCtrl.text.trim();
                  if (name.isEmpty || phone.isEmpty) return;

                  if (isEditing && existing.id != null) {
                    context
                        .read<HouseholdProvider>()
                        .deleteContact(user.uid, existing.id!);
                  }
                  context.read<HouseholdProvider>().addContact(
                        user.uid,
                        EmergencyContact(name: name, phone: phone),
                      );
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  locale.t('profile.save'),
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Resource Bottom Sheet
  // ═══════════════════════════════════════════════════════════════════════════

  void _showResourceSheet(
    BuildContext context, {
    required bool isDark,
    HouseholdResource? existing,
  }) {
    final locale = Provider.of<LocaleProvider>(context, listen: false);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final isEditing = existing != null;

    String selectedType = existing?.type ?? 'tools';
    bool shareable = existing?.shareable ?? false;

    final primaryColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final textPrimary = isDark ? Colors.white : ReadyBlockColors.teal900;
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : ReadyBlockColors.teal900.withValues(alpha: 0.55);
    final sheetBg = isDark ? const Color(0xFF1A3D3D) : Colors.white;
    final fieldFill = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : ReadyBlockColors.paper;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? locale.t('profile.editResource') : locale.t('profile.addResource'),
                style: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              _buildSheetTextField(
                controller: nameCtrl,
                label: locale.t('profile.whatIsIt'),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                fillColor: fieldFill,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                dropdownColor: sheetBg,
                decoration: InputDecoration(
                  labelText: locale.t('profile.category'),
                  labelStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: textSecondary,
                  ),
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: textPrimary,
                ),
                items: _resourceTypeLabels(locale).entries
                    .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheetState(() => selectedType = v);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: shareable,
                      activeColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (v) {
                        setSheetState(() => shareable = v ?? false);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    locale.t('profile.shareable'),
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;

                    if (isEditing && existing.id != null) {
                      context
                          .read<HouseholdProvider>()
                          .deleteResource(existing.id!);
                    }
                    context.read<HouseholdProvider>().addResource(
                          HouseholdResource(
                            type: selectedType,
                            name: name,
                            quantity: 1,
                            condition: 'good',
                            shareable: shareable,
                            householdId: user.uid,
                            neighborhoodId: user.neighborhoodId,
                          ),
                        );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    locale.t('profile.save'),
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Skill Bottom Sheet
  // ═══════════════════════════════════════════════════════════════════════════

  void _showSkillSheet(
    BuildContext context, {
    required bool isDark,
    HouseholdSkill? existing,
  }) {
    final locale = Provider.of<LocaleProvider>(context, listen: false);
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final isEditing = existing != null;
    String selectedCategory = existing?.category ?? 'medical';
    String selectedLevel = existing?.level ?? 'basic';

    final primaryColor =
        isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final textPrimary = isDark ? Colors.white : ReadyBlockColors.teal900;
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : ReadyBlockColors.teal900.withValues(alpha: 0.55);
    final sheetBg = isDark ? const Color(0xFF1A3D3D) : Colors.white;
    final fieldFill = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : ReadyBlockColors.paper;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? locale.t('profile.editSkill') : locale.t('profile.addSkill'),
                style: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                dropdownColor: sheetBg,
                decoration: InputDecoration(
                  labelText: locale.t('profile.category'),
                  labelStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: textSecondary,
                  ),
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: textPrimary,
                ),
                items: _skillCategoryLabels(locale).entries
                    .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setSheetState(() => selectedCategory = v);
                  }
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedLevel,
                dropdownColor: sheetBg,
                decoration: InputDecoration(
                  labelText: locale.t('profile.level'),
                  labelStyle: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: textSecondary,
                  ),
                  filled: true,
                  fillColor: fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: textPrimary,
                ),
                items: _skillLevelLabels(locale).entries
                    .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setSheetState(() => selectedLevel = v);
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (isEditing && existing.id != null) {
                      context
                          .read<HouseholdProvider>()
                          .deleteSkill(existing.id!);
                    }
                    context.read<HouseholdProvider>().addSkill(
                          HouseholdSkill(
                            category: selectedCategory,
                            level: selectedLevel,
                            uid: user.uid,
                            householdId: user.uid,
                            neighborhoodId: user.neighborhoodId,
                          ),
                        );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    locale.t('profile.save'),
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Helpers
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildSheetTextField({
    required TextEditingController controller,
    required String label,
    required Color textPrimary,
    required Color textSecondary,
    required Color fillColor,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.dmSans(fontSize: 14, color: textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: textSecondary),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  static Color _skillLevelColor(String level) {
    switch (level) {
      case 'certified':
        return ReadyBlockColors.statusSafe;
      case 'trained':
        return ReadyBlockColors.statusCaution;
      default:
        return ReadyBlockColors.signalTeal;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Private Widgets
// ═══════════════════════════════════════════════════════════════════════════════

class _BadgeData {
  final String label;
  final Color color;
  const _BadgeData({required this.label, required this.color});
}

// ── Section Card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final bool isDark;
  final Color cardBg;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color textPrimary;
  final Widget child;

  const _SectionCard({
    required this.isDark,
    required this.cardBg,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.textPrimary,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ── Info Row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textPrimary;
  final Color textSecondary;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── List Item ────────────────────────────────────────────────────────────────

class _ListItem extends StatelessWidget {
  final bool isDark;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final String title;
  final String? subtitle;
  final List<_BadgeData> badges;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ListItem({
    required this.isDark,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.title,
    this.subtitle,
    required this.badges,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                  ),
                ],
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: badges
                        .map((b) => _StatusBadge(
                              label: b.label,
                              color: b.color,
                              isDark: isDark,
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onEdit,
            child: Icon(
              Icons.edit_rounded,
              size: 18,
              color: textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: ReadyBlockColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;

  const _StatusBadge({
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ── Dashed Add Button ────────────────────────────────────────────────────────

class _DashedAddButton extends StatelessWidget {
  final bool isDark;
  final Color primaryColor;
  final String label;
  final VoidCallback onTap;

  const _DashedAddButton({
    required this.isDark,
    required this.primaryColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: primaryColor.withValues(alpha: 0.35),
          radius: 12,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                size: 18,
                color: primaryColor.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: primaryColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Dashed Border Painter ────────────────────────────────────────────────────

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    const dashWidth = 6.0;
    const dashGap = 4.0;

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0, metric.length).toDouble();
        final extracted = metric.extractPath(distance, end);
        canvas.drawPath(extracted, paint);
        distance += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
