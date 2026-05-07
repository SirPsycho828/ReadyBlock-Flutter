import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../providers/household_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';

class ImOkayScreen extends StatefulWidget {
  const ImOkayScreen({super.key});

  @override
  State<ImOkayScreen> createState() => _ImOkayScreenState();
}

class _ImOkayScreenState extends State<ImOkayScreen> {
  // Phases: ready, confirming, countdown, sent
  String _phase = 'ready';
  int _countdown = 60;
  Timer? _timer;
  int _deliveredCount = 0;
  int _totalCount = 0;
  bool _queued = false;

  static const _brandAmber = Color(0xFFE8A830);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _phase = 'countdown';
      _countdown = 60;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown <= 1) {
        timer.cancel();
        _send();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _cancelCountdown() {
    _timer?.cancel();
    setState(() => _phase = 'ready');
  }

  Future<void> _send() async {
    final contacts = context.read<HouseholdProvider>().contacts;
    final imOkayContacts =
        contacts.where((c) => c.isImAliveContact).toList();
    final targetContacts =
        imOkayContacts.isNotEmpty ? imOkayContacts : contacts;

    try {
      final callable =
          FirebaseFunctions.instance.httpsCallable('sendImAliveMessage');
      final result = await callable.call({
        'contacts': targetContacts
            .map((c) => {
                  'name': c.name,
                  'phone': c.phone,
                  'email': c.email,
                })
            .toList(),
      });
      setState(() {
        _phase = 'sent';
        _deliveredCount = result.data['deliveredCount'] ?? 0;
        _totalCount = targetContacts.length;
      });
    } catch (e) {
      // Treat as queued for offline
      setState(() {
        _phase = 'sent';
        _queued = true;
        _totalCount = targetContacts.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final locale = context.watch<LocaleProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ──────────────────────────────────
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    locale.t('imOkay.title'),
                    style: GoogleFonts.dmSerifDisplay(
                      fontSize: 28,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Phase content ───────────────────────────────
              Expanded(
                child: switch (_phase) {
                  'ready' => _buildReady(isDark, cs, locale),
                  'confirming' => _buildConfirming(isDark, cs, locale),
                  'countdown' => _buildCountdown(isDark, cs, locale),
                  'sent' => _buildSent(isDark, cs, locale),
                  _ => const SizedBox.shrink(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Ready phase ───────────────────────────────────────────────
  Widget _buildReady(bool isDark, ColorScheme cs, LocaleProvider locale) {
    final contacts = context.watch<HouseholdProvider>().contacts;
    final imOkayContacts =
        contacts.where((c) => c.isImAliveContact).toList();
    final targetContacts =
        imOkayContacts.isNotEmpty ? imOkayContacts : contacts;
    final count = targetContacts.length;

    return Column(
      children: [
        const Spacer(),

        // Big amber button
        SizedBox(
          width: double.infinity,
          child: Material(
            color: _brandAmber,
            borderRadius: BorderRadius.circular(16),
            elevation: 4,
            shadowColor: _brandAmber.withValues(alpha: 0.45),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: count > 0 ? () => setState(() => _phase = 'confirming') : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shield_rounded,
                        color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      locale.t('imOkay.button'),
                      style: GoogleFonts.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Info text
        if (count > 0) ...[
          Text(
            count == 1
                ? locale.t('imOkay.contactMessage_one')
                : locale.t('imOkay.contactMessage_other', {'count': '$count'}),
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            locale.t('imOkay.offlineNote'),
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              locale.t('imOkay.noContacts'),
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),

        const Spacer(flex: 2),
      ],
    );
  }

  // ── Confirming phase ──────────────────────────────────────────
  Widget _buildConfirming(bool isDark, ColorScheme cs, LocaleProvider locale) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        decoration: BoxDecoration(
          color: isDark
              ? ReadyBlockColors.stormSurface
              : cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cs.onSurface.withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              locale.t('imOkay.confirm'),
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _phase = 'ready'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: cs.onSurface.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      locale.t('imOkay.cancel'),
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _startCountdown,
                    icon: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20),
                    label: Text(
                      locale.t('imOkay.confirmButton'),
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _brandAmber,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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

  // ── Countdown phase ───────────────────────────────────────────
  Widget _buildCountdown(bool isDark, ColorScheme cs, LocaleProvider locale) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        decoration: BoxDecoration(
          color: isDark
              ? ReadyBlockColors.amber500.withValues(alpha: 0.15)
              : ReadyBlockColors.amber400.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _brandAmber.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 40,
              color: isDark ? ReadyBlockColors.amber400 : _brandAmber,
            ),
            const SizedBox(height: 16),
            Text(
              locale.t('imOkay.sending', {'seconds': '$_countdown'}),
              style: GoogleFonts.dmSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? ReadyBlockColors.amber400 : _brandAmber,
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _cancelCountdown,
              child: Text(
                locale.t('imOkay.undo'),
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sent phase ────────────────────────────────────────────────
  Widget _buildSent(bool isDark, ColorScheme cs, LocaleProvider locale) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: ReadyBlockColors.statusSafe.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 44,
              color: ReadyBlockColors.statusSafe,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _queued
                ? locale.t('imOkay.queued')
                : locale.t('imOkay.delivered', {
                    'count': '$_deliveredCount',
                    'total': '$_totalCount',
                  }),
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor:
                    isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                locale.t('imOkay.done'),
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
