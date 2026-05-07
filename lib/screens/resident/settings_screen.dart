import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();
    final user = auth.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final labelColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.7)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.65);

    final cardBg = isDark
        ? ReadyBlockColors.teal900.withValues(alpha: 0.4)
        : Colors.white;

    final cardBorder = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.1)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.06);

    final textColor = isDark ? ReadyBlockColors.moonlight : ReadyBlockColors.ink;

    final mutedTextColor = isDark
        ? ReadyBlockColors.moonlight.withValues(alpha: 0.5)
        : ReadyBlockColors.inkSoft.withValues(alpha: 0.6);

    final tealFill = isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            // ---------- Title ----------
            Text(
              locale.t('settings.title'),
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 28,
                color: textColor,
              ),
            ),
            const SizedBox(height: 24),

            // ---------- ACCOUNT ----------
            _sectionLabel(locale.t('settings.account').toUpperCase(), labelColor),
            const SizedBox(height: 8),
            _card(
              cardBg: cardBg,
              cardBorder: cardBorder,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: isDark
                        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.2)
                        : ReadyBlockColors.teal100,
                    child: Icon(
                      Icons.person,
                      color: tealFill,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.email ?? '',
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? ReadyBlockColors.signalTeal
                                    .withValues(alpha: 0.15)
                                : ReadyBlockColors.teal100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user?.role ?? 'unknown',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tealFill,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---------- APPEARANCE ----------
            _sectionLabel(locale.t('settings.appearance').toUpperCase(), labelColor),
            const SizedBox(height: 8),
            _card(
              cardBg: cardBg,
              cardBorder: cardBorder,
              child: Row(
                children: [
                  _toggleButton(
                    label: locale.t('theme.light'),
                    icon: Icons.light_mode_rounded,
                    selected: theme.themeMode == ThemeMode.light,
                    onTap: () => theme.setThemeMode(ThemeMode.light),
                    tealFill: tealFill,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _toggleButton(
                    label: locale.t('theme.system'),
                    icon: Icons.desktop_windows_rounded,
                    selected: theme.themeMode == ThemeMode.system,
                    onTap: () => theme.setThemeMode(ThemeMode.system),
                    tealFill: tealFill,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _toggleButton(
                    label: locale.t('theme.dark'),
                    icon: Icons.dark_mode_rounded,
                    selected: theme.themeMode == ThemeMode.dark,
                    onTap: () => theme.setThemeMode(ThemeMode.dark),
                    tealFill: tealFill,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---------- LANGUAGE ----------
            _sectionLabel(locale.t('settings.language').toUpperCase(), labelColor),
            const SizedBox(height: 8),
            _card(
              cardBg: cardBg,
              cardBorder: cardBorder,
              child: Row(
                children: [
                  _toggleButton(
                    label: 'English',
                    icon: null,
                    selected: locale.locale == 'en',
                    onTap: () => locale.setLocale('en'),
                    tealFill: tealFill,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                  _toggleButton(
                    label: 'Espa\u00f1ol',
                    icon: null,
                    selected: locale.locale == 'es',
                    onTap: () => locale.setLocale('es'),
                    tealFill: tealFill,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ---------- NOTIFICATIONS ----------
            _sectionLabel(locale.t('settings.notifications').toUpperCase(), labelColor),
            const SizedBox(height: 8),
            _card(
              cardBg: cardBg,
              cardBorder: cardBorder,
              child: Text(
                locale.t('settings.notificationsDesc'),
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: mutedTextColor,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ---------- PRIVACY ----------
            _sectionLabel(locale.t('settings.privacy').toUpperCase(), labelColor),
            const SizedBox(height: 8),
            if (user != null)
              _PrivacyCard(
                householdId: user.uid,
                cardBg: cardBg,
                cardBorder: cardBorder,
                mutedTextColor: mutedTextColor,
                textColor: textColor,
                tealFill: tealFill,
                isDark: isDark,
                locale: locale,
              ),
            const SizedBox(height: 32),

            // ---------- SIGN OUT ----------
            SizedBox(
              width: double.infinity,
              child: Material(
                color: ReadyBlockColors.coral,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => auth.signOut(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.logout_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          locale.t('settings.signOut'),
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------- Section label --------
  Widget _sectionLabel(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: color,
      ),
    );
  }

  // -------- Card container --------
  Widget _card({
    required Color cardBg,
    required Color cardBorder,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder),
      ),
      child: child,
    );
  }

  // -------- Toggle button --------
  static Widget _toggleButton({
    required String label,
    required IconData? icon,
    required bool selected,
    required VoidCallback onTap,
    required Color tealFill,
    required bool isDark,
  }) {
    final selectedBg = tealFill;
    const selectedFg = Colors.white;
    final unselectedBg = isDark ? Colors.transparent : Colors.white;
    final unselectedFg = tealFill;
    final unselectedBorder = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.25)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.15);

    return Expanded(
      child: Material(
        color: selected ? selectedBg : unselectedBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? null
                  : Border.all(color: unselectedBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? selectedFg : unselectedFg,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? selectedFg : unselectedFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Privacy Card (Stateful — reads/writes households/{uid}/sensitive/{uid})
// ═══════════════════════════════════════════════════════════════════════════════

class _PrivacyCard extends StatefulWidget {
  final String householdId;
  final Color cardBg;
  final Color cardBorder;
  final Color mutedTextColor;
  final Color textColor;
  final Color tealFill;
  final bool isDark;
  final LocaleProvider locale;

  const _PrivacyCard({
    required this.householdId,
    required this.cardBg,
    required this.cardBorder,
    required this.mutedTextColor,
    required this.textColor,
    required this.tealFill,
    required this.isDark,
    required this.locale,
  });

  @override
  State<_PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends State<_PrivacyCard> {
  String _scope = 'none';
  bool _medicalEquipment = false;
  bool _mobilityLimitation = false;
  bool _checkOnMeFirst = false;
  bool _loading = true;

  DocumentReference get _docRef => FirebaseFirestore.instance
      .collection('households')
      .doc(widget.householdId)
      .collection('sensitive')
      .doc(widget.householdId);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final doc = await _docRef.get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _scope = data['sharingScope'] ?? 'none';
          _medicalEquipment = data['medicalEquipment'] ?? false;
          _mobilityLimitation = data['mobilityLimitation'] ?? false;
          _checkOnMeFirst = data['checkOnMeFirst'] ?? false;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    try {
      await _docRef.set({
        'sharingScope': _scope,
        'medicalEquipment': _medicalEquipment,
        'mobilityLimitation': _mobilityLimitation,
        'checkOnMeFirst': _checkOnMeFirst,
        'consentTimestamp': FieldValue.serverTimestamp(),
        'lastModified': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.locale.t;

    if (_loading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: widget.cardBorder),
        ),
        child: Center(
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: widget.tealFill.withValues(alpha: 0.4),
            ),
          ),
        ),
      );
    }

    final scopeOptions = [
      ('coordinator', t('settings.privacyCoordOnly')),
      ('coordinator_neighbors', t('settings.privacyCoordNeighbors')),
      ('none', t('settings.privacyNone')),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('settings.privacyDesc'),
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: widget.mutedTextColor,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          // Scope radio buttons
          ...scopeOptions.map((option) {
            final (value, label) = option;
            final selected = _scope == value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () {
                  setState(() => _scope = value);
                  _save();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? widget.tealFill.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? widget.tealFill.withValues(alpha: 0.3)
                          : widget.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? widget.tealFill
                                : widget.textColor.withValues(alpha: 0.3),
                            width: selected ? 6 : 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: widget.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Checkboxes (only show when sharing is not 'none')
          if (_scope != 'none') ...[
            const SizedBox(height: 8),
            _privacyCheckbox(
              label: t('settings.medicalEquipment'),
              value: _medicalEquipment,
              onChanged: (v) {
                setState(() => _medicalEquipment = v ?? false);
                _save();
              },
            ),
            _privacyCheckbox(
              label: t('settings.mobilityLimitations'),
              value: _mobilityLimitation,
              onChanged: (v) {
                setState(() => _mobilityLimitation = v ?? false);
                _save();
              },
            ),
            _privacyCheckbox(
              label: t('settings.priorityCheckIn'),
              value: _checkOnMeFirst,
              onChanged: (v) {
                setState(() => _checkOnMeFirst = v ?? false);
                _save();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _privacyCheckbox({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: value
                ? widget.tealFill.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value
                  ? widget.tealFill.withValues(alpha: 0.25)
                  : widget.cardBorder,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: value,
                  activeColor: widget.tealFill,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: onChanged,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: value ? FontWeight.w500 : FontWeight.w400,
                    color: value
                        ? widget.tealFill
                        : widget.textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
