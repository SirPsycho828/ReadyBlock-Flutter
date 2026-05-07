import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _isSignUp = false;
  bool _obscurePassword = true;
  AnimationController? _fadeController;
  Animation<double>? _fadeAnim;
  Animation<Offset>? _slideAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController!,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _fadeController!,
      curve: Curves.easeOut,
    ));
    _fadeController!.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _fadeController?.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) return;

    if (_isSignUp) {
      await auth.signUp(email, password);
    } else {
      await auth.signIn(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final teal = isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;
    final textColor = isDark ? ReadyBlockColors.moonlight : ReadyBlockColors.ink;
    final mutedColor = isDark
        ? ReadyBlockColors.moonlight.withValues(alpha: 0.5)
        : ReadyBlockColors.inkSoft.withValues(alpha: 0.55);
    final fieldBg = isDark
        ? ReadyBlockColors.stormSurface
        : Colors.white;
    final fieldBorder = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.15)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.1);
    final focusBorder = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.5)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.4);

    final scaffoldBg = isDark
        ? ReadyBlockColors.stormDeep
        : const Color(0xFFF7F5F2);

    return Scaffold(
      body: Stack(
        children: [
          // ── Background gradient ──
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [const Color(0xFF0F3D3D), const Color(0xFF0A1F1F), scaffoldBg]
                      : [const Color(0xFFE8F5F0), const Color(0xFFF2EDE8), scaffoldBg],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
          // ── Decorative top-right blob ──
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [ReadyBlockColors.signalTeal.withValues(alpha: 0.12), Colors.transparent]
                      : [ReadyBlockColors.blockTeal.withValues(alpha: 0.08), Colors.transparent],
                ),
              ),
            ),
          ),
          // ── Decorative bottom-left blob ──
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [ReadyBlockColors.signalTeal.withValues(alpha: 0.08), Colors.transparent]
                      : [ReadyBlockColors.blockTeal.withValues(alpha: 0.06), Colors.transparent],
                ),
              ),
            ),
          ),
          // ── Content ──
          SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: _fadeAnim == null || _slideAnim == null
                ? const SizedBox.shrink()
                : FadeTransition(
              opacity: _fadeAnim!,
              child: SlideTransition(
                position: _slideAnim!,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),

                      // ── Shield icon ──
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? [const Color(0xFF1A4A4A), const Color(0xFF0F3D3D)]
                                : [const Color(0xFF2D9B83), const Color(0xFF1D6B6B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: teal.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── Brand name ──
                      Text(
                        'ReadyBlock',
                        style: GoogleFonts.dmSerifDisplay(
                          fontSize: 36,
                          fontWeight: FontWeight.w400,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        locale.t('auth.communityPreparedness'),
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: mutedColor,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 44),

                      // ── Error message ──
                      if (auth.error != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: ReadyBlockColors.coral.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: ReadyBlockColors.coral.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 18,
                                  color: ReadyBlockColors.coral),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  auth.error!,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: ReadyBlockColors.coral,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Email field ──
                      TextField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onTap: () => auth.clearError(),
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          labelText: locale.t('auth.email'),
                          labelStyle: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: mutedColor,
                          ),
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            size: 20,
                            color: mutedColor,
                          ),
                          filled: true,
                          fillColor: fieldBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: fieldBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: fieldBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                                color: focusBorder, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ── Password field ──
                      TextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        onTap: () => auth.clearError(),
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          labelText: locale.t('auth.password'),
                          labelStyle: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: mutedColor,
                          ),
                          prefixIcon: Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: mutedColor,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: mutedColor,
                            ),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                          filled: true,
                          fillColor: fieldBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: fieldBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: fieldBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                                color: focusBorder, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── Submit button ──
                      SizedBox(
                        width: double.infinity,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: auth.loading ? null : _submit,
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? [
                                          ReadyBlockColors.signalTeal,
                                          const Color(0xFF3AA88E),
                                        ]
                                      : [
                                          const Color(0xFF2D9B83),
                                          const Color(0xFF1D6B6B),
                                          const Color(0xFF1D5C5C),
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: teal.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                child: auth.loading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _isSignUp ? locale.t('auth.signUp') : locale.t('auth.signIn'),
                                        style: GoogleFonts.dmSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Toggle sign-in / sign-up ──
                      TextButton(
                        onPressed: () {
                          setState(() => _isSignUp = !_isSignUp);
                          auth.clearError();
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: mutedColor,
                            ),
                            children: [
                              TextSpan(
                                text: _isSignUp
                                    ? locale.t('auth.switchToSignIn')
                                    : locale.t('auth.switchToSignUp'),
                              ),
                              TextSpan(
                                text: _isSignUp ? locale.t('auth.signInLink') : locale.t('auth.signUpLink'),
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: teal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
          ),
        ],
      ),
    );
  }
}
